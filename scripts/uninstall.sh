#!/bin/zsh
# Stop and remove the installed app and LaunchAgent (keeps logs).
set -euo pipefail
LABEL=local.pathhotkeys
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
rm -f "$HOME/Library/LaunchAgents/$LABEL.plist"
rm -rf "$HOME/Applications/Path Hotkeys.app"
echo "Uninstalled $LABEL"
