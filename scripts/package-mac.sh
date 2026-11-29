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

hdiutil create -volname "REA Account Manager" -srcfolder "$app" -format UDZO -ov "dist/REA-Account-Manager-arm64.dmg"
hdiutil verify "dist/REA-Account-Manager-arm64.dmg"
(
    cd dist
    shasum -a 256 REA-Account-Manager-arm64.zip REA-Account-Manager-arm64.dmg > SHA256SUMS.txt
    shasum -a 256 -c SHA256SUMS.txt
)
