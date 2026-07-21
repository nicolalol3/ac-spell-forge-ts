@echo off
REM Copy this file to config.local.cmd and edit paths for your machine.
REM config.local.cmd is gitignored.

REM WoW 3.3.5a client folder (must contain Wow.exe). No spaces in path recommended by TSWoW.
set "WOW_CLIENT=C:\Games\WoW335"

REM Client Data folder (MPQs). Used for one-time luaxml extraction.
set "WOW_CLIENT_DATA=%WOW_CLIENT%\Data"

REM Loose patch folder with your custom client DBCs (Spell.dbc overlay).
REM Example: ...\Data\patch-b.mpq\DBFilesClient
set "CLIENT_PATCH_DBC=%WOW_CLIENT%\Data\patch-b.mpq\DBFilesClient"

REM AzerothCore worldserver DBC folder (full set, typically 200+ .dbc files).
set "AC_SERVER_DBC=C:\azeroth-server\bin\dbc"
