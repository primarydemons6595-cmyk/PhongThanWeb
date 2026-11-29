@echo off
chcp 65001 >nul
title Phong Than Web - server cuc bo
cd /d "%~dp0"
where node >nul 2>nul
if errorlevel 1 (
  echo [LOI] Chua thay Node.js. Cai Node.js LTS tu https://nodejs.org roi chay lai file nay.
  pause
  exit /b 1
)
echo Dang khoi dong server ban Web Phong Than tai http://127.0.0.1:8931/
echo (De nguyen cua so nay khi choi; dong cua so = tat server)
start "" /min cmd /c "timeout /t 3 >nul & start http://127.0.0.1:8931/client.html"
node server.js
pause
