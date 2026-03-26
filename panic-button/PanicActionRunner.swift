import AppKit

struct PanicActionRunner {
    func run(actions: [PanicAction]) {
        for action in actions {
            switch action.kind {
            case .showDesktop:
                runShowDesktop()
                
            case .openWebsites:
                runOpenWebsites(from: action.websites)
                
            case .muteAudio:
                runMuteAudio()
                
            case .openApplication:
                runOpenApplication(bundleID: action.appBundleID)
            }
        }
    }
    
    private func runShowDesktop() {
        DispatchQueue.main.async {
            NSWorkspace.shared.hideOtherApplications()
            
            guard let finderURL = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.apple.finder") else {
                NSLog("[PanicButton] Finder app URL not found")
                return
            }
            
            let configuration = NSWorkspace.OpenConfiguration()
            configuration.activates = true
            
            NSWorkspace.shared.openApplication(at: finderURL, configuration: configuration) { app, error in
                if let error {
                    NSLog("[PanicButton] Hide others worked, but Finder activation failed: \(error.localizedDescription)")
                } else if app != nil {
                    NSLog("[PanicButton] Show desktop approximation success")
                } else {
                    NSLog("[PanicButton] Hide others worked, Finder activation unclear")
                }
            }
        }
    }
    
    private func runOpenWebsites(from websites: String) {
        let entries = websites
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        
        guard !entries.isEmpty else {
            NSLog("[PanicButton] No websites to open")
            return
        }
        
        for entry in entries {
            let normalized = normalizedURLString(from: entry)
            
            guard let url = URL(string: normalized) else {
                NSLog("[PanicButton] Invalid URL: \(entry)")
                continue
            }
            
            NSWorkspace.shared.open(url)
            NSLog("[PanicButton] Opened website: \(normalized)")
        }
    }
    
    private func normalizedURLString(from value: String) -> String {
        if value.hasPrefix("http://") || value.hasPrefix("https://") {
            return value
        } else {
            return "https://\(value)"
        }
    }
    
    private func runMuteAudio() {
        let script = "set volume output muted true"
        
        var error: NSDictionary?
        if let appleScript = NSAppleScript(source: script) {
            appleScript.executeAndReturnError(&error)
        }
        
        if let error {
            NSLog("[PanicButton] Mute audio failed: \(error)")
        } else {
            NSLog("[PanicButton] Run: mute audio success")
        }
    }
    
    private func runOpenApplication(bundleID: String) {
        let cleanedBundleID = bundleID.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !cleanedBundleID.isEmpty else {
            NSLog("[PanicButton] No bundle ID provided")
            return
        }
        
        let runningApps = NSRunningApplication.runningApplications(withBundleIdentifier: cleanedBundleID)
        
        if let app = runningApps.first {
            let appName = app.localizedName ?? cleanedBundleID
            
            _ = app.activate()
            
            if restoreAndActivateApplicationWithUI(appName: appName) {
                NSLog("[PanicButton] Restored/focused app: \(cleanedBundleID)")
            } else {
                NSLog("[PanicButton] Failed to restore/focus app: \(cleanedBundleID)")
            }
            
            return
        }
        
        guard let appURL = NSWorkspace.shared.urlForApplication(withBundleIdentifier: cleanedBundleID) else {
            NSLog("[PanicButton] Could not find app for bundle ID: \(cleanedBundleID)")
            return
        }
        
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = true
        
        NSWorkspace.shared.openApplication(at: appURL, configuration: configuration) { _, error in
            if let error {
                NSLog("[PanicButton] Failed to launch app: \(cleanedBundleID) - \(error.localizedDescription)")
                return
            }
            
            let appName = Bundle(url: appURL)?.object(forInfoDictionaryKey: "CFBundleName") as? String
            ?? appURL.deletingPathExtension().lastPathComponent
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                if restoreAndActivateApplicationWithUI(appName: appName) {
                    NSLog("[PanicButton] Launched and restored app: \(cleanedBundleID)")
                } else {
                    NSLog("[PanicButton] Launched app, but restore/focus was incomplete: \(cleanedBundleID)")
                }
            }
        }
    }
    
    private func restoreAndActivateApplicationWithUI(appName: String) -> Bool {
        let escapedAppName = appName.replacingOccurrences(of: "\"", with: "\\\"")
        
        let script = """
        tell application "System Events"
            if not (exists process "\(escapedAppName)") then return false
        
            tell process "\(escapedAppName)"
                set frontmost to true
        
                repeat with w in windows
                    try
                        set value of attribute "AXMinimized" of w to false
                    end try
        
                    try
                        perform action "AXRaise" of w
                    end try
                end repeat
            end tell
        end tell
        
        tell application "\(escapedAppName)" to activate
        return true
        """
        
        var error: NSDictionary?
        let appleScript = NSAppleScript(source: script)
        let result = appleScript?.executeAndReturnError(&error)
        
        if let error {
            NSLog("[PanicButton] UI restore script failed for \(appName): \(error)")
            return false
        }
        
        return result?.booleanValue ?? true
    }
}
