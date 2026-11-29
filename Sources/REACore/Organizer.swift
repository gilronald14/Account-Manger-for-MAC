import Foundation

public struct Account: Identifiable, Codable, Equatable {
    public let id: UUID
    public let username: String
    public let label: String

    public init(id: UUID = UUID(), username: String, label: String) throws {
        let name = username.trimmingCharacters(in: .whitespacesAndNewlines)
        let alias = label.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, name.utf8.count <= 20, name.utf8.allSatisfy({
            (65...90).contains($0) || (97...122).contains($0) ||
            (48...57).contains($0) || $0 == 95
        }) else { throw InputError.username }
        guard alias.count <= 60 else { throw InputError.label }
        self.id = id
        self.username = name
        self.label = alias
    }
}

public struct Experience: Identifiable, Codable, Equatable {
    public var id: String { placeID }
    public let placeID: String
    public let name: String

    public init(placeID: String, name: String) throws {
        let input = placeID.trimmingCharacters(in: .whitespacesAndNewlines)
        let title = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let value = Self.number(input) else { throw InputError.placeID }
        guard !title.isEmpty, title.count <= 60 else { throw InputError.label }
        self.placeID = String(value)
        self.name = title
    }

    public var url: URL? {
        guard let value = Self.number(placeID) else { return nil }
        return URL(string: "https://www.roblox.com/games/\(value)")
    }

    private static func number(_ input: String) -> UInt64? {
        guard !input.isEmpty, input.utf8.allSatisfy({ (48...57).contains($0) }),
              let value = UInt64(input), value > 0 else { return nil }
        return value
    }
}

public enum InputError: LocalizedError {
    case username, label, placeID, duplicate

    public var errorDescription: String? {
        switch self {
        case .username: return "Enter up to 20 letters, digits, or underscores for the username."
        case .label: return "Enter a name of up to 60 characters. Account labels may be left blank."
        case .placeID: return "Enter the numeric place ID from the Roblox experience page."
        case .duplicate: return "This entry is already saved."
        }
    }
}

public struct Organizer: Codable, Equatable {
    public private(set) var accounts: [Account] = []
    public private(set) var experiences: [Experience] = []

    public init() {}

    public mutating func save(_ account: Account) throws {
        guard !accounts.contains(where: {
            $0.id != account.id && $0.username.caseInsensitiveCompare(account.username) == .orderedSame
        }) else { throw InputError.duplicate }
        if let index = accounts.firstIndex(where: { $0.id == account.id }) {
            accounts[index] = account
        } else {
            accounts.append(account)
        }
    }

    public mutating func add(_ experience: Experience) throws {
        guard !experiences.contains(where: { $0.id == experience.id }) else { throw InputError.duplicate }
        experiences.append(experience)
    }

    public mutating func removeAccount(_ id: UUID) {
        accounts.removeAll { $0.id == id }
    }

    public mutating func removeExperience(_ id: String) {
        experiences.removeAll { $0.id == id }
    }
}
