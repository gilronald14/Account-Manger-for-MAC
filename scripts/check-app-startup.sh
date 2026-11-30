#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

binary="$PWD/dist/REA Account Manager.app/Contents/MacOS/REA"
log="$(mktemp)"
"$binary" >"$log" 2>&1 &
pid=$!
cleanup() {
    if kill -0 "$pid" 2>/dev/null; then
        kill -TERM "$pid" 2>/dev/null || true
    fi
    wait "$pid" 2>/dev/null || true
    rm -f "$log"
}
trap cleanup EXIT
for attempt in 1 2 3 4 5; do
    sleep 1
    if ! kill -0 "$pid" 2>/dev/null; then
        tail -n 20 "$log"
        exit 1
    fi
done
echo "Packaged REA process stayed alive during startup."
