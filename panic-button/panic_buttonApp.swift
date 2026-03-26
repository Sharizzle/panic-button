import SwiftUI
import AppKit
import Carbon

@main
struct PanicButtonApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        MenuBarExtra {
            MenuBarView()
        } label: {
            Label("Panic Button", systemImage: "hand.raised")
        }

        Window("Settings", id: "settings") {
            SettingsView()
                .frame(width: 620, height: 500)
        }
    }
}

import SwiftUI
import AppKit

struct MenuBarView: View {
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Button {
            openSettingsWindow()
        } label: {
            Label("Settings", systemImage: "gearshape")
        }

        Divider()

        Button {
            NSApplication.shared.terminate(nil)
        } label: {
            Label("Quit", systemImage: "power")
        }
    }

    private func openSettingsWindow() {
        openWindow(id: "settings")

        DispatchQueue.main.async {
            NSApplication.shared.activate(ignoringOtherApps: true)

            if let window = NSApp.windows.first(where: { $0.title == "Settings" }) {
                if window.isMiniaturized {
                    window.deminiaturize(nil)
                }

                window.makeKeyAndOrderFront(nil)
            }
        }
    }
}
