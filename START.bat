@echo off
setlocal EnableDelayedExpansion
title Focus Float

:: ── Find npm in common Windows install locations ──────────────────────────
set NPM_CMD=

:: Check PATH first
where npm >nul 2>&1
if %errorlevel%==0 (
  set NPM_CMD=npm
  goto :found
)

:: Common Node.js install locations
for %%L in (
  "%ProgramFiles%\nodejs\npm.cmd"
  "%ProgramFiles(x86)%\nodejs\npm.cmd"
  "%LOCALAPPDATA%\Programs\nodejs\npm.cmd"
  "%APPDATA%\npm\npm.cmd"
) do (
  if exist %%L (
    set NPM_CMD=%%L
    goto :found
  )
)

:: Not found anywhere
echo.
echo  [ERROR] Node.js / npm not found on this machine.
echo.
echo  Please install Node.js from: https://nodejs.org
echo  Choose the LTS version, install it, then double-click START.bat again.
echo.
pause
exit /b 1

:found
:: ── Change to the directory this .bat lives in ────────────────────────────
cd /d "%~dp0"

:: ── Install Electron if not present yet ───────────────────────────────────
if not exist "node_modules\electron\dist\electron.exe" (
  echo.
  echo  Installing Electron (first run only — takes 1-3 min)...
  echo.
  call !NPM_CMD! install
  if !errorlevel! neq 0 (
    echo.
    echo  [ERROR] Install failed. Check your internet connection and try again.
    echo.
    pause
    exit /b 1
  )
)

:: ── Launch ────────────────────────────────────────────────────────────────
start "" /B !NPM_CMD! start
exit
