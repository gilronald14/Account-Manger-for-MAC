import Foundation

private struct BackupGroup: Codable {
    let name: String
    let isCollapsed: Bool
}

private struct BackupPayload: Codable {
    let version: Int
    let profiles: [Account]
    let favorites: [Experience]
    let groups: [BackupGroup]?
}

public enum BackupError: LocalizedError {
    case invalid

    public var errorDescription: String? {
        "Choose a valid REA organizer backup smaller than 1 MB."
    }
}

public extension Organizer {
    static var maximumBackupSize: Int { 1_000_000 }

    func backupData(accountIDs: Set<UUID>? = nil) throws -> Data {
        if let accountIDs {
            guard !accountIDs.isEmpty, accountIDs.isSubset(of: Set(accounts.map(\.id))) else {
                throw BackupError.invalid
            }
        }
        let included = accounts.filter { accountIDs?.contains($0.id) ?? true }
        let profiles = try included.map {
            try Account(id: $0.id, username: $0.username, label: $0.label, notes: $0.notes ?? "",
                        group: $0.group ?? "", description: $0.description ?? "",
                        customFields: $0.customFields ?? [], preferredPlaceID: $0.preferredPlaceID,
                        createdAt: $0.createdAt, modifiedAt: $0.modifiedAt, publicUserID: $0.publicUserID, preferredJobID: $0.preferredJobID)
        }
        let includedGroups = Set(included.compactMap(\.group))
        let groupMetadata = groups.filter { accountIDs == nil || includedGroups.contains($0.name) }
            .map { BackupGroup(name: $0.name, isCollapsed: $0.isCollapsed) }
        let data = try JSONEncoder().encode(BackupPayload(version: 2, profiles: profiles,
                                                          favorites: accountIDs == nil ? experiences : [], groups: groupMetadata))
        guard data.count < Self.maximumBackupSize else { throw BackupError.invalid }
        return data
    }

    mutating func mergeBackup(_ data: Data) throws {
        guard data.count < Self.maximumBackupSize,
              let backup = try? JSONDecoder().decode(BackupPayload.self, from: data),
              [1, 2].contains(backup.version) else { throw BackupError.invalid }

        var draft = self
        var usernames = Set(accounts.map { $0.username.lowercased() })
        var places = Set(experiences.map(\.id))
        var knownGroups = Set(groups.map(\.name))
        var importedGroups = Set<String>()
        for group in backup.groups ?? [] {
            let name = group.name.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !name.isEmpty, name.count <= 60, importedGroups.insert(name).inserted else {
                throw BackupError.invalid
            }
            if knownGroups.insert(name).inserted {
                try draft.createGroup(name)
                try draft.setGroupCollapsed(name, to: group.isCollapsed)
            }
        }
        for profile in backup.profiles {
            let entry = try Account(username: profile.username, label: profile.label,
                                    notes: profile.notes ?? "", group: profile.group ?? "",
                                    description: profile.description ?? "", customFields: profile.customFields ?? [],
                                    preferredPlaceID: profile.preferredPlaceID,
                                    createdAt: profile.createdAt, modifiedAt: profile.modifiedAt, publicUserID: profile.publicUserID, preferredJobID: profile.preferredJobID)
            if usernames.insert(entry.username.lowercased()).inserted {
                try draft.save(entry)
            }
        }
        for favorite in backup.favorites {
            let entry = try Experience(placeID: favorite.placeID, name: favorite.name)
            if places.insert(entry.id).inserted {
                try draft.add(entry)
            }
        }
        self = draft
    }
}
