@echo off
set "subdomain=progressa-dev-2026"

echo --------------------------------------------
echo Starting Progressa Stack (Backend + Tunnel)
echo Your URL will be: https://%subdomain%.loca.lt
echo --------------------------------------------

echo Cleaning up old processes...
:: Stop existing php artisan serve processes
powershell -Command "Get-Process | Where-Object { $_.ProcessName -eq 'php' -and $_.CommandLine -like '*artisan serve*' } | Stop-Process -Force -ErrorAction SilentlyContinue"

:: Stop existing localtunnel (node) processes
taskkill /IM node.exe /F /T >nul 2>&1

echo Starting Backend...
pushd "%~dp0progressa-be"
start /B php artisan serve --host=0.0.0.0 --port=8000
popd

echo.
echo ============================================
echo  Progressa Backend is Ready!
echo.
echo  Public URL: https://%subdomain%.loca.lt
echo  Local IP:   http://192.168.1.15:8000
echo.
echo  (If the Public URL fails, use the Local IP
echo   in the app settings)
echo ============================================
echo.

:tunnel_loop
echo [%time%] Starting LocalTunnel...
call npx localtunnel --port 8000 --subdomain %subdomain%
echo [%time%] LocalTunnel crashed! Restarting in 5s...
timeout /t 5 >nul
goto tunnel_loop
