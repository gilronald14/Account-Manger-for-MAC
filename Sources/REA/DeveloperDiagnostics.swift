import Foundation
import Combine

extension Notification.Name {
    static let reaClearPublicImages = Notification.Name("REA.ClearPublicImages")
}

@MainActor
final class DeveloperDiagnostics: ObservableObject {
    enum Code: String {
        case browserAccepted = "Browser handoff accepted"
        case browserRejected = "Browser handoff rejected"
        case metadataSaved = "Local metadata saved"
    }
    struct Event: Identifiable {
        let id = UUID()
        let time = Date()
        let code: Code
    }
    static let shared = DeveloperDiagnostics()
    @Published private(set) var events: [Event] = []
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) { self.defaults = defaults }

    func record(_ code: Code) {
        guard defaults.bool(forKey: "developerDiagnostics"),
              defaults.bool(forKey: "verboseDiagnostics") else { return }
        events.append(Event(code: code))
        if events.count > 50 { events.removeFirst(events.count - 50) }
    }

    func clear() { events.removeAll() }
}
