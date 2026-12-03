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
