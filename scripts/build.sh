#!/bin/zsh
# Build and sign "Path Hotkeys.app" into ./build.
# SIGN_IDENTITY: codesign identity (default "-" = ad-hoc).
set -euo pipefail
cd "${0:A:h}/.."
APP="build/Path Hotkeys.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
cp Resources/Info.plist "$APP/Contents/Info.plist"
swiftc -O Sources/*.swift -o "$APP/Contents/MacOS/PathHotkeys"
codesign --force --sign "${SIGN_IDENTITY:--}" "$APP"
echo "Built $APP"
