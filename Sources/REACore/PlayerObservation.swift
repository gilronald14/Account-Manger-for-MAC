import Foundation

public struct ObservedPlayer: Equatable, Hashable, Identifiable {
    public let processID: Int32
    public let launchDate: Date?
    public let bundlePath: String
    public var id: Self { self }

    public init(processID: Int32, launchDate: Date?, bundlePath: String) {
        self.processID = processID
        self.launchDate = launchDate
        self.bundlePath = bundlePath
    }

    public static func matchesCandidate(bundleIdentifier: String?, bundlePath: String) -> Bool {
        if bundleIdentifier?.lowercased() == "com.roblox.robloxplayer" {
            return bundlePath.hasSuffix(".app")
        }
        return bundleIdentifier == nil && bundlePath == "/Applications/Roblox.app/Contents/MacOS/Roblox.app"
    }
}

public struct PlayerObservation {
    public struct Event: Identifiable, Equatable {
        public enum Kind: Equatable { case appeared, disappeared }
        public let id = UUID()
        public let kind: Kind
        public let processID: Int32
        public let time: Date
    }

    public private(set) var players: [ObservedPlayer] = []
    public private(set) var events: [Event] = []
    public private(set) var hasSample = false

    public init() {}

    public mutating func update(_ sample: [ObservedPlayer], at time: Date) {
        let current = Set(sample)
        if hasSample {
            let previous = Set(players)
            let departures = players.filter { !current.contains($0) }
            let arrivals = current.subtracting(previous).sorted { $0.processID < $1.processID }
            let changes = departures.map { Event(kind: .disappeared, processID: $0.processID, time: time) }
                + arrivals.map { Event(kind: .appeared, processID: $0.processID, time: time) }
            events = Array((Array(changes.reversed()) + events).prefix(20))
        }
        players = current.sorted { $0.processID < $1.processID }
        hasSample = true
    }
}
