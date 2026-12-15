#!/bin/sh
set -eu

project=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
run="$project/.local/divination-preview"
web="$run/web-deepseek"
state="${JOVIAN_PREVIEW_STATE_DIR:-$run}"
case "$state" in /*) ;; *) state="$PWD/$state" ;; esac
key_file="${DEEPSEEK_API_KEY_FILE:-$state/deepseek.key}"
case "$key_file" in /*) ;; *) key_file="$PWD/$key_file" ;; esac
if [ -z "${DEEPSEEK_API_KEY:-}" ] && [ ! -s "$key_file" ]; then
    echo '请通过 DEEPSEEK_API_KEY 或 DEEPSEEK_API_KEY_FILE 配置算事后端密钥。' >&2
    exit 2
fi

origin=http://127.0.0.1:8090
account=http://127.0.0.1:8891
divination=http://127.0.0.1:8892
mkdir -p "$run" "$state"
cd "$project"
flutter_runtime="$project/.local/flutter-toolchain/flutter/bin/flutter"
if [ ! -x "$flutter_runtime" ]; then flutter_runtime=flutter; fi
if [ ! -f "$web/main.dart.js" ] || [ "${1:-}" = '--build' ]; then
    "$flutter_runtime" build web --no-web-resources-cdn -O1 \
        --target src/app/main.dart --output "$web" \
        --dart-define="ACCOUNT_API_URL=$account" \
        --dart-define="DIVINATION_REPORT_URL=$divination"
fi
cp tool/phone_preview/index.html "$web/phone-preview.html"

node_runtime=$(command -v node || true)
if [ -z "$node_runtime" ]; then node_runtime='/Applications/ChatGPT.app/Contents/Resources/node'; fi
processes=''
cleanup() {
    for pid in $processes; do kill "$pid" 2>/dev/null || true; done
}
trap cleanup EXIT
trap 'exit 130' INT TERM

export APP_ACCOUNT_PORT=8891 APP_WEB_ORIGIN="$origin"
export APP_ACCOUNT_HOST=127.0.0.1 APP_ACCOUNT_DB="$state/account.sqlite"
export APP_ACCOUNT_ISOLATE_WEB_SESSION=1 DIVINATION_REPORT_BIND=127.0.0.1
export DIVINATION_REPORT_PORT=8892 DIVINATION_REPORT_DB="$state/reading.sqlite"
export DIVINATION_REPORT_WEB_ORIGIN="$origin" DIVINATION_REPORT_HOSTS=127.0.0.1:8892

cd backend
"$node_runtime" src/features/account/server/index.mjs > "$run/account.log" 2>&1 &
account_pid=$!
processes="$account_pid"
env -u DIVINATION_OPENAI_API_KEY NODE_ENV=development DEEPSEEK_API_KEY_FILE="$key_file" \
    DIVINATION_DEEPSEEK_MODEL=deepseek-flash "$node_runtime" src/features/divination/server/index.mjs \
    > "$run/divination.log" 2>&1 &
divination_pid=$!
processes="$processes $divination_pid"

probe() {
    for attempt in 1 2 3 4 5; do
        kill -0 "$2" 2>/dev/null || return 1
        if [ "$(curl -s --max-time 1 -o /dev/null -w '%{http_code}' -X OPTIONS -H "Origin: $origin" "$1")" = 204 ]; then
            return 0
        fi
        sleep 1
    done
    return 1
}
if ! probe "$account/account/session" "$account_pid"; then cat "$run/account.log" >&2; exit 1; fi
if ! probe "$divination/reading" "$divination_pid"; then cat "$run/divination.log" >&2; exit 1; fi

cd "$project"
JOVIAN_PREVIEW_ROOT="$web" JOVIAN_PREVIEW_PORT=8090 \
    "$node_runtime" tool/phone_preview/serve.mjs &
preview_pid=$!
processes="$processes $preview_pid"
wait "$preview_pid"
