#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

binary="$PWD/dist/REA Account Manager.app/Contents/MacOS/REA"
log="$(mktemp)"
backup_dir=""

# The organizer persists to the login Keychain. Verify the session keychain accepts
# generic-password writes before starting the GUI flows.
probe_err="$(mktemp)"
if ! security add-generic-password -s rea-ci-probe -a ci -w probe -U 2>"$probe_err"; then
    echo "Hosted Keychain write probe failed:"
    cat "$probe_err"
    rm -f "$probe_err"
    exit 1
fi
rm -f "$probe_err"
security delete-generic-password -s rea-ci-probe -a ci >/dev/null 2>&1 || true
echo "Hosted Keychain write probe succeeded."
"$binary" >"$log" 2>&1 &
pid=$!
cleanup() {
    if kill -0 "$pid" 2>/dev/null; then
        kill -TERM "$pid" 2>/dev/null || true
    fi
    wait "$pid" 2>/dev/null || true
    rm -f "$log"
    if [ -n "$backup_dir" ]; then
        rm -f "$backup_dir/recovery.json"
        rmdir "$backup_dir"
    fi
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
        backup_dir="$(mktemp -d)"
        cat > "$backup_dir/recovery.json" <<'REA_BACKUP'
{"version":2,"profiles":[{"id":"AB09E882-A039-43DF-8AAC-B215ABAB7410","username":"guirecovered","label":"GUI Recovered Account"}],"favorites":[{"placeID":"12346","name":"GUI Recovered Favorite"}],"groups":[]}
REA_BACKUP
        osascript scripts/check-workspace-flows.applescript "$pid" "$backup_dir/recovery.json"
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
        backup_dir="$(mktemp -d)"
        cat > "$backup_dir/recovery.json" <<'REA_BACKUP'
{"version":2,"profiles":[{"id":"AB09E882-A039-43DF-8AAC-B215ABAB7410","username":"guirecovered","label":"GUI Recovered Account"}],"favorites":[{"placeID":"12346","name":"GUI Recovered Favorite"}],"groups":[]}
REA_BACKUP
        osascript scripts/check-workspace-flows.applescript "$pid" "$backup_dir/recovery.json" persistence
    fi
else
    echo "Hosted window observation: NOT RUN (System Events access unavailable)."
fi
