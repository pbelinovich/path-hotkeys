#!/bin/zsh
# Build, install to ~/Applications, register the LaunchAgent and (re)start it.
set -euo pipefail
cd "${0:A:h}/.."
./scripts/build.sh

LABEL=local.pathhotkeys
APP="$HOME/Applications/Path Hotkeys.app"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
LOGS="$HOME/Library/Logs/PathHotkeys"
DOMAIN="gui/$(id -u)"

launchctl bootout "$DOMAIN/$LABEL" 2>/dev/null || true
mkdir -p "$HOME/Applications" "$LOGS"
rm -rf "$APP"
cp -R "build/Path Hotkeys.app" "$APP"

cat > "$PLIST" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$LABEL</string>
  <key>LimitLoadToSessionType</key><string>Aqua</string>
  <key>ProgramArguments</key><array><string>$APP/Contents/MacOS/PathHotkeys</string></array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>StandardOutPath</key><string>$LOGS/output.log</string>
  <key>StandardErrorPath</key><string>$LOGS/error.log</string>
</dict></plist>
PL

launchctl bootstrap "$DOMAIN" "$PLIST"
echo "Installed and started $LABEL"
