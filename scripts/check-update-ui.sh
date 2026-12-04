#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
binary="$PWD/dist/REA Account Manager.app/Contents/MacOS/REA"
test -x "$binary"
if [ "$(osascript -e 'tell application "System Events" to get UI elements enabled' 2>/dev/null || true)" != true ]; then
    echo "Packaged update GUI: NOT RUN (Accessibility authorization unavailable)."
    exit 1
fi
probe_script="$(mktemp)"
probe_log="$(mktemp)"
python3 - "$probe_script" <<'PY'
from pathlib import Path
import sys
source = Path("scripts/check-workspace-flows.applescript").read_text()
helpers = source[:source.index("on run argv")]
body = Path("scripts/check-update-ui.applescript").read_text()
Path(sys.argv[1]).write_text(helpers + body)
PY
"$binary" >"$probe_log" 2>&1 &
pid=$!
cleanup() {
    if kill -0 "$pid" 2>/dev/null; then kill -TERM "$pid" 2>/dev/null || true; fi
    wait "$pid" 2>/dev/null || true
    rm -f "$probe_script" "$probe_log"
}
trap cleanup EXIT
osascript "$probe_script" "$pid"
