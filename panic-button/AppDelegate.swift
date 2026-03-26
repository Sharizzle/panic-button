import AppKit
import Carbon

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var hotKeyRef: EventHotKeyRef?
    private var eventHandler: EventHandlerRef?

    func applicationDidFinishLaunching(_ notification: Notification) {
        installHotKeyHandler()
        registerShortcut()
        observeShortcutChanges()
    }

    func applicationWillTerminate(_ notification: Notification) {
        unregisterShortcut()
    }

    private func observeShortcutChanges() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(shortcutSettingsChanged),
            name: UserDefaults.didChangeNotification,
            object: nil
        )
    }

    @objc private func shortcutSettingsChanged() {
        registerShortcut()
    }

    private func installHotKeyHandler() {
        guard eventHandler == nil else { return }

        var eventType = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )

        InstallEventHandler(
            GetApplicationEventTarget(),
            { _, eventRef, userData in
                guard let userData, let eventRef else { return noErr }

                let appDelegate = Unmanaged<AppDelegate>
                    .fromOpaque(userData)
                    .takeUnretainedValue()

                var hotKeyID = EventHotKeyID()
                let status = GetEventParameter(
                    eventRef,
                    EventParamName(kEventParamDirectObject),
                    EventParamType(typeEventHotKeyID),
                    nil,
                    MemoryLayout<EventHotKeyID>.size,
                    nil,
                    &hotKeyID
                )

                if status == noErr && hotKeyID.id == 1 {
                    appDelegate.runPanicActions()
                }

                return noErr
            },
            1,
            &eventType,
            UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque()),
            &eventHandler
        )
    }

    private func registerShortcut() {
        unregisterShortcut()

        guard let keyCode = currentKeyCode() else {
            NSLog("[PanicButton] Invalid shortcut key")
            return
        }

        let modifiers = currentCarbonModifiers()

        guard modifiers != 0 else {
            NSLog("[PanicButton] Refusing to register shortcut without modifiers")
            return
        }

        let hotKeyID = EventHotKeyID(signature: OSType(0x50414E43), id: 1)

        let status = RegisterEventHotKey(
            UInt32(keyCode),
            modifiers,
            hotKeyID,
            GetApplicationEventTarget(),
            0,
            &hotKeyRef
        )

        if status == noErr {
            NSLog("[PanicButton] Hotkey registered")
        } else {
            NSLog("[PanicButton] Failed to register hotkey: \(status)")
        }
    }

    private func unregisterShortcut() {
        if let hotKeyRef {
            UnregisterEventHotKey(hotKeyRef)
            self.hotKeyRef = nil
        }
    }

    private func runPanicActions() {
        let actions = PanicActionStore.loadActions()
        PanicActionRunner().run(actions: actions)
    }

    private func currentKeyCode() -> UInt32? {
        let key = UserDefaults.standard.string(forKey: "shortcutKey") ?? "P"
        return Self.keyCodeMap[key.uppercased()]
    }

    private func currentCarbonModifiers() -> UInt32 {
        let command = UserDefaults.standard.object(forKey: "shortcutCommand") as? Bool ?? true
        let option = UserDefaults.standard.object(forKey: "shortcutOption") as? Bool ?? true
        let control = UserDefaults.standard.object(forKey: "shortcutControl") as? Bool ?? false
        let shift = UserDefaults.standard.object(forKey: "shortcutShift") as? Bool ?? false

        var modifiers: UInt32 = 0

        if command { modifiers |= UInt32(cmdKey) }
        if option { modifiers |= UInt32(optionKey) }
        if control { modifiers |= UInt32(controlKey) }
        if shift { modifiers |= UInt32(shiftKey) }

        return modifiers
    }

    private static let keyCodeMap: [String: UInt32] = [
        "A": 0,  "S": 1,  "D": 2,  "F": 3,  "H": 4,  "G": 5,
        "Z": 6,  "X": 7,  "C": 8,  "V": 9,  "B": 11,
        "Q": 12, "W": 13, "E": 14, "R": 15, "Y": 16, "T": 17,
        "1": 18, "2": 19, "3": 20, "4": 21, "6": 22, "5": 23,
        "=": 24, "9": 25, "7": 26, "-": 27, "8": 28, "0": 29,
        "]": 30, "O": 31, "U": 32, "[": 33, "I": 34, "P": 35,
        "L": 37, "J": 38, "'": 39, "K": 40, ";": 41, "\\": 42,
        ",": 43, "/": 44, "N": 45, "M": 46, ".": 47
    ]
}
