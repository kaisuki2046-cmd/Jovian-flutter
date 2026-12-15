@echo off
setlocal DisableDelayedExpansion
cd /d "%~dp0.."
if not exist "web\legacy-compute.js" (
  echo Build the local calculation assets with node tool/legacy_compute/build.mjs first.
  exit /b 1
)
if exist "..\Dependencies\pub-cache.tar.gz" (
  set "PUB_CACHE=%CD%\.local\pub-cache"
  if not exist ".local\pub-cache\hosted" (
    if not exist ".local\pub-cache" mkdir ".local\pub-cache"
    tar.exe -xzf "..\Dependencies\pub-cache.tar.gz" -C ".local\pub-cache" || exit /b 1
  )
  call flutter.bat --no-version-check pub get --offline --enforce-lockfile || exit /b 1
) else (
  call flutter.bat pub get --enforce-lockfile || exit /b 1
)
set "TARGET=offline"
set "SERVICES=--dart-define=JOVIAN_OFFLINE_PROFILE=true"
if /i "%~1"=="live" (
  set "TARGET=live"
  set "SERVICES=--dart-define=ACCOUNT_API_URL=http://127.0.0.1:8899 --dart-define=DIVINATION_REPORT_URL=http://127.0.0.1:8900 --dart-define=DESTINY_REPORT_URL=http://127.0.0.1:8788 --dart-define=FORTUNE_TIME_URL=http://127.0.0.1:8791 --dart-define=SYNASTRY_REPORT_URL=http://127.0.0.1:8812"
)
call flutter.bat --no-version-check build web --no-pub --release --no-web-resources-cdn --no-wasm-dry-run --no-tree-shake-icons --target=src/app/main.dart --dart-define=JOVIAN_TAROT_PREVIEW=true --output=build/%TARGET% %SERVICES% || exit /b 1
copy /y "tool\phone_preview\index.html" "build\%TARGET%\phone-preview.html" >nul || exit /b 1
echo Built build\%TARGET%
