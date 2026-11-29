import Foundation

private struct BackupPayload: Codable {
    let version: Int
    let profiles: [Account]
    let favorites: [Experience]
}

public enum BackupError: LocalizedError {
    case invalid

    public var errorDescription: String? {
        "Choose a valid REA organizer backup smaller than 1 MB."
    }
}

public extension Organizer {
    static var maximumBackupSize: Int { 1_000_000 }

    func backupData() throws -> Data {
        let data = try JSONEncoder().encode(BackupPayload(version: 1, profiles: accounts, favorites: experiences))
        guard data.count < Self.maximumBackupSize else { throw BackupError.invalid }
        return data
    }

    mutating func mergeBackup(_ data: Data) throws {
        guard data.count < Self.maximumBackupSize,
              let backup = try? JSONDecoder().decode(BackupPayload.self, from: data),
              backup.version == 1 else { throw BackupError.invalid }

        var draft = self
        var usernames = Set(accounts.map { $0.username.lowercased() })
        var places = Set(experiences.map(\.id))
        for profile in backup.profiles {
            let entry = try Account(username: profile.username, label: profile.label,
                                    notes: profile.notes ?? "", group: profile.group ?? "")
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
