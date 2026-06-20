"""
Blackbox Challenge — BLE → WebSocket Bridge
FH Kufstein Tirol / SPS.BBM.24 — Nicla Sense ME

Connects to the Nicla via BLE, receives 20-byte StreamPkt,
broadcasts JSON to the HTML dashboard over localhost WebSocket.

Usage:
    pip install bleak websockets
    python ble_bridge.py
Then open dashboard.html in Chrome.
"""

import asyncio
import json
import struct
import time
import sys
import csv
import os
import threading
import http.server
from collections import deque
from datetime import datetime

from bleak import BleakClient, BleakScanner

# ── BLE constants (must match firmware) ────────────────────────
DEVICE_NAME = "Blackbox-1"
STATUS_UUID  = "19b10001-e8f2-537e-4f6c-d104768a1214"
DATA_UUID    = "19b10003-e8f2-537e-4f6c-d104768a1214"
CTRL_UUID    = "19b10004-e8f2-537e-4f6c-d104768a1214"
CMD_STREAM   = b'\x02'

STREAM_FMT   = "<hhhhhhhhhh"   # 10 × int16 = 20 bytes
ACCEL_SCALE  = 4096.0
GYRO_SCALE   = 16.0
QUAT_SCALE   = 10000.0

# ── Phase detection ────────────────────────────────────────────
FF_THRESH_G      = 0.25
IMP_THRESH_G     = 4.0
SMOOTH_N         = 20
IMPACT_LATCH_MS  = 1500

WS_PORT   = 8765   # WebSocket port — dashboard.html connects here
HTTP_PORT = 8766   # HTTP server — open http://localhost:8766/dashboard.html

# ── Shared state ───────────────────────────────────────────────
clients      = set()
buf_R        = deque(maxlen=100)
_latch_until = 0.0
latest       = {}           # latest sample dict broadcast to clients
recording    = []           # all samples for CSV save on exit
t0_ms        = None

STATUS_NAMES = {
    0x00: "IDLE", 0x01: "FREE-FALL", 0x02: "RECORDING",
    0x03: "DATA READY", 0x04: "SENDING", 0x05: "STREAMING",
}


def phase_of(R_deque):
    global _latch_until
    now_ms = time.time() * 1000
    recent = list(R_deque)[-SMOOTH_N:]
    if not recent:
        return "IDLE"
    R_max = max(recent)
    R_min = min(recent)
    R_med = sorted(recent)[len(recent) // 2]
    if R_max > IMP_THRESH_G:
        _latch_until = now_ms + IMPACT_LATCH_MS
        return "IMPACT"
    if now_ms < _latch_until:
        return "IMPACT"
    if R_min < FF_THRESH_G:
        return "FREE-FALL"
    if R_med < 0.80:
        return "SETTLE"
    return "IDLE"


def on_sample(sender, data: bytearray):
    global t0_ms, latest
    if len(data) < 20:
        return
    ax_r, ay_r, az_r, gx_r, gy_r, gz_r, qx_r, qy_r, qz_r, qw_r = \
        struct.unpack(STREAM_FMT, data[:20])

    ax = ax_r / ACCEL_SCALE;  ay = ay_r / ACCEL_SCALE;  az = az_r / ACCEL_SCALE
    gx = gx_r / GYRO_SCALE;   gy = gy_r / GYRO_SCALE;   gz = gz_r / GYRO_SCALE
    qx = qx_r / QUAT_SCALE;   qy = qy_r / QUAT_SCALE
    qz = qz_r / QUAT_SCALE;   qw = qw_r / QUAT_SCALE
    R  = (ax*ax + ay*ay + az*az) ** 0.5

    ts = int(time.time() * 1000)
    if t0_ms is None:
        t0_ms = ts
    t_rel = ts - t0_ms

    buf_R.append(R)
    phase = phase_of(buf_R)

    latest = {
        "ax": round(ax, 4), "ay": round(ay, 4), "az": round(az, 4),
        "gx": round(gx, 2), "gy": round(gy, 2), "gz": round(gz, 2),
        "qx": round(qx, 5), "qy": round(qy, 5),
        "qz": round(qz, 5), "qw": round(qw, 5),
        "R":  round(R, 4),
        "phase": phase,
        "t_rel": t_rel,
    }
    recording.append((ts, t_rel, ax, ay, az, R, gx, gy, gz, qx, qy, qz, qw))


def on_status(sender, data: bytearray):
    if data:
        name = STATUS_NAMES.get(data[0], f"0x{data[0]:02X}")
        print(f"\r[BLE] Status → {name}        ", end="", flush=True)


async def ws_handler(websocket, path=None):
    """Each browser tab that opens dashboard.html gets one connection here."""
    clients.add(websocket)
    print(f"[WS]  Dashboard connected  ({len(clients)} client(s))")
    try:
        await websocket.wait_closed()
    finally:
        clients.discard(websocket)
        print(f"[WS]  Dashboard disconnected ({len(clients)} client(s))")


async def broadcast_loop():
    """Push latest sample to all open browser tabs at ~20 fps."""
    while True:
        if latest and clients:
            msg = json.dumps(latest)
            dead = set()
            for ws in clients.copy():
                try:
                    await ws.send(msg)
                except Exception:
                    dead.add(ws)
            clients.difference_update(dead)   # in-place, avoids UnboundLocalError
        await asyncio.sleep(0.05)   # 20 fps


async def ble_run():
    print(f"[BLE] Scanning for '{DEVICE_NAME}'…")
    device = await BleakScanner.find_device_by_name(DEVICE_NAME, timeout=20.0)
    if device is None:
        print(f"[BLE] '{DEVICE_NAME}' not found. Is it powered on?")
        return

    print(f"[BLE] Found {device.address} — connecting…")
    async with BleakClient(device, use_cached=False) as client:
        print("[BLE] Connected ✓")

        all_chars = {str(ch.uuid).lower(): ch
                     for svc in client.services for ch in svc.characteristics}

        status_uuid = STATUS_UUID.lower()
        data_uuid   = DATA_UUID.lower()
        ctrl_uuid   = CTRL_UUID.lower()

        if data_uuid not in all_chars:
            print("[BLE] DATA characteristic not found — stale GATT cache?")
            print("[BLE] Windows: remove 'Blackbox-1' from Bluetooth settings, retry.")
            return

        await client.start_notify(status_uuid, on_status)
        await client.start_notify(data_uuid,   on_sample)
        await client.write_gatt_char(ctrl_uuid, CMD_STREAM)
        print("[BLE] CMD_STREAM sent — receiving 20-byte packets")
        print("[BLE] Open  dashboard.html  in Chrome to see the 3D view")
        print("[BLE] Press Ctrl+C to stop and save CSV\n")

        while client.is_connected:
            await asyncio.sleep(0.1)

        print("\n[BLE] Disconnected.")

    save_csv()


def save_csv():
    if not recording:
        print("[CSV] No data to save.")
        return
    base    = os.path.dirname(os.path.abspath(__file__))
    ts_str  = datetime.now().strftime("%Y%m%d_%H%M%S")
    path    = os.path.join(base, f"3d_stream_{ts_str}.csv")
    with open(path, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["t_ms_abs", "t_ms_rel",
                    "ax_g", "ay_g", "az_g", "resultant_g",
                    "gx_dps", "gy_dps", "gz_dps",
                    "qx", "qy", "qz", "qw"])
        for row in recording:
            w.writerow([round(v, 5) for v in row])
    print(f"[CSV] Saved {len(recording)} samples → {path}")


def start_http_server():
    """Serve dashboard files over HTTP so Chrome can load local GLB/JS assets."""
    base = os.path.dirname(os.path.abspath(__file__))

    class QuietHandler(http.server.SimpleHTTPRequestHandler):
        def __init__(self, *args, **kwargs):
            super().__init__(*args, directory=base, **kwargs)
        def log_message(self, fmt, *args):
            pass   # suppress per-request log spam

    httpd = http.server.HTTPServer(("localhost", HTTP_PORT), QuietHandler)
    print(f"[HTTP] File server on  http://localhost:{HTTP_PORT}/dashboard.html")
    httpd.serve_forever()


async def main():
    try:
        import websockets
    except ImportError:
        print("Missing library — run:  pip install websockets")
        sys.exit(1)

    import websockets as ws_lib

    # Start HTTP file server in background thread
    t = threading.Thread(target=start_http_server, daemon=True)
    t.start()

    print("=" * 55)
    print("  Blackbox 3D Dashboard — BLE Bridge")
    print("  Nicla Sense ME  |  FH Kufstein Tirol")
    print("=" * 55)
    print(f"[WS]  WebSocket server on  ws://localhost:{WS_PORT}")
    print(f"[HTTP] Open  http://localhost:{HTTP_PORT}/dashboard.html  in Chrome")

    ws_server = await ws_lib.serve(ws_handler, "localhost", WS_PORT)

    try:
        await asyncio.gather(
            ble_run(),
            broadcast_loop(),
        )
    except (KeyboardInterrupt, asyncio.CancelledError):
        pass
    finally:
        ws_server.close()
        save_csv()
        print("\n[DONE] Bridge stopped.")


if __name__ == "__main__":
    try:
        asyncio.run(main())
    except KeyboardInterrupt:
        pass
