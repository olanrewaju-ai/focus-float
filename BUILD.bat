@echo off
setlocal EnableDelayedExpansion
title Focus Float — Build Portable .exe
color 0B

echo.
echo  ╔══════════════════════════════════════════╗
echo  ║  Focus Float — Build Standalone .exe     ║
echo  ║  Run this ONCE to create FocusFloat.exe  ║
echo  ╚══════════════════════════════════════════╝
echo.
echo  This packages the app so you can launch it
echo  with a single double-click — no Node.js needed.
echo.

cd /d "%~dp0"

:: Find npm
set NPM_CMD=
where npm >nul 2>&1
if %errorlevel%==0 ( set NPM_CMD=npm & goto :havenpm )
for %%L in (
  "%ProgramFiles%\nodejs\npm.cmd"
  "%ProgramFiles(x86)%\nodejs\npm.cmd"
  "%LOCALAPPDATA%\Programs\nodejs\npm.cmd"
  "%APPDATA%\npm\npm.cmd"
) do ( if exist %%L ( set NPM_CMD=%%L & goto :havenpm ) )
echo  [ERROR] Node.js not found. Install from https://nodejs.org first.
pause & exit /b 1

:havenpm
:: Install deps if needed
if not exist "node_modules\electron\dist\electron.exe" (
  echo  Installing base dependencies...
  call !NPM_CMD! install
)

:: Install electron-packager
echo  Installing electron-packager...
call !NPM_CMD! install electron-packager --save-dev

:: Build
echo.
echo  Building FocusFloat.exe for Windows x64...
echo  (This takes 1-2 minutes)
echo.

call !NPM_CMD! exec electron-packager . FocusFloat ^
  --platform=win32 ^
  --arch=x64 ^
  --out=dist ^
  --overwrite ^
  --app-version=1.0.0 ^
  --version-string.CompanyName="Focus Float" ^
  --version-string.FileDescription="Floating Pomodoro Timer" ^
  --version-string.ProductName="Focus Float" ^
  --ignore="dist|BUILD.bat|START.bat|FocusFloat.vbs|README.md|\.git"

if %errorlevel%==0 (
  echo.
  echo  ╔════════════════════════════════════════╗
  echo  ║  BUILD COMPLETE!                       ║
  echo  ║                                        ║
  echo  ║  Your app is in:                       ║
  echo  ║  dist\FocusFloat-win32-x64\            ║
  echo  ║                                        ║
  echo  ║  Double-click FocusFloat.exe to run.   ║
  echo  ║  You can move that folder anywhere.    ║
  echo  ╚════════════════════════════════════════╝
  echo.
  :: Open the output folder in Explorer
  explorer "%~dp0dist\FocusFloat-win32-x64"
) else (
  echo.
  echo  [ERROR] Build failed. See messages above.
)

pause
