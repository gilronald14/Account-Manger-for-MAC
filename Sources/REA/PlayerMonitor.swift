import AppKit
import Combine
import Dispatch
import Security
import REACore

@MainActor
final class PlayerMonitor: ObservableObject {
    @Published private(set) var observation = PlayerObservation()
    @Published private(set) var unverifiedCount = 0
    @Published private(set) var memoryPressure = "Waiting for system signal"
    @Published private(set) var thermalState = ProcessInfo.processInfo.thermalState

    private var signatures: [ObservedPlayer: Bool] = [:]
    private var memorySource: DispatchSourceMemoryPressure?
    private var isRefreshing = false

    func startSystemObservation() {
        guard memorySource == nil else { return }
        let source = DispatchSource.makeMemoryPressureSource(eventMask: [.normal, .warning, .critical], queue: .main)
        source.setEventHandler { [weak self] in
            MainActor.assumeIsolated {
                guard let event = self?.memorySource?.data else { return }
                if event.contains(.critical) {
                    self?.memoryPressure = "Critical"
                } else if event.contains(.warning) {
                    self?.memoryPressure = "Warning"
                } else if event.contains(.normal) {
                    self?.memoryPressure = "Normal"
                }
            }
        }
        memorySource = source
        source.activate()
    }

    func stopSystemObservation() {
        memorySource?.cancel()
        memorySource = nil
        memoryPressure = "Waiting for system signal"
    }

    func refresh() async {
        guard !isRefreshing else { return }
        isRefreshing = true
        defer { isRefreshing = false }
        thermalState = ProcessInfo.processInfo.thermalState
        let candidates = NSWorkspace.shared.runningApplications.compactMap(Self.describe)
        let newPaths = Set(candidates.filter { signatures[$0] == nil }.map(\.bundlePath))
        let checked: [String: Bool]
        if newPaths.isEmpty {
            checked = [:]
        } else {
            checked = await Task.detached(priority: .utility) {
                Dictionary(uniqueKeysWithValues: newPaths.map { ($0, Self.hasRobloxSignature($0)) })
            }.value
        }
        guard !Task.isCancelled else { return }

        let current = Set(NSWorkspace.shared.runningApplications.compactMap(Self.describe))
        signatures = signatures.filter { current.contains($0.key) }
        for player in candidates where current.contains(player) {
            if let result = checked[player.bundlePath] { signatures[player] = result }
        }
        let verified = current.filter { signatures[$0] == true }.sorted { $0.processID < $1.processID }
        unverifiedCount = current.count - verified.count
        var updated = observation
        updated.update(verified, at: Date())
        observation = updated
    }

    func activate(_ player: ObservedPlayer) -> Bool {
        guard signatures[player] == true, player.launchDate != nil,
              let running = NSWorkspace.shared.runningApplications.first(where: { Self.describe($0) == player })
        else { return false }
        if #available(macOS 14.0, *) {
            return running.activate(from: .current)
        }
        return running.activate(options: [])
    }

    private static func describe(_ app: NSRunningApplication) -> ObservedPlayer? {
        guard !app.isTerminated, app.processIdentifier > 0,
              let path = app.bundleURL?.standardizedFileURL.path,
              ObservedPlayer.matchesCandidate(bundleIdentifier: app.bundleIdentifier, bundlePath: path)
        else { return nil }
        return ObservedPlayer(processID: app.processIdentifier, launchDate: app.launchDate, bundlePath: path)
    }

    nonisolated private static func hasRobloxSignature(_ path: String) -> Bool {
        // Roblox publishes this Team ID in its official Studio installer verification guidance.
        let expression = "anchor apple generic and certificate leaf[subject.OU] = \"2CFABCH843\""
        var requirement: SecRequirement?
        guard SecRequirementCreateWithString(expression as CFString, [], &requirement) == errSecSuccess,
              let requirement else { return false }
        var code: SecStaticCode?
        guard SecStaticCodeCreateWithPath(URL(fileURLWithPath: path) as CFURL, [], &code) == errSecSuccess,
              let code else { return false }
        return SecStaticCodeCheckValidity(code, [], requirement) == errSecSuccess
    }
}
