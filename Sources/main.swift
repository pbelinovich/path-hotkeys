// Path Hotkeys — one background helper for path-related hotkeys.
//   ⌥D (everywhere): paste "~/Downloads/"            — needs Accessibility
//   ⌥C (Finder only): copy selected paths as ~/...   — needs Automation → Finder
// To add a hotkey: add an entry to `hotkeys` below.
import Cocoa
import Carbon
import ApplicationServices

func log(_ m: String) { print(m); fflush(stdout) }
let home = NSHomeDirectory()

func setClipboard(_ s: String) {
    NSPasteboard.general.clearContents()
    NSPasteboard.general.setString(s, forType: .string)
}

// MARK: ⌥D — paste ~/Downloads/
func pasteWhenReleased(_ text: String, _ attempt: Int = 0) {
    let held: CGEventFlags = [.maskAlternate, .maskControl, .maskCommand, .maskShift]
    if !CGEventSource.flagsState(.combinedSessionState).intersection(held).isEmpty {
        if attempt < 100 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.03) { pasteWhenReleased(text, attempt + 1) }
        }
        return
    }
    guard AXIsProcessTrusted() else { log("Paste needs Accessibility permission"); requestAccess(); return }
    setClipboard(text)
    let src = CGEventSource(stateID: .privateState)
    for down in [true, false] {
        let e = CGEvent(keyboardEventSource: src, virtualKey: CGKeyCode(kVK_ANSI_V), keyDown: down)
        e?.flags = .maskCommand
        e?.post(tap: .cghidEventTap)
    }
}

// MARK: ⌥C — copy Finder selection
let finderSelection = NSAppleScript(source: """
tell application "Finder"
    set out to ""
    repeat with i in (get selection)
        set out to out & POSIX path of (i as alias) & linefeed
    end repeat
    return out
end tell
""")!

func copyFinderSelection() {
    var err: NSDictionary?
    guard let raw = finderSelection.executeAndReturnError(&err).stringValue, !raw.isEmpty else {
        if let err = err { log("Finder selection error: \(err)") }
        return
    }
    let paths = raw.split(separator: "\n").map { s -> String in
        var p = String(s)
        if p.count > 1 && p.hasSuffix("/") { p.removeLast() }
        if p == home { return "~" }
        if p.hasPrefix(home + "/") { p = "~" + p.dropFirst(home.count) }
        return p
    }
    setClipboard(paths.joined(separator: "\n"))
}

// MARK: hotkey table
struct Hotkey {
    let key: Int
    let modifiers: Int
    let onlyIn: String?          // bundle id, or nil = everywhere
    let action: () -> Void
    var ref: EventHotKeyRef? = nil
}

var hotkeys: [Hotkey] = [
    Hotkey(key: kVK_ANSI_D, modifiers: optionKey, onlyIn: nil) { pasteWhenReleased("~/Downloads/") },
    Hotkey(key: kVK_ANSI_C, modifiers: optionKey, onlyIn: "com.apple.finder") { copyFinderSelection() },
]

func requestAccess() {
    let o = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
    _ = AXIsProcessTrustedWithOptions(o)
}

func refresh(frontmost: String?) {
    for i in hotkeys.indices {
        let want = hotkeys[i].onlyIn == nil || hotkeys[i].onlyIn == frontmost
        if want, hotkeys[i].ref == nil {
            let id = EventHotKeyID(signature: OSType(0x50544B59), id: UInt32(i)) // 'PTKY'
            let st = RegisterEventHotKey(UInt32(hotkeys[i].key), UInt32(hotkeys[i].modifiers), id,
                                         GetApplicationEventTarget(), 0, &hotkeys[i].ref)
            if st != noErr { log("Register hotkey \(i) failed: \(st)") }
        } else if !want, let r = hotkeys[i].ref {
            UnregisterEventHotKey(r); hotkeys[i].ref = nil
        }
    }
}

var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
InstallEventHandler(GetApplicationEventTarget(), { _, event, _ in
    var id = EventHotKeyID()
    GetEventParameter(event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID),
                      nil, MemoryLayout<EventHotKeyID>.size, nil, &id)
    let i = Int(id.id)
    if hotkeys.indices.contains(i) { DispatchQueue.main.async { hotkeys[i].action() } }
    return noErr
}, 1, &spec, nil, nil)

NSWorkspace.shared.notificationCenter.addObserver(
    forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main) { n in
    refresh(frontmost: (n.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication)?.bundleIdentifier)
}
refresh(frontmost: NSWorkspace.shared.frontmostApplication?.bundleIdentifier)
requestAccess()
log("Path Hotkeys started; Accessibility: \(AXIsProcessTrusted())")

let app = NSApplication.shared
app.setActivationPolicy(.prohibited)
app.run()
