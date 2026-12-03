import Foundation
import XCTest
@testable import REACore

final class AccountDateTests: XCTestCase {
    func testLocalDatesSurviveEditingGroupingHandoffAndBackup() throws {
        let creation = Date(timeIntervalSince1970: 1_600_000_000)
        var source = Organizer()
        let account = try Account(username: "dated_profile", label: "Dated", group: "Before",
                                  createdAt: creation, modifiedAt: creation)
        try source.save(account)
        try source.editAccount(id: account.id, username: account.username, label: "Updated", notes: "", group: "Before")
        XCTAssertEqual(source.accounts[0].createdAt, creation)
        XCTAssertGreaterThan(try XCTUnwrap(source.accounts[0].modifiedAt), creation)
        try source.renameGroup("Before", to: "After")
        let changed = source.accounts[0]
        XCTAssertEqual(changed.createdAt, creation)
        XCTAssertNotNil(changed.modifiedAt)
        try source.recordProfileHandoff(account.id, placeID: "123")
        XCTAssertEqual(source.accounts[0].modifiedAt, changed.modifiedAt)
        let decoded = try JSONDecoder().decode(Organizer.self, from: JSONEncoder().encode(source))
        XCTAssertEqual(decoded, source)
        var recovered = Organizer()
        try recovered.mergeBackup(source.backupData())
        XCTAssertEqual(recovered.accounts[0].createdAt, creation)
        XCTAssertEqual(recovered.accounts[0].modifiedAt, changed.modifiedAt)
        XCTAssertNil(recovered.accounts[0].lastUsed)
    }

    func testLegacyDatesRemainUnknownAndInvalidImportIsAtomic() throws {
        let legacy = Data("""
        {"accounts":[{"id":"AB09E882-A039-43DF-8AAC-B215ABAB7410","username":"legacy","label":""}],"experiences":[]}
        """.utf8)
        var organizer = try JSONDecoder().decode(Organizer.self, from: legacy)
        XCTAssertNil(organizer.accounts[0].createdAt)
        XCTAssertNil(organizer.accounts[0].modifiedAt)
        let before = organizer
        var payload = try XCTUnwrap(JSONSerialization.jsonObject(with: organizer.backupData()) as? [String: Any])
        var profiles = try XCTUnwrap(payload["profiles"] as? [[String: Any]])
        profiles[0]["createdAt"] = 1e100
        payload["profiles"] = profiles
        XCTAssertThrowsError(try organizer.mergeBackup(JSONSerialization.data(withJSONObject: payload)))
        XCTAssertEqual(organizer, before)
        XCTAssertThrowsError(try Account(username: "invalid_date", label: "",
                                        createdAt: Date(timeIntervalSince1970: .infinity)))
        var imported = Organizer()
        try imported.importUsernames("new_local")
        XCTAssertNotNil(imported.accounts[0].createdAt)
        XCTAssertEqual(imported.accounts[0].createdAt, imported.accounts[0].modifiedAt)
    }
}
