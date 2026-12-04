import Foundation

public struct AccountField: Codable, Equatable {
    public let name: String
    public let value: String

    private static let credentialNames: Set<String> = [
        "password", "passwd", "passphrase", "cookie", "cookies", "roblosecurity",
        "token", "accesstoken", "refreshtoken", "authtoken", "authorization",
        "authenticationticket", "loginticket", "apikey", "secret", "clientsecret",
        "otp", "totp", "recoverycode", "backupcode"
    ]

    public init(name: String, value: String) throws {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let value = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, name.count <= 40, value.count <= 250 else { throw InputError.profileMetadata }
        let key = name.lowercased().filter { $0.isLetter || $0.isNumber }
        guard !Self.credentialNames.contains(key),
              !value.localizedCaseInsensitiveContains(".ROBLOSECURITY"),
              !value.localizedCaseInsensitiveContains("_|WARNING:" + "-DO-NOT-SHARE-THIS")
        else { throw InputError.profileCredentials }
        self.name = name
        self.value = value
    }

    private enum CodingKeys: String, CodingKey { case name, value }

    public init(from decoder: Decoder) throws {
        let fields = try decoder.container(keyedBy: CodingKeys.self)
        try self.init(name: fields.decode(String.self, forKey: .name),
                      value: fields.decode(String.self, forKey: .value))
    }
}

public struct AccountGroup: Identifiable, Codable, Equatable {
    public let id: UUID
    public let name: String
    public var isCollapsed: Bool

    fileprivate init(id: UUID = UUID(), name: String, isCollapsed: Bool = false) throws {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, name.count <= 60 else { throw InputError.profileDetails }
        self.id = id
        self.name = name
        self.isCollapsed = isCollapsed
    }
}

public struct Account: Identifiable, Codable, Equatable {
    public let id: UUID
    public let username: String
    public let label: String
    public let notes: String?
    public let group: String?
    public let description: String?
    public let customFields: [AccountField]?
    public let preferredPlaceID: String?
    public let preferredJobID: String?
    public let publicUserID: String?
    public let lastUsed: Date?
    public let recentPlaceIDs: [String]?
    public let createdAt: Date?
    public let modifiedAt: Date?

    public init(id: UUID = UUID(), username: String, label: String, notes: String = "", group: String = "",
                description: String = "", customFields: [AccountField] = [], preferredPlaceID: String? = nil,
                lastUsed: Date? = nil, recentPlaceIDs: [String]? = nil,
                createdAt: Date? = nil, modifiedAt: Date? = nil, publicUserID: String? = nil, preferredJobID: String? = nil) throws {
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
        let description = description.trimmingCharacters(in: .whitespacesAndNewlines)
        guard description.count <= 250, customFields.count <= 10,
              (recentPlaceIDs?.count ?? 0) <= 10 else { throw InputError.profileMetadata }
        let fields = try customFields.map { try AccountField(name: $0.name, value: $0.value) }
        guard Set(fields.map { $0.name.lowercased() }).count == fields.count else { throw InputError.profileMetadata }
        let preferred = preferredPlaceID?.trimmingCharacters(in: .whitespacesAndNewlines)
        self.description = description.isEmpty ? nil : description
        self.customFields = fields.isEmpty ? nil : fields
        self.preferredPlaceID = preferred == "" ? nil : try preferred.map { try ExperienceDestination(input: $0).placeID }
        let jobID = preferredJobID?.trimmingCharacters(in: .whitespacesAndNewlines)
        if let jobID, !jobID.isEmpty {
            guard jobID.utf8.count == 36, let parsed = UUID(uuidString: jobID),
                  parsed.uuidString.lowercased() == jobID.lowercased(), self.preferredPlaceID != nil
            else { throw InputError.publicJobReference }
            self.preferredJobID = parsed.uuidString.lowercased()
        } else {
            self.preferredJobID = nil
        }
        let publicID = publicUserID?.trimmingCharacters(in: .whitespacesAndNewlines)
        self.publicUserID = publicID == "" ? nil : try publicID.map { try PublicProfileDestination(input: $0).userID }
        guard [createdAt, modifiedAt].compactMap({ $0 }).allSatisfy({
            $0.timeIntervalSinceReferenceDate.isFinite && $0 >= Date.distantPast && $0 <= Date.distantFuture
        }) else { throw InputError.profileDates }
        self.createdAt = createdAt
        self.modifiedAt = modifiedAt
        self.lastUsed = lastUsed
        let history = try recentPlaceIDs?.map { try ExperienceDestination(input: $0).placeID }
        var seen = Set<String>()
        self.recentPlaceIDs = history?.filter { seen.insert($0).inserted }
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
    case username, label, placeID, duplicate, profileDetails, profileMetadata, profileCredentials, profileDates, publicProfile, publicJobReference, publicJobPlace, missingGroup, missingProfile

    public var errorDescription: String? {
        switch self {
        case .username: return "Enter up to 20 letters, digits, or underscores for the username."
        case .label: return "Enter a name of up to 60 characters. Account labels may be left blank."
        case .placeID: return "Enter a numeric place ID or a public HTTPS Roblox experience link."
        case .profileDetails: return "Use up to 500 characters for notes and 60 for a group name."
        case .duplicate: return "This entry is already saved."
        case .profileMetadata: return "Use up to 250 characters for a description and up to 10 unique fields."
        case .profileCredentials: return "Custom fields are for non-sensitive labels. Keep sign-in details in Roblox or your password manager."
        case .profileDates: return "Use valid local profile dates."
        case .publicProfile: return "Enter a positive Roblox user ID or an HTTPS Roblox public profile URL without query or fragment."
        case .publicJobReference: return "Enter a public Job ID in UUID format with a preferred Place ID, or clear the Job ID."
        case .publicJobPlace: return "Clear or change the saved public Job ID when changing its preferred Place ID."
        case .missingGroup: return "This group no longer exists."
        case .missingProfile: return "This profile no longer exists."
        }
    }
}

public struct Organizer: Codable, Equatable {
    public enum AccountMove: Equatable {
        case up, down
    }

    public private(set) var accounts: [Account] = []
    public private(set) var selectedAccountIDs = Set<UUID>()
    public private(set) var groups: [AccountGroup] = []
    public private(set) var experiences: [Experience] = []
    private var recentHandoffs: [String]?

    public var recentExperiences: [Experience] {
        let favorites = Dictionary(experiences.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        return (recentHandoffs ?? []).compactMap { favorites[$0] }
    }

    public init() {}

    private enum CodingKeys: String, CodingKey {
        case accounts, experiences, recentHandoffs, groups, selectedAccountIDs
    }

    public init(from decoder: Decoder) throws {
        let payload = try decoder.container(keyedBy: CodingKeys.self)
        let storedAccounts = try payload.decode([Account].self, forKey: .accounts)
        let storedExperiences = try payload.decode([Experience].self, forKey: .experiences)
        accounts = try storedAccounts.map { try $0.validated() }
        let savedSelection = (try? payload.decode(Set<UUID>.self, forKey: .selectedAccountIDs)) ?? []
        selectedAccountIDs = savedSelection.intersection(Set(accounts.map(\.id)))
        let storedGroups = try payload.decodeIfPresent([AccountGroup].self, forKey: .groups) ?? []
        groups = try storedGroups.map { try AccountGroup(id: $0.id, name: $0.name, isCollapsed: $0.isCollapsed) }
        var knownGroups = Set(groups.map(\.name))
        guard knownGroups.count == groups.count, Set(groups.map(\.id)).count == groups.count else {
            throw DecodingError.dataCorrupted(.init(
                codingPath: payload.codingPath, debugDescription: "Duplicate account groups."
            ))
        }
        for name in accounts.compactMap(\.group) where knownGroups.insert(name).inserted {
            groups.append(try AccountGroup(name: name))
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
        let account = try account.validated()
        guard !accounts.contains(where: {
            $0.id != account.id && $0.username.caseInsensitiveCompare(account.username) == .orderedSame
        }) else { throw InputError.duplicate }
        if let name = account.group, !groups.contains(where: { $0.name == name }) { try createGroup(name) }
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
        let createdAt = Date()
        let candidates = try input.split(whereSeparator: \.isNewline).compactMap { line -> Account? in
            let username = line.trimmingCharacters(in: .whitespaces)
            return username.isEmpty ? nil : try Account(username: username, label: "", createdAt: createdAt, modifiedAt: createdAt)
        }
        var seen = Set(accounts.map { $0.username.lowercased() })
        let additions = candidates.filter { seen.insert($0.username.lowercased()).inserted }
        accounts.append(contentsOf: additions)
        return additions.count
    }

    public mutating func createGroup(_ name: String) throws {
        let group = try AccountGroup(name: name)
        guard !groups.contains(where: { $0.name == group.name }) else { throw InputError.duplicate }
        groups.append(group)
    }

    public mutating func renameGroup(_ oldName: String, to newName: String) throws {
        let index = try groupIndex(oldName)
        let replacement = try AccountGroup(id: groups[index].id, name: newName,
                                           isCollapsed: groups[index].isCollapsed)
        guard replacement.name == oldName || !groups.contains(where: { $0.name == replacement.name }) else {
            throw InputError.duplicate
        }
        accounts = try accounts.map { account in
            guard account.group == oldName else { return account }
            return try account.reassigned(to: replacement.name)
        }
        groups[index] = replacement
    }

    public mutating func removeGroup(_ name: String) throws {
        let index = try groupIndex(name)
        accounts = try accounts.map { account in
            guard account.group == name else { return account }
            return try account.reassigned(to: "")
        }
        groups.remove(at: index)
    }

    public mutating func setGroupCollapsed(_ name: String, to collapsed: Bool) throws {
        let index = try groupIndex(name)
        groups[index].isCollapsed = collapsed
    }

    public func canMoveGroup(_ name: String, _ direction: AccountMove) -> Bool {
        groupMoveIndices(name, direction) != nil
    }

    public mutating func moveGroup(_ name: String, _ direction: AccountMove) {
        guard let (source, destination) = groupMoveIndices(name, direction) else { return }
        groups.swapAt(source, destination)
    }

    private func groupIndex(_ name: String) throws -> Int {
        guard let index = groups.firstIndex(where: { $0.name == name }) else { throw InputError.missingGroup }
        return index
    }

    private func groupMoveIndices(_ name: String, _ direction: AccountMove) -> (Int, Int)? {
        guard let source = groups.firstIndex(where: { $0.name == name }) else { return nil }
        let destination = direction == .up ? source - 1 : source + 1
        guard groups.indices.contains(destination) else { return nil }
        return (source, destination)
    }

    public mutating func editAccount(id: UUID, username: String, label: String, notes: String, group: String,
                                     description: String? = nil, customFields: [AccountField]? = nil,
                                     preferredPlaceID: String? = nil, publicUserID: String? = nil,
                                     preferredJobID: String? = nil) throws {
        guard let account = accounts.first(where: { $0.id == id }) else { throw InputError.missingProfile }
        let preferred = preferredPlaceID.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        let replacement = try Account(id: id, username: username, label: label, notes: notes, group: group,
                         description: description ?? account.description ?? "",
                         customFields: customFields ?? account.customFields ?? [],
                         preferredPlaceID: preferred == "" ? nil : preferred ?? account.preferredPlaceID,
                         lastUsed: account.lastUsed, recentPlaceIDs: account.recentPlaceIDs,
                         createdAt: account.createdAt, modifiedAt: Date(),
                         publicUserID: publicUserID ?? account.publicUserID,
                         preferredJobID: preferredJobID ?? account.preferredJobID)
        if replacement.preferredPlaceID != account.preferredPlaceID,
           let previousJob = account.preferredJobID, replacement.preferredJobID == previousJob {
            throw InputError.publicJobPlace
        }
        try save(replacement)
    }

    public mutating func appendDescription(id: UUID, text: String) throws {
        guard let account = accounts.first(where: { $0.id == id }) else { throw InputError.missingProfile }
        guard !text.isEmpty else { return }
        try editAccount(id: id, username: account.username, label: account.label,
                        notes: account.notes ?? "", group: account.group ?? "",
                        description: (account.description ?? "") + text)
    }

    public mutating func recordProfileHandoff(_ accountID: UUID, placeID: String, at date: Date = Date()) throws {
        guard let account = accounts.first(where: { $0.id == accountID }) else { throw InputError.missingProfile }
        let placeID = try ExperienceDestination(input: placeID).placeID
        let history = (account.recentPlaceIDs ?? []).filter { $0 != placeID }
        try save(Account(id: account.id, username: account.username, label: account.label,
                         notes: account.notes ?? "", group: account.group ?? "",
                         description: account.description ?? "", customFields: account.customFields ?? [],
                         preferredPlaceID: account.preferredPlaceID, lastUsed: date,
                         recentPlaceIDs: [placeID] + history.prefix(9),
                         createdAt: account.createdAt, modifiedAt: account.modifiedAt,
                         publicUserID: account.publicUserID, preferredJobID: account.preferredJobID))
    }

    public mutating func recordHandoff(_ placeID: String) {
        guard experiences.contains(where: { $0.id == placeID }) else { return }
        let previous = (recentHandoffs ?? []).filter { $0 != placeID }
        recentHandoffs = [placeID] + previous.prefix(9)
    }

    public mutating func selectAccounts(_ ids: Set<UUID>) {
        selectedAccountIDs = ids.intersection(Set(accounts.map(\.id)))
    }

    public mutating func removeAccount(_ id: UUID) {
        accounts.removeAll { $0.id == id }
        selectedAccountIDs.remove(id)
    }

    public func canMoveAccount(_ id: UUID, _ direction: AccountMove) -> Bool {
        moveIndices(for: id, direction) != nil
    }

    public mutating func moveAccount(_ id: UUID, _ direction: AccountMove) {
        guard let (source, destination) = moveIndices(for: id, direction) else { return }
        accounts.swapAt(source, destination)
    }

    public mutating func moveAccount(_ id: UUID, before target: UUID) {
        guard id != target, let source = accounts.firstIndex(where: { $0.id == id }),
              let destination = accounts.firstIndex(where: { $0.id == target }),
              accounts[source].group == accounts[destination].group else { return }
        let group = accounts[source].group
        let indices = accounts.indices.filter { accounts[$0].group == group }
        guard let sourceOffset = indices.firstIndex(of: source),
              let destinationOffset = indices.firstIndex(of: destination) else { return }
        var ordered = indices.map { accounts[$0] }
        let account = ordered.remove(at: sourceOffset)
        ordered.insert(account, at: sourceOffset < destinationOffset ? destinationOffset - 1 : destinationOffset)
        for (index, entry) in zip(indices, ordered) {
            accounts[index] = entry
        }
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


    public func canMoveExperience(_ id: String, _ direction: AccountMove) -> Bool {
        experienceMoveIndices(id, direction) != nil
    }

    public mutating func moveExperience(_ id: String, _ direction: AccountMove) {
        guard let (source, destination) = experienceMoveIndices(id, direction) else { return }
        experiences.swapAt(source, destination)
    }

    private func experienceMoveIndices(_ id: String, _ direction: AccountMove) -> (Int, Int)? {
        guard let source = experiences.firstIndex(where: { $0.id == id }) else { return nil }
        let destination = direction == .up ? source - 1 : source + 1
        guard experiences.indices.contains(destination) else { return nil }
        return (source, destination)
    }

    public mutating func renameExperience(_ id: String, to name: String) throws {
        guard let index = experiences.firstIndex(where: { $0.id == id }) else { return }
        experiences[index] = try Experience(placeID: id, name: name)
    }

    public mutating func removeExperience(_ id: String) {
        experiences.removeAll { $0.id == id }
        recentHandoffs?.removeAll { $0 == id }
    }
}

private extension Account {
    func validated() throws -> Account {
        try reassigned(to: group ?? "", modifiedAt: modifiedAt)
    }

    func reassigned(to group: String, modifiedAt: Date? = Date()) throws -> Account {
        try Account(id: id, username: username, label: label, notes: notes ?? "", group: group,
                    description: description ?? "", customFields: customFields ?? [],
                    preferredPlaceID: preferredPlaceID, lastUsed: lastUsed, recentPlaceIDs: recentPlaceIDs,
                    createdAt: createdAt, modifiedAt: modifiedAt, publicUserID: publicUserID, preferredJobID: preferredJobID)
    }
}
