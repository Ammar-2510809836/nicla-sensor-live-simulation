@echo off
cd /d "D:\MASTER SPAI.2025\Semester 2\Rapid prototyping\Blackbox"

REM Remove any broken .git from sandbox attempt
if exist .git rmdir /s /q .git

REM Init fresh repo
git init
git config user.name "Faheem Sarwar"
git config user.email "faheemsarwar.s.e@gmail.com"
git branch -m main

REM Create .gitignore
(
echo # Python
echo __pycache__/
echo *.pyc
echo *.pyo
echo .env
echo venv/
echo .venv/
echo.
echo # Data files ^(large CSVs and PNGs from live sessions^)
echo live_stream_*.csv
echo live_stream_*.png
echo blackbox_drop_*.csv
echo blackbox_drop_*.png
echo blackbox_sim_*.csv
echo blackbox_sim_*.png
echo.
echo # Arduino build artifacts
echo Blackbox_Simulation/nicla_blackbox/build/
echo *.elf
echo *.hex
echo *.bin
echo.
echo # OS
echo .DS_Store
echo Thumbs.db
echo desktop.ini
echo.
echo # Zip archives
echo *.zip
) > .gitignore

REM Stage everything
git add .

REM Initial commit
git commit -m "Initial commit — Blackbox Challenge (Nicla Sense ME)"

echo.
echo ====================================
echo  Git repo created successfully!
echo  Branch: main
echo  Folder: D:\MASTER SPAI.2025\Semester 2\Rapid prototyping\Blackbox
echo ====================================
pause
