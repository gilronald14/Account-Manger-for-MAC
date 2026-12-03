import CryptoKit
import Darwin
import Foundation
import Security
import REACore

struct KeychainStore {
    struct Revision: Equatable {
        fileprivate let fingerprint: SHA256.Digest?

        fileprivate init(_ data: Data?) {
            fingerprint = data.map { SHA256.hash(data: $0) }
        }
    }

    struct Snapshot {
        let organizer: Organizer
        let revision: Revision
    }

    struct UnreadableSnapshot: LocalizedError {
        fileprivate let originalData: Data
        fileprivate var revision: Revision { Revision(originalData) }

        var errorDescription: String? {
            "Saved organizer data could not be read. It has not been changed. Retry Keychain or restore a validated organizer backup."
        }
    }

    enum WriteError: LocalizedError {
        case storeBusy
        case changed

        var errorDescription: String? {
            switch self {
            case .storeBusy: return "Another REA instance is saving. Try again."
            case .changed: return "The organizer changed in another REA instance. Reload it before saving."
            }
        }
    }

    private let query: [String: Any]

    init(service: String? = nil) {
        query = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service ?? Self.defaultService(),
            kSecAttrAccount as String: "organizer-v1"
        ]
        #if DEBUG
        if service == nil { _ = Self.seededGUIFixture }
        #endif
    }

    private static func defaultService() -> String {
        #if DEBUG
        if let requested = ProcessInfo.processInfo.environment["REA_GUI_KEYCHAIN_SERVICE"] {
            let prefix = "com.gilronald14.rea.gui-test."
            guard ProcessInfo.processInfo.environment["RUNNER_ENVIRONMENT"] == "github-hosted",
                  requested.hasPrefix(prefix),
                  UUID(uuidString: String(requested.dropFirst(prefix.count))) != nil else {
                preconditionFailure("Invalid hosted GUI test Keychain service.")
            }
            return requested
        }
        #endif
        return "com.gilronald14.rea"
    }


    #if DEBUG
    private static let seededGUIFixture: Void = {
        let environment = ProcessInfo.processInfo.environment
        guard environment["REA_GUI_SEED_UNREADABLE"] == "1" else { return }
        guard environment["REA_GUI_KEYCHAIN_SERVICE"] != nil else {
            preconditionFailure("Hosted fixture requires an isolated service.")
        }
        let service = KeychainStore.defaultService()
        let item: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: "organizer-v1",
            kSecValueData as String: Data("REA_GUI_UNREADABLE".utf8)
        ]
        precondition(SecItemAdd(item as CFDictionary, nil) == errSecSuccess,
                     "Could not create isolated hosted fixture.")
    }()

    func verifyHostedGUIUnchanged(_ unreadable: UnreadableSnapshot) {
        let environment = ProcessInfo.processInfo.environment
        guard environment["RUNNER_ENVIRONMENT"] == "github-hosted",
              environment["REA_GUI_SEED_UNREADABLE"] == "1",
              (query[kSecAttrService as String] as? String) == environment["REA_GUI_KEYCHAIN_SERVICE"] else { return }
        do {
            let current = try readData()
            precondition(current == unreadable.originalData,
                         "Hosted unreadable fixture bytes changed before confirmation.")
            var inspection = query
            inspection.removeValue(forKey: kSecAttrAccount as String)
            inspection[kSecMatchLimit as String] = kSecMatchLimitAll
            inspection[kSecReturnAttributes as String] = true
            var result: CFTypeRef?
            try check(SecItemCopyMatching(inspection as CFDictionary, &result))
            precondition((result as? [[String: Any]])?.count == 1,
                         "Hosted unreadable fixture item count changed before confirmation.")
            print("Hosted unreadable fixture unchanged.")
            fflush(stdout)
        } catch {
            preconditionFailure("Could not audit isolated hosted fixture.")
        }
    }
    #endif

    func loadSnapshot() throws -> Snapshot {
        let data = try readData()
        guard let data else { return Snapshot(organizer: Organizer(), revision: Revision(nil)) }
        do {
            let organizer = try JSONDecoder().decode(Organizer.self, from: data)
            return Snapshot(organizer: organizer, revision: Revision(data))
        } catch {
            throw UnreadableSnapshot(originalData: data)
        }
    }

    func save(_ organizer: Organizer, replacing expected: Revision) throws -> Revision {
        let data = try JSONEncoder().encode(organizer)
        return try withWriteLock {
            let current = try readData()
            guard Revision(current) == expected else { throw WriteError.changed }

            if current == nil {
                var item = query
                item[kSecValueData as String] = data
                try check(SecItemAdd(item as CFDictionary, nil))
            } else {
                let changes = [kSecValueData as String: data]
                try check(SecItemUpdate(query as CFDictionary, changes as CFDictionary))
            }
            return Revision(data)
        }
    }


    func recover(_ organizer: Organizer, replacing unreadable: UnreadableSnapshot, archiveID: UUID = UUID()) throws -> Revision {
        let replacement = try JSONEncoder().encode(organizer)
        return try withWriteLock {
            guard Revision(try readData()) == unreadable.revision else { throw WriteError.changed }

            var archive = query
            archive[kSecAttrAccount as String] = "organizer-recovery-" + archiveID.uuidString
            archive[kSecAttrComment as String] = "Unreadable REA organizer preserved before backup recovery."
            archive[kSecValueData as String] = unreadable.originalData
            try check(SecItemAdd(archive as CFDictionary, nil))

            let changes = [kSecValueData as String: replacement]
            try check(SecItemUpdate(query as CFDictionary, changes as CFDictionary))
            return Revision(replacement)
        }
    }

    private func readData() throws -> Data? {
        var request = query
        request[kSecReturnData as String] = true
        var result: CFTypeRef?
        let status = SecItemCopyMatching(request as CFDictionary, &result)
        if status == errSecItemNotFound { return nil }
        try check(status)
        guard let data = result as? Data else { throw CocoaError(.fileReadCorruptFile) }
        return data
    }

    private func withWriteLock<T>(_ operation: () throws -> T) throws -> T {
        let manager = FileManager.default
        let support = try manager.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                      appropriateFor: nil, create: true)
        let directory = support.appendingPathComponent("com.gilronald14.rea", isDirectory: true)
        try manager.createDirectory(at: directory, withIntermediateDirectories: true,
                                    attributes: [.posixPermissions: 0o700])
        let lockPath = directory.appendingPathComponent("organizer.lock")
        let descriptor = lockPath.path.withCString {
            Darwin.open($0, O_CREAT | O_RDWR | O_CLOEXEC | O_NOFOLLOW | O_NONBLOCK, mode_t(0o600))
        }
        guard descriptor >= 0 else { throw posixError() }
        defer { _ = Darwin.close(descriptor) }
        var information = stat()
        guard fstat(descriptor, &information) == 0 else { throw posixError() }
        guard (information.st_mode & mode_t(S_IFMT)) == mode_t(S_IFREG),
              information.st_uid == getuid() else { throw CocoaError(.fileWriteNoPermission) }
        guard flock(descriptor, LOCK_EX | LOCK_NB) == 0 else {
            if errno == EWOULDBLOCK { throw WriteError.storeBusy }
            throw posixError()
        }
        return try operation()
    }

    private func posixError() -> NSError {
        NSError(domain: NSPOSIXErrorDomain, code: Int(errno))
    }

    private func check(_ status: OSStatus) throws {
        guard status == errSecSuccess else {
            throw NSError(domain: NSOSStatusErrorDomain, code: Int(status))
        }
    }
}
