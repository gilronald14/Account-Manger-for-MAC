import Foundation
import Security
import XCTest
import REACore
@testable import REA

final class KeychainRecoveryTests: XCTestCase {
    func testBackupRecoveryAndStaleWriteProtection() throws {
        let service = "com.gilronald14.rea.test." + UUID().uuidString
        let store = KeychainStore(service: service)
        defer {
            SecItemDelete([
                kSecClass as String: kSecClassGenericPassword,
                kSecAttrService as String: service,
                kSecAttrAccount as String: "organizer-v1"
            ] as CFDictionary)
        }

        let first = try store.loadSnapshot()
        let stale = try store.loadSnapshot()
        var source = Organizer()
        try source.save(Account(username: "recovered_test", label: "Recovered fixture"))
        try source.add(Experience(placeID: "12345", name: "Recovered experience"))
        var recovered = first.organizer
        try recovered.mergeBackup(source.backupData())
        _ = try store.save(recovered, replacing: first.revision)

        let reopened = try store.loadSnapshot()
        XCTAssertEqual(reopened.organizer, recovered)
        XCTAssertThrowsError(try store.save(stale.organizer, replacing: stale.revision)) { error in
            guard case KeychainStore.WriteError.changed = error else {
                return XCTFail("Expected a stale revision error, received \(error)")
            }
        }
        XCTAssertEqual(try store.loadSnapshot().organizer, recovered)
    }
}