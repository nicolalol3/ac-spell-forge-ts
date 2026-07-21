@echo off
REM One-time (or when client MPQs change): extract Interface Lua/XML for datascripts.
setlocal
cd /d "%~dp0"
call "%~dp0_load-config.cmd"

if not defined WOW_CLIENT_DATA (
  echo ERROR: set WOW_CLIENT_DATA in forge\config.local.cmd
  exit /b 1
)
if not exist "%WOW_CLIENT_DATA%" (
  echo ERROR: client Data not found: %WOW_CLIENT_DATA%
  exit /b 1
)

set EXE=%TSWOW_INSTALL%\bin\mpqbuilder\luaxmlreader.exe
if exist "%DATASET_ROOT%\luaxml_source" rmdir /s /q "%DATASET_ROOT%\luaxml_source"
mkdir "%DATASET_ROOT%\luaxml_source"
"%EXE%" "%DATASET_ROOT%\luaxml_source" "%WOW_CLIENT_DATA%"
if errorlevel 1 exit /b 1
robocopy "%DATASET_ROOT%\luaxml_source" "%DATASET_ROOT%\luaxml" /E /NFL /NDL /NJH /NJS /nc /ns /np >nul
echo OK: luaxml extracted
exit /b 0
