@echo off
setlocal DisableDelayedExpansion
cd /d "%~dp0"
set "NODE_EXE=%USERPROFILE%\.cache\codex-runtimes\codex-primary-runtime\dependencies\node\bin\node.exe"
if not exist "%NODE_EXE%" set "NODE_EXE=node.exe"
if exist "..\Runtime\node.exe" set "NODE_EXE=..\Runtime\node.exe"
"%NODE_EXE%" tool/open-preview.mjs
if errorlevel 1 pause
