#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

binary="$PWD/dist/REA Account Manager.app/Contents/MacOS/REA"
log="$(mktemp)"

# The organizer persists to the login Keychain. Verify the session keychain accepts
# generic-password writes before starting the GUI flows.
if [ "${RUNNER_ENVIRONMENT:-}" = github-hosted ]; then
probe_service="rea-ci-probe-$(uuidgen)"
probe_err="$(mktemp)"
if ! security add-generic-password -s "$probe_service" -a ci -w probe 2>"$probe_err"; then
    echo "Hosted Keychain write probe failed:"
    cat "$probe_err"
    rm -f "$probe_err"
    exit 1
fi
rm -f "$probe_err"
security delete-generic-password -s "$probe_service" -a ci >/dev/null 2>&1 || true
echo "Hosted Keychain write probe succeeded."
fi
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

if [ "$(osascript -e 'tell application "System Events" to get UI elements enabled' 2>/dev/null || true)" != true ]; then
    echo "Hosted interactive GUI checks: NOT RUN (Accessibility authorization unavailable)."
    exit 0
fi

if window_count="$(osascript - "$pid" 2>/dev/null <<'APPLESCRIPT'
on run argv
    set appPID to item 1 of argv as integer
    tell application "System Events"
        set testProcess to first application process whose unix id is appPID
        return count of windows of testProcess
    end tell
end run
APPLESCRIPT
)"; then
    test "$window_count" -gt 0
    echo "Hosted GUI probe observed a REA window."
    osascript scripts/check-account-control.applescript "$pid"
    if [ "${RUNNER_ENVIRONMENT:-}" = github-hosted ]; then
        osascript scripts/check-workspace-flows.applescript "$pid"
        kill -TERM "$pid"
        wait "$pid" 2>/dev/null || true
        "$binary" >"$log" 2>&1 &
        pid=$!
        for attempt in 1 2 3 4 5; do
            sleep 1
            if ! kill -0 "$pid" 2>/dev/null; then
                tail -n 20 "$log"
                exit 1
            fi
        done
        osascript scripts/check-workspace-flows.applescript "$pid" persistence

        REA_PID="$pid" python3 - <<'PY'
import os, subprocess, time
def sample():
    fields = subprocess.check_output(
        ["ps", "-p", os.environ["REA_PID"], "-o", "rss=", "-o", "time="], text=True
    ).split()
    seconds = sum(float(part) * 60 ** index
                  for index, part in enumerate(reversed(fields[1].split(":"))))
    return int(fields[0]), seconds
rss0, cpu0 = sample()
start = time.monotonic()
time.sleep(5)
rss1, cpu1 = sample()
elapsed = time.monotonic() - start
print(f"Hosted packaged REA sample: resident KiB={rss1}, "
      f"CPU over {elapsed:.2f}s={max(0, cpu1-cpu0)/elapsed*100:.2f}%. "
      "Not physical M1, cold-start, peak-memory or thermal evidence.")
PY

    fi
else
    echo "Hosted window observation: NOT RUN (System Events access unavailable)."
fi
