import SwiftUI
import ServiceManagement
import UniformTypeIdentifiers


struct SettingsView: View {
    @AppStorage("shortcutKey") private var shortcutKey = "P"
    @AppStorage("shortcutCommand") private var shortcutCommand = true
    @AppStorage("shortcutOption") private var shortcutOption = true
    @AppStorage("shortcutControl") private var shortcutControl = false
    @AppStorage("shortcutShift") private var shortcutShift = false
    
    @AppStorage("savedPanicActions") private var savedPanicActions = Data()

    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled
    @State private var errorMessage: String?

    @State private var actions: [PanicAction] = []
    
    @State private var shortcutUpdatedMessage = false


    private let availableKeys = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ").map { String($0) }
    private var hasAtLeastOneModifier: Bool {
        shortcutCommand || shortcutOption || shortcutControl || shortcutShift
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                shortcutSection

                Divider()

                startupSection

                Divider()

                actionsSection

                if let errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                        .font(.caption)
                }
            }
            .padding(20)
        }
        .onAppear {
            loadActions()
        }
        .onChange(of: actions) { _, _ in
            saveActions()
        }
        .onChange(of: shortcutKey) { _, _ in
            markShortcutUpdated()
        }
        .onChange(of: shortcutCommand) { _, _ in
            markShortcutUpdated()
        }
        .onChange(of: shortcutOption) { _, _ in
            markShortcutUpdated()
        }
        .onChange(of: shortcutControl) { _, _ in
            markShortcutUpdated()
        }
        .onChange(of: shortcutShift) { _, _ in
            markShortcutUpdated()
        }
    }

    private var shortcutSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Shortcut")
                    .font(.headline)

                Text("Choose the key combination")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 12) {
                modifierToggle("⌘ Command", isOn: $shortcutCommand)
                modifierToggle("⌥ Option", isOn: $shortcutOption)
                modifierToggle("⌃ Control", isOn: $shortcutControl)
                modifierToggle("⇧ Shift", isOn: $shortcutShift)

                Spacer()

                Picker("Key", selection: $shortcutKey) {
                    ForEach(availableKeys, id: \.self) { key in
                        Text(key).tag(key)
                    }
                }
                .labelsHidden()
                .frame(width: 70)
            }

            HStack {
                Text("Current shortcut")
                    .foregroundStyle(.secondary)

                Spacer()

                Text(shortcutDisplay)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(.quaternary, in: RoundedRectangle(cornerRadius: 10))
            }

            if shortcutUpdatedMessage {
                Text("Shortcut updated")
                    .font(.caption)
                    .foregroundStyle(.green)
            }

            if !hasAtLeastOneModifier {
                Text("Choose at least one modifier key")
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
    }

    private var startupSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Open at startup")

                Text("Launch automatically when you log in")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Toggle("", isOn: $launchAtLogin)
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.small)
                .onChange(of: launchAtLogin) { _, newValue in
                    updateLaunchAtLogin(newValue)
                }
        }
    }

    private var actionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Actions")
                        .font(.headline)

                    Text("Choose what happens when the shortcut is triggered")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Menu {
                    Button("Hide all windows and go to desktop") {
                        actions.append(PanicAction(kind: .showDesktop))
                    }

                    Button("Open browser window with websites") {
                        actions.append(PanicAction(kind: .openWebsites))
                    }

                    Button("Mute audio") {
                        actions.append(PanicAction(kind: .muteAudio))
                    }

                    Button("Open or focus application") {
                        actions.append(PanicAction(kind: .openApplication))
                    }
                } label: {
                    Label("Add Action", systemImage: "plus")
                }
                .menuStyle(.borderlessButton)
            }

            if actions.isEmpty {
                Text("No actions added yet")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)
            } else {
                ForEach($actions) { $action in
                    actionRow(action: $action)
                }
            }
        }
    }

    @ViewBuilder
    private func actionRow(action: Binding<PanicAction>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(action.wrappedValue.kind.title)
                    .font(.subheadline)
                    .fontWeight(.medium)

                Spacer()

                Button {
                    moveActionUp(action.wrappedValue.id)
                } label: {
                    Image(systemName: "arrow.up")
                }
                .buttonStyle(.borderless)

                Button {
                    moveActionDown(action.wrappedValue.id)
                } label: {
                    Image(systemName: "arrow.down")
                }
                .buttonStyle(.borderless)

                Button(role: .destructive) {
                    removeAction(action.wrappedValue.id)
                } label: {
                    Image(systemName: "trash")
                }
                .buttonStyle(.borderless)
            }

            switch action.wrappedValue.kind {
            case .showDesktop:
                Text("Will hide all windows and show the desktop")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
            case .openWebsites:
                VStack(alignment: .leading, spacing: 3) {
                    Text("Websites")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    TextField(
                        "https://example.com, https://mail.google.com",
                        text: action.websites
                    )
                    .textFieldStyle(.roundedBorder)
                    
                    Text("Separate multiple websites with commas")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                
            case .muteAudio:
                Text("Will mute system audio")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
            case .openApplication:
                VStack(alignment: .leading, spacing: 3) {
                    Text("Application")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    HStack {
                        Text(action.wrappedValue.appName.isEmpty ? "No app selected" : action.wrappedValue.appName)
                            .foregroundStyle(action.wrappedValue.appName.isEmpty ? .secondary : .primary)
                            .lineLimit(1)
                        
                        Spacer()
                        
                        Button("Choose App") {
                            chooseApplication(for: action)
                        }
                    }
                    
                    if !action.wrappedValue.appBundleID.isEmpty {
                        Text(action.wrappedValue.appBundleID)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(12)
        .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 12))
    }

    private func modifierToggle(_ title: String, isOn: Binding<Bool>) -> some View {
        Toggle(title, isOn: isOn)
            .toggleStyle(.button)
            .controlSize(.small)
    }

    private var shortcutDisplay: String {
        var parts: [String] = []

        if shortcutControl { parts.append("⌃") }
        if shortcutOption { parts.append("⌥") }
        if shortcutShift { parts.append("⇧") }
        if shortcutCommand { parts.append("⌘") }

        parts.append(shortcutKey.uppercased())
        return parts.joined()
    }

    private func updateLaunchAtLogin(_ enabled: Bool) {
        errorMessage = nil

        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            launchAtLogin = (SMAppService.mainApp.status == .enabled)
            errorMessage = error.localizedDescription
        }
    }

    private func removeAction(_ id: UUID) {
        actions.removeAll { $0.id == id }
    }

    private func moveActionUp(_ id: UUID) {
        guard let index = actions.firstIndex(where: { $0.id == id }), index > 0 else { return }
        actions.swapAt(index, index - 1)
    }

    private func moveActionDown(_ id: UUID) {
        guard let index = actions.firstIndex(where: { $0.id == id }), index < actions.count - 1 else { return }
        actions.swapAt(index, index + 1)
    }

    private func loadActions() {
        guard !savedPanicActions.isEmpty else {
            actions = [
                PanicAction(kind: .showDesktop),
                PanicAction(kind: .muteAudio)
            ]
            return
        }

        do {
            actions = try JSONDecoder().decode([PanicAction].self, from: savedPanicActions)
        } catch {
            actions = [
                PanicAction(kind: .showDesktop),
                PanicAction(kind: .muteAudio)
            ]
            errorMessage = "Could not load saved actions"
        }
    }

    private func saveActions() {
        do {
            savedPanicActions = try JSONEncoder().encode(actions)
        } catch {
            errorMessage = "Could not save actions"
        }
    }
    
    private func markShortcutUpdated() {
        shortcutUpdatedMessage = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            shortcutUpdatedMessage = false
        }
    }
    
    private func chooseApplication(for action: Binding<PanicAction>) {
        let panel = NSOpenPanel()
        panel.title = "Choose an Application"
        panel.message = "Select an app to open or focus"
        panel.prompt = "Choose"
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.allowedContentTypes = [.application]

        if panel.runModal() == .OK, let url = panel.url {
            let bundle = Bundle(url: url)
            action.wrappedValue.appBundleID = bundle?.bundleIdentifier ?? ""
            action.wrappedValue.appName = url.deletingPathExtension().lastPathComponent
        }
    }
}
