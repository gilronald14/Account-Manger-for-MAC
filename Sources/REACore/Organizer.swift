import Foundation

public struct Account: Identifiable, Codable, Equatable {
    public let id: UUID
    public let username: String
    public let label: String
    public let notes: String?
    public let group: String?

    public init(id: UUID = UUID(), username: String, label: String, notes: String = "", group: String = "") throws {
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
        let trimmedNotes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedGroup = group.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmedNotes.count <= 500, trimmedGroup.count <= 60 else { throw InputError.profileDetails }
        self.notes = trimmedNotes.isEmpty ? nil : trimmedNotes
        self.group = trimmedGroup.isEmpty ? nil : trimmedGroup
    }
}

public struct Experience: Identifiable, Codable, Equatable {
    public var id: String { placeID }
    public let placeID: String
    public let name: String

    public init(placeID: String, name: String) throws {
        let title = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let destination = try ExperienceDestination(input: placeID)
        guard !title.isEmpty, title.count <= 60 else { throw InputError.label }
        self.placeID = destination.placeID
        self.name = title
    }

    public var url: URL? {
        ExperienceDestination.publicURL(forPlaceID: placeID)
    }
}

public enum InputError: LocalizedError {
    case username, label, placeID, duplicate, profileDetails

    public var errorDescription: String? {
        switch self {
        case .username: return "Enter up to 20 letters, digits, or underscores for the username."
        case .label: return "Enter a name of up to 60 characters. Account labels may be left blank."
        case .placeID: return "Enter a numeric place ID or a public HTTPS Roblox experience link."
        case .profileDetails: return "Use up to 500 characters for notes and 60 for a group name."
        case .duplicate: return "This entry is already saved."
        }
    }
}

public struct Organizer: Codable, Equatable {
    public enum AccountMove {
        case up, down
    }

    public private(set) var accounts: [Account] = []
    public private(set) var experiences: [Experience] = []
    private var recentHandoffs: [String]?

    public var recentExperiences: [Experience] {
        let favorites = Dictionary(experiences.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        return (recentHandoffs ?? []).compactMap { favorites[$0] }
    }

    public init() {}

    private enum CodingKeys: String, CodingKey {
        case accounts, experiences, recentHandoffs
    }

    public init(from decoder: Decoder) throws {
        let payload = try decoder.container(keyedBy: CodingKeys.self)
        let storedAccounts = try payload.decode([Account].self, forKey: .accounts)
        let storedExperiences = try payload.decode([Experience].self, forKey: .experiences)
        accounts = try storedAccounts.map {
            try Account(id: $0.id, username: $0.username, label: $0.label,
                        notes: $0.notes ?? "", group: $0.group ?? "")
        }
        experiences = try storedExperiences.map {
            try Experience(placeID: $0.placeID, name: $0.name)
        }
        let placeIDs = Set(experiences.map(\.id))
        guard Set(accounts.map(\.id)).count == accounts.count,
              Set(accounts.map { $0.username.lowercased() }).count == accounts.count,
              placeIDs.count == experiences.count else {
            throw DecodingError.dataCorrupted(.init(
                codingPath: payload.codingPath, debugDescription: "Duplicate organizer records."
            ))
        }
        if let history = try payload.decodeIfPresent([String].self, forKey: .recentHandoffs) {
            var seen = Set<String>()
            var retained: [String] = []
            for placeID in history where placeIDs.contains(placeID) && seen.insert(placeID).inserted {
                retained.append(placeID)
                if retained.count == 10 { break }
            }
            recentHandoffs = retained
        }
    }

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

    @discardableResult
    public mutating func importUsernames(_ input: String) throws -> Int {
        guard input.utf8.count <= 24_000 else { throw InputError.profileDetails }
        let candidates = try input.split(whereSeparator: \.isNewline).compactMap { line -> Account? in
            let username = line.trimmingCharacters(in: .whitespaces)
            return username.isEmpty ? nil : try Account(username: username, label: "")
        }
        var seen = Set(accounts.map { $0.username.lowercased() })
        let additions = candidates.filter { seen.insert($0.username.lowercased()).inserted }
        accounts.append(contentsOf: additions)
        return additions.count
    }

    public mutating func renameGroup(_ oldName: String, to newName: String) throws {
        let target = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !target.isEmpty, target.count <= 60 else { throw InputError.profileDetails }
        guard oldName == target || !accounts.contains(where: { $0.group == target }) else {
            throw InputError.duplicate
        }
        accounts = try accounts.map { account in
            guard account.group == oldName else { return account }
            return try Account(id: account.id, username: account.username, label: account.label,
                               notes: account.notes ?? "", group: target)
        }
    }

    public mutating func removeGroup(_ name: String) throws {
        accounts = try accounts.map { account in
            guard account.group == name else { return account }
            return try Account(id: account.id, username: account.username, label: account.label,
                               notes: account.notes ?? "")
        }
    }

    public mutating func recordHandoff(_ placeID: String) {
        guard experiences.contains(where: { $0.id == placeID }) else { return }
        let previous = (recentHandoffs ?? []).filter { $0 != placeID }
        recentHandoffs = [placeID] + previous.prefix(9)
    }

    public mutating func removeAccount(_ id: UUID) {
        accounts.removeAll { $0.id == id }
    }

    public func canMoveAccount(_ id: UUID, _ direction: AccountMove) -> Bool {
        moveIndices(for: id, direction) != nil
    }

    public mutating func moveAccount(_ id: UUID, _ direction: AccountMove) {
        guard let (source, destination) = moveIndices(for: id, direction) else { return }
        accounts.swapAt(source, destination)
    }

    private func moveIndices(for id: UUID, _ direction: AccountMove) -> (Int, Int)? {
        guard let source = accounts.firstIndex(where: { $0.id == id }) else { return nil }
        let group = accounts[source].group
        let destination: Int?
        switch direction {
        case .up:
            destination = accounts[..<source].lastIndex { $0.group == group }
        case .down:
            destination = accounts[(source + 1)...].firstIndex { $0.group == group }
        }
        return destination.map { (source, $0) }
    }

    public mutating func removeExperience(_ id: String) {
        experiences.removeAll { $0.id == id }
        recentHandoffs?.removeAll { $0 == id }
    }
}
