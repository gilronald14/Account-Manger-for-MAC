#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

test "$(uname -m)" = arm64
swift build -c release
binary="$(swift build -c release --show-bin-path)/REA"
app="dist/REA Account Manager.app"
mkdir -p "$app/Contents/MacOS"
install -m 755 "$binary" "$app/Contents/MacOS/REA"
install -m 644 scripts/Info.plist "$app/Contents/Info.plist"
test "$(lipo -archs "$app/Contents/MacOS/REA")" = arm64
plutil -lint "$app/Contents/Info.plist"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
ditto -c -k --keepParent "$app" "dist/REA-Account-Manager-arm64.zip"
