@echo off
REM Sync forge dbc_source: full AC server DBC set + client patch overlay.
setlocal
cd /d "%~dp0"
call "%~dp0_load-config.cmd"

set DEST_SRC=%DATASET_ROOT%\dbc_source
set DEST_OUT=%DATASET_ROOT%\dbc

if not defined AC_SERVER_DBC (
  echo ERROR: set AC_SERVER_DBC in forge\config.local.cmd
  exit /b 1
)
if not defined CLIENT_PATCH_DBC (
  echo ERROR: set CLIENT_PATCH_DBC in forge\config.local.cmd
  exit /b 1
)
if not exist "%AC_SERVER_DBC%\Spell.dbc" (
  echo ERROR: missing %AC_SERVER_DBC%\Spell.dbc
  exit /b 1
)
if not exist "%CLIENT_PATCH_DBC%\Spell.dbc" (
  echo ERROR: missing %CLIENT_PATCH_DBC%\Spell.dbc
  exit /b 1
)

if not exist "%DEST_SRC%" mkdir "%DEST_SRC%"
if not exist "%DEST_OUT%" mkdir "%DEST_OUT%"

echo [1/3] Seeding full DBC set from AC server...
robocopy "%AC_SERVER_DBC%" "%DEST_SRC%" *.dbc /MIR /NFL /NDL /NJH /NJS /nc /ns /np
if %ERRORLEVEL% GEQ 8 exit /b 1

echo [2/3] Overlaying client patch DBCs onto dbc_source...
robocopy "%CLIENT_PATCH_DBC%" "%DEST_SRC%" *.dbc /NFL /NDL /NJH /NJS /nc /ns /np
if %ERRORLEVEL% GEQ 8 exit /b 1

echo [3/3] Mirroring dbc_source to dbc working folder...
robocopy "%DEST_SRC%" "%DEST_OUT%" *.dbc /MIR /NFL /NDL /NJH /NJS /nc /ns /np
if %ERRORLEVEL% GEQ 8 exit /b 1

echo OK: dbc_source synced
for %%F in ("%DEST_SRC%\Spell.dbc") do echo Spell.dbc size=%%~zF bytes
exit /b 0
