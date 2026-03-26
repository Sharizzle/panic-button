import Foundation

enum PanicActionStore {
    private static let actionsKey = "savedPanicActions"

    static func loadActions() -> [PanicAction] {
        guard let data = UserDefaults.standard.data(forKey: actionsKey),
              !data.isEmpty else {
            return [
                PanicAction(kind: .showDesktop),
                PanicAction(kind: .muteAudio)
            ]
        }

        do {
            return try JSONDecoder().decode([PanicAction].self, from: data)
        } catch {
            NSLog("[PanicButton] Failed to decode saved actions: \(error.localizedDescription)")
            return [
                PanicAction(kind: .showDesktop),
                PanicAction(kind: .muteAudio)
            ]
        }
    }
}
