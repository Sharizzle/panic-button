import Foundation

enum PanicActionKind: String, CaseIterable, Codable, Identifiable, Equatable {
    case showDesktop
    case openWebsites
    case muteAudio
    case openApplication

    var id: String { rawValue }

    var title: String {
        switch self {
        case .showDesktop:
            return "Hide all windows and go to desktop"
        case .openWebsites:
            return "Open browser window with websites"
        case .muteAudio:
            return "Mute audio"
        case .openApplication:
            return "Open or focus application"
        }
    }
}

struct PanicAction: Identifiable, Codable, Equatable {
    var id = UUID()
    var kind: PanicActionKind
    var websites: String = ""
    var appBundleID: String = ""
    var appName: String = ""
}
