# Path Hotkeys

A tiny background macOS helper (no Dock icon, no menu bar) for path-related hotkeys.

| Hotkey | Where | Action |
|---|---|---|
| ⌥C | Finder only | Copy full paths of the selected items, with the home folder shortened to `~` (one per line) |
| ⌥D | everywhere | Paste `~/Downloads/` |

⌥C is registered only while Finder is the frontmost app, so in other apps ⌥C still types `ç`.

## Install

Requires the Xcode Command Line Tools (`xcode-select --install`).

```sh
./scripts/install.sh     # build, copy to ~/Applications, start at login
./scripts/uninstall.sh   # stop and remove
```

Permissions (System Settings → Privacy & Security):

- **Accessibility** → Path Hotkeys — needed for ⌥D to send ⌘V.
- **Automation** → Path Hotkeys → Finder — asked on the first ⌥C.

The app is ad-hoc signed, so macOS may ask for Accessibility again after a rebuild that changes the binary.
Set `SIGN_IDENTITY` to a stable code-signing certificate to avoid that.

Logs: `~/Library/Logs/PathHotkeys/`.

## Why not a Quick Action / Services shortcut?

Services shortcuts only fire with ⌘ or ⌃; an ⌥-only shortcut is delivered to the window as text input
(Finder treats it as type-to-select). So this uses Carbon `RegisterEventHotKey` instead.

## Adding a hotkey

Add an entry to the `hotkeys` array in `Sources/main.swift` (key code, modifiers, optional app bundle id, action),
then run `./scripts/install.sh`.

## License

MIT — see [LICENSE](LICENSE).
