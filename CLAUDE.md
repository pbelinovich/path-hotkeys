# For coding agents

Path Hotkeys: a single-file Swift/Cocoa background agent for macOS (`LSUIElement`, activation policy `.prohibited`)
that registers global hotkeys with Carbon `RegisterEventHotKey`. See README.md for user-facing behaviour.

## Layout

- `Sources/main.swift` — all code. Hotkeys live in the `hotkeys` table: `Hotkey(key:modifiers:onlyIn:action)`.
  `onlyIn` is a bundle id; such hotkeys are registered/unregistered on `NSWorkspace.didActivateApplicationNotification`
  so the key combo stays free in other apps. The hotkey's index in the table is its `EventHotKeyID.id`.
- `Resources/Info.plist` — bundle id `local.pathhotkeys`, usage descriptions for Accessibility and Apple Events.
- `scripts/build.sh` → `build/Path Hotkeys.app`; `scripts/install.sh` → `~/Applications`, LaunchAgent
  `~/Library/LaunchAgents/local.pathhotkeys.plist`, restarts it; `scripts/uninstall.sh`.

## Rules

- Build/run only through the scripts; no Xcode project, no SwiftPM. Verify with `./scripts/build.sh`.
- After `install.sh`, check `launchctl list | grep pathhotkeys` and `~/Library/Logs/PathHotkeys/output.log`.
  Actual key presses can't be tested from a shell — ask the user to try them.
- Don't use Automator Services for hotkeys: their shortcuts require ⌘ or ⌃ (⌥-only never fires).
- Any change to the binary or Info.plist changes the ad-hoc signature, and macOS may drop the Accessibility grant;
  tell the user to re-enable Path Hotkeys in Privacy & Security → Accessibility if ⌥D stops pasting.
- Keep feedback silent (no sounds) unless the user asks for it.
- Public repo: no personal paths, usernames or emails in code or docs — use `$HOME` / `~`.
