@echo off
REM Verify TSWoW repack is installed correctly for this forge.
setlocal
cd /d "%~dp0\.."
call "%~dp0..\_load-config.cmd"

set ERR=0

if exist "%TSWOW_INSTALL%\bin\node\node.exe" (
  echo [OK] node.exe
) else (
  echo [FAIL] missing %TSWOW_INSTALL%\bin\node\node.exe
  set ERR=1
)

if exist "%TSWOW_INSTALL%\node_modules\wow\data\index.js" (
  echo [OK] wow data library
) else (
  echo [FAIL] missing wow data library - run install-tswow-repack.ps1
  set ERR=1
)

if exist "%TSWOW_INSTALL%\bin\mpqbuilder\luaxmlreader.exe" (
  echo [OK] luaxmlreader.exe
) else (
  echo [WARN] missing luaxmlreader.exe
)

if exist "%TSWOW_INSTALL%\bin\scripts\wow\wotlk\std\Spell\Spell.ts" (
  echo [OK] Spell API
) else (
  echo [FAIL] missing Spell API sources
  set ERR=1
)

if exist "%~dp0..\config.local.cmd" (
  echo [OK] config.local.cmd
) else (
  echo [WARN] config.local.cmd not created yet - copy config.example.cmd
)

if %ERR%==0 (
  echo.
  echo VERIFY OK — ready for config + sync + build
  exit /b 0
) else (
  echo.
  echo VERIFY FAILED — install TSWoW repack first
  echo   powershell -ExecutionPolicy Bypass -File forge\scripts\install-tswow-repack.ps1
  exit /b 1
)
