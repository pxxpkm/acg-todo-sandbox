@echo off
rem ==============================================================
rem  ACG To-Do (SANDBOX copy) - one-click local server + browser
rem  Serves build\web + SQLite API + Bangumi image proxy on :8090
rem  Double-click me. Keep the server window alive while using.
rem ==============================================================
setlocal EnableExtensions
title ACG To-Do - local server (8090)
set PORT=8090
set "APP_DIR=%~dp0"
set "URL=http://127.0.0.1:%PORT%"
cd /d "%APP_DIR%"

rem ---- 0) Already listening? just open the page ----
powershell -NoProfile -Command "exit([int](@(Get-NetTCPConnection -LocalPort %PORT% -State Listen -ErrorAction SilentlyContinue).Count -eq 0))"
if %errorlevel%==0 (
  echo Server already running on port %PORT%.
  start "" "%URL%"
  exit /b 0
)

rem ---- 1) Sanity: web build must exist ----
if not exist "%APP_DIR%build\web\index.html" (
  echo [ERROR] build\web\index.html not found.
  echo         Run: flutter build web   then try again.
  pause
  exit /b 1
)

rem ---- 2) Resolve python explicitly (PATH via `where`) ----
set "PY="
for /f "delims=" %%P in ('where python 2^>nul') do if not defined PY set "PY=%%P"
if not defined PY (
  echo [ERROR] python not found in PATH. Install Python 3.x first.
  pause
  exit /b 1
)

rem ---- 3) Start the proxy/API server (minimized console) ----
start "ACG To-Do server" /min "%PY%" proxy_server.py --port %PORT%

rem ---- 4) Wait for /api/health (max ~15s), then open the app ----
powershell -NoProfile -Command "$ok=$false; foreach($i in 1..30){ try { if((Invoke-RestMethod '%URL%/api/health' -TimeoutSec 1).ok){ $ok=$true; break } } catch {}; Start-Sleep -Milliseconds 500 }; exit([int](-not $ok))"
if errorlevel 1 (
  echo [ERROR] Server health check failed.
  echo         Port %PORT% may be grabbed by another app, or python died.
  pause
  exit /b 1
)

echo Ready - opening %URL%
start "" "%URL%"
exit /b 0
