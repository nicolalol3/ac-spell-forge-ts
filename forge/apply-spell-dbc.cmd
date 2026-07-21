@echo off
REM Deploy built Spell.dbc to a destination folder you choose.
REM Usage: apply-spell-dbc.cmd "C:\path\to\DBFilesClient"
setlocal
cd /d "%~dp0"
call "%~dp0_load-config.cmd"

set FORGE_DBC=%DATASET_ROOT%\dbc\Spell.dbc
set DEST=%~1

if "%DEST%"=="" (
  echo ERROR: pass destination folder as first argument
  echo Example: apply-spell-dbc.cmd "C:\Games\WoW335\Data\patch-b.mpq\DBFilesClient"
  exit /b 1
)
if not exist "%FORGE_DBC%" (
  echo ERROR: run run-build.cmd first - missing %FORGE_DBC%
  exit /b 1
)
if not exist "%DEST%" mkdir "%DEST%"
copy /Y "%FORGE_DBC%" "%DEST%\Spell.dbc" >nul
echo OK: Spell.dbc copied to %DEST%
for %%F in ("%DEST%\Spell.dbc") do echo size=%%~zF bytes
exit /b 0
