@echo off
setlocal EnableExtensions
title Build Lark Cloud Drive
cd /d "%~dp0\.."
echo.
echo  ===== Building Lark Cloud Drive (files on demand) =====
echo.

where dotnet >nul 2>nul
if errorlevel 1 goto nodotnet
dotnet --list-sdks | findstr /b "8. 9. 10." >nul
if errorlevel 1 goto nodotnet

echo [1/5] Closing Lark Cloud Drive if it is running...
taskkill /im LarkCloud.exe /f >nul 2>nul
timeout /t 2 /nobreak >nul

echo [2/5] Running the tests...
dotnet test tests\LarkCloud.Tests -c Release --nologo -v q
if errorlevel 1 (
  echo.
  echo  Some tests failed - nothing was built. Send the output above to IT.
  goto end
)

echo [3/5] Building LarkCloud.exe ...
if exist "dist\LarkCloud\LarkCloud.exe" del /f /q "dist\LarkCloud\LarkCloud.exe" >nul 2>nul
if exist "dist\LarkCloud\LarkCloud.exe" (
  echo.
  echo  dist\LarkCloud\LarkCloud.exe is in use. Quit Lark Cloud Drive from its tray icon
  echo  and close any window showing that folder, then run this again.
  goto end
)
dotnet publish src\LarkCloud.App -c Release -r win-x64 --self-contained true -p:PublishSingleFile=true --nologo -v q -o dist\LarkCloud
if errorlevel 1 (
  echo.
  echo  The build failed. Send the output above to IT.
  goto end
)
del /q "dist\LarkCloud\*.pdb" >nul 2>nul

echo [4/5] Settings (config.json)...
if exist "dist\LarkCloud\config.json" (
  echo   Keeping the existing dist\LarkCloud\config.json
) else if exist "..\lark-drive-sync\dist\LarkDriveSync\config.json" (
  copy /y "..\lark-drive-sync\dist\LarkDriveSync\config.json" "dist\LarkCloud\config.json" >nul
  echo   Copied the Lark app settings from the Lark Drive Sync build
) else if exist "..\lark-drive-sync\config.json" (
  copy /y "..\lark-drive-sync\config.json" "dist\LarkCloud\config.json" >nul
  echo   Copied the Lark app settings from lark-drive-sync\config.json
) else (
  copy /y "config.example.json" "dist\LarkCloud\config.json" >nul
  echo   Created dist\LarkCloud\config.json - fill in app_id and app_secret before running.
)

echo [5/5] Building the installer (LarkCloud-Setup.exe)...
set "ISCC="
if exist "%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe" set "ISCC=%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe"
if exist "%ProgramFiles%\Inno Setup 6\ISCC.exe" set "ISCC=%ProgramFiles%\Inno Setup 6\ISCC.exe"
if exist "%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe" set "ISCC=%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe"
if not defined ISCC goto noinno
findstr /c:"PASTE_APP_SECRET" "dist\LarkCloud\config.json" >nul
if not errorlevel 1 goto noconfig
set "VER="
for /f "usebackq delims=" %%v in (`powershell -NoProfile -Command "([xml](Get-Content 'src\LarkCloud.App\LarkCloud.App.csproj')).Project.PropertyGroup.Version"`) do set "VER=%%v"
if exist "dist\LarkCloud-Setup.exe" del /f /q "dist\LarkCloud-Setup.exe" >nul 2>nul
"%ISCC%" /Q /DAppVersion=%VER% installer\LarkCloud.iss
if errorlevel 1 (
  echo.
  echo  The installer build failed. Send the output above to IT.
  goto end
)

echo.
echo  Done:
echo    dist\LarkCloud-Setup.exe      - for staff: share it in the Lark Wiki (company only, it holds the app secret)
echo    dist\LarkCloud\LarkCloud.exe  - for the GitHub release (auto-updates)
goto end

:noinno
echo   Skipped: Inno Setup 6 isn't installed on this PC. Install it from https://jrsoftware.org/isdl.php
echo   (or: winget install JRSoftware.InnoSetup), then run this again.
goto doneexe

:noconfig
echo   Skipped: fill in app_id and app_secret in dist\LarkCloud\config.json first, then run this again.
goto doneexe

:doneexe
echo.
echo  Done:  dist\LarkCloud\LarkCloud.exe (no installer was built)
goto end

:nodotnet
echo  The .NET 8 SDK is needed to build (only on this PC - staff PCs don't need it).
echo  Opening the download page: install ".NET 8.0 SDK" (Windows x64), then run this again.
start "" "https://dotnet.microsoft.com/download/dotnet/8.0"

:end
echo.
pause
