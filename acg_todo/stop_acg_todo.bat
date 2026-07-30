@echo off
rem ==============================================================
rem  ACG To-Do (SANDBOX copy) - stop the local server on :8090
rem  Restart = run me, then run start_acg_todo.bat again.
rem ==============================================================
setlocal EnableExtensions
title ACG To-Do - stop server (8090)
set PORT=8090

powershell -NoProfile -Command "$c = Get-NetTCPConnection -LocalPort %PORT% -State Listen -ErrorAction SilentlyContinue; if ($c) { $c | ForEach-Object { Stop-Process -Id $_.OwningProcess -Force -ErrorAction SilentlyContinue }; exit 0 } else { exit 1 }"
if %errorlevel%==0 (
  echo Server on port %PORT% stopped.
) else (
  echo No server was running on port %PORT%.
)
exit /b 0
