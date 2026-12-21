#!/bin/bash
# Runs a plan on the build that run_web.sh left in the work folder:  bash tools/web/run_built.sh <work folder> <plan.json> [?query]
# plan_phone.json: the browser says it is a phone, and writes down each navigator.vibrate
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
PORT=$((20000 + RANDOM % 20000)); RUN="$1/run_$(basename "$2" .json)_$(date +%H%M%S)"
python "$ROOT/../GameNetworkingSockets/tools/html5_check/serve.py" "$1/site" $PORT > "$1/serve2.log" 2>&1 &
SERVER=$!
sleep 1
node "$ROOT/tools/web/ghp_cdp.mjs" "http://127.0.0.1:$PORT/index.html${3:-}" "$RUN" "$ROOT/tools/web/$2"
kill $SERVER 2>/dev/null
echo "output: $RUN"
cat "$RUN/console.txt"
