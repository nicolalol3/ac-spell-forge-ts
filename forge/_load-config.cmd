@echo off
REM Shared path bootstrap for all forge scripts.
REM Optional override: copy config.example.cmd to config.local.cmd and edit.

if exist "%~dp0config.local.cmd" call "%~dp0config.local.cmd"

if not defined FORGE_ROOT set "FORGE_ROOT=%~dp0"
if not defined TSWOW_INSTALL set "TSWOW_INSTALL=%FORGE_ROOT%tswow-install"
if not defined DATASET_ROOT set "DATASET_ROOT=%TSWOW_INSTALL%\modules\default\datasets\dataset"
if not defined DATASCRIPTS_MODULE set "DATASCRIPTS_MODULE=%TSWOW_INSTALL%\modules\acforge\datascripts"
