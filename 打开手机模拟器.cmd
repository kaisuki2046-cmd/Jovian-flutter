@echo off
setlocal
set "JOVIAN_PHONE_PREVIEW_SCRIPT=%~dp0tool\phone_preview\open.ps1"
powershell.exe -NoLogo -NoProfile -Command "& ([scriptblock]::Create([IO.File]::ReadAllText($env:JOVIAN_PHONE_PREVIEW_SCRIPT)))"
if errorlevel 1 pause
