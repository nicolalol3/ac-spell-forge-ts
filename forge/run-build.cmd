@echo off
cd /d "%~dp0"
call "%~dp0_load-config.cmd"
set NODE="%TSWOW_INSTALL%\bin\node\node.exe"
if not exist %NODE% (
  echo ERROR: TSWoW runtime not found at %TSWOW_INSTALL%
  echo Install TSWoW repack into forge\tswow-install — see docs\SETUP.md
  exit /b 1
)
%NODE% "%~dp0agent-build.js" %*
exit /b %ERRORLEVEL%
