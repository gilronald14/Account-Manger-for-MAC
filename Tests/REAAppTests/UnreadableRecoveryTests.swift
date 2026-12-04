import Foundation
import Security
import XCTest
import REACore
@testable import REA

final class UnreadableRecoveryTests: XCTestCase {
    func testRecoveryPreservesOriginalBytesAndResumesSaving() throws {
        let service = "com.gilronald14.rea.test." + UUID().uuidString
        defer { removeFixture(service) }
        let store = KeychainStore(service: service)
        let raw = Data("unreadable synthetic organizer".utf8)
        try insert(raw, service: service)
        let unreadable = try unreadableSnapshot(store)
        var restored = Organizer()
        try restored.save(Account(username: "restored_test", label: "Restored"))
        try restored.add(Experience(placeID: "12345", name: "Restored favorite"))
        let revision = try store.recover(restored, replacing: unreadable)
        XCTAssertEqual(try store.loadSnapshot().organizer, restored)
        _ = try store.save(restored, replacing: revision)

        let items = try allItems(service)
        XCTAssertEqual(items.count, 2)
        let archive = try XCTUnwrap(items.first {
            ($0[kSecAttrAccount as String] as? String)?.hasPrefix("organizer-recovery-") == true
        })
        let archiveAccount = try XCTUnwrap(archive[kSecAttrAccount as String] as? String)
        var archiveQuery = query(service)
        archiveQuery[kSecAttrAccount as String] = archiveAccount
        archiveQuery[kSecReturnData as String] = true
        archiveQuery[kSecMatchLimit as String] = kSecMatchLimitOne
        var original: CFTypeRef?
        try check(SecItemCopyMatching(archiveQuery as CFDictionary, &original))
        XCTAssertEqual(original as? Data, raw)
    }

    func testStaleRecoveryDoesNotOverwriteOrArchiveAnotherWriter() throws {
        let service = "com.gilronald14.rea.test." + UUID().uuidString
        defer { removeFixture(service) }
        let store = KeychainStore(service: service)
        try insert(Data("unreadable fixture".utf8), service: service)
        let stale = try unreadableSnapshot(store)
        var newer = Organizer()
        try newer.save(Account(username: "newer_writer", label: "Keep newer data"))
        let data = try JSONEncoder().encode(newer)
        try check(SecItemUpdate(query(service) as CFDictionary,
                               [kSecValueData as String: data] as CFDictionary))
        XCTAssertThrowsError(try store.recover(Organizer(), replacing: stale)) { error in
            guard case KeychainStore.WriteError.changed = error else {
                return XCTFail("Expected stale recovery rejection.")
            }
        }
        XCTAssertEqual(try store.loadSnapshot().organizer, newer)
        XCTAssertEqual(try allItems(service).count, 1)
    }


    func testArchiveFailurePreservesPrimaryAndExistingArchive() throws {
        let service = "com.gilronald14.rea.test." + UUID().uuidString
        defer { removeFixture(service) }
        let store = KeychainStore(service: service)
        let raw = Data("unreadable primary fixture".utf8)
        try insert(raw, service: service)
        let unreadable = try unreadableSnapshot(store)
        let archiveID = UUID()
        let archiveAccount = "organizer-recovery-" + archiveID.uuidString
        let archiveBytes = Data("existing protected archive fixture".utf8)
        var archive = query(service)
        archive[kSecAttrAccount as String] = archiveAccount
        archive[kSecValueData as String] = archiveBytes
        try check(SecItemAdd(archive as CFDictionary, nil))

        XCTAssertThrowsError(try store.recover(Organizer(), replacing: unreadable, archiveID: archiveID)) { error in
            XCTAssertEqual((error as NSError).domain, NSOSStatusErrorDomain)
            XCTAssertEqual((error as NSError).code, Int(errSecDuplicateItem))
        }
        XCTAssertEqual(try readItem(service, account: "organizer-v1"), raw)
        XCTAssertEqual(try readItem(service, account: archiveAccount), archiveBytes)
        XCTAssertEqual(try allItems(service).count, 2)
        XCTAssertThrowsError(try store.loadSnapshot()) { error in
            XCTAssertTrue(error is KeychainStore.UnreadableSnapshot)
        }
    }

    func testCredentialMetadataRejectionPreservesPrimaryAndProtectedRecovery() throws {
        let service = "com.gilronald14.rea.test." + UUID().uuidString
        defer { removeFixture(service) }
        let store = KeychainStore(service: service)
        let profile: [String: Any] = [
            "id": "207B608C-A95B-452A-A762-33EB484EF2D3",
            "username": "Imported", "label": "Rejected metadata",
            "customFields": [["name": "password", "value": "synthetic-private-value"]]
        ]
        let raw = try JSONSerialization.data(withJSONObject: ["accounts": [profile], "experiences": []])
        try insert(raw, service: service)
        let unreadable = try unreadableSnapshot(store)
        XCTAssertEqual(try readItem(service, account: "organizer-v1"), raw)
        var restored = Organizer()
        let invalidBackup = try JSONSerialization.data(withJSONObject: [
            "version": 2, "profiles": [profile], "favorites": []
        ])
        XCTAssertThrowsError(try restored.mergeBackup(invalidBackup))
        XCTAssertEqual(restored, Organizer())
        XCTAssertEqual(try readItem(service, account: "organizer-v1"), raw)
        XCTAssertEqual(try allItems(service).count, 1)

        try restored.save(Account(username: "Restored", label: "Public metadata only"))
        _ = try store.recover(restored, replacing: unreadable)
        XCTAssertEqual(try store.loadSnapshot().organizer, restored)
        let archive = try XCTUnwrap(try allItems(service).first {
            ($0[kSecAttrAccount as String] as? String)?.hasPrefix("organizer-recovery-") == true
        })
        let archiveAccount = try XCTUnwrap(archive[kSecAttrAccount as String] as? String)
        XCTAssertEqual(try readItem(service, account: archiveAccount), raw)
        let exported = String(decoding: try restored.backupData(), as: UTF8.self)
        XCTAssertFalse(exported.contains("synthetic-private-value"))
    }

    private func readItem(_ service: String, account: String) throws -> Data {
        var request = query(service)
        request[kSecAttrAccount as String] = account
        request[kSecReturnData as String] = true
        request[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: CFTypeRef?
        try check(SecItemCopyMatching(request as CFDictionary, &result))
        return try XCTUnwrap(result as? Data)
    }

    private func query(_ service: String) -> [String: Any] {
        [kSecClass as String: kSecClassGenericPassword,
         kSecAttrService as String: service,
         kSecAttrAccount as String: "organizer-v1"]
    }

    private func insert(_ data: Data, service: String) throws {
        var item = query(service)
        item[kSecValueData as String] = data
        try check(SecItemAdd(item as CFDictionary, nil))
    }

    private func unreadableSnapshot(_ store: KeychainStore) throws -> KeychainStore.UnreadableSnapshot {
        do { _ = try store.loadSnapshot() }
        catch let error as KeychainStore.UnreadableSnapshot { return error }
        throw CocoaError(.fileReadCorruptFile)
    }

    private func allItems(_ service: String) throws -> [[String: Any]] {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecMatchLimit as String: kSecMatchLimitAll,
            kSecReturnAttributes as String: true
        ]
        var result: CFTypeRef?
        try check(SecItemCopyMatching(query as CFDictionary, &result))
        return try XCTUnwrap(result as? [[String: Any]])
    }

    private func removeFixture(_ service: String) {
        guard let items = try? allItems(service) else { return }
        for item in items {
            guard let account = item[kSecAttrAccount as String] as? String else { continue }
            var deletion = query(service)
            deletion[kSecAttrAccount as String] = account
            SecItemDelete(deletion as CFDictionary)
        }
    }

    private func check(_ status: OSStatus) throws {
        guard status == errSecSuccess else {
            throw NSError(domain: NSOSStatusErrorDomain, code: Int(status))
        }
    }
}
