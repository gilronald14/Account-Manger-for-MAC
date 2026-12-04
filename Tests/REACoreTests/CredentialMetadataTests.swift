import Foundation
import XCTest
@testable import REACore

final class CredentialMetadataTests: XCTestCase {
    func testSharedFieldPolicyAppliesToConstructionAndDecodingWithoutEcho() throws {
        let forbidden = [
            ("Password", "synthetic-private-value"), ("Access Token", "synthetic-private-value"),
            ("API_Key", "synthetic-private-value"), (" .ROBLOSECURITY ", "synthetic-private-value"),
            ("Recovery code", "synthetic-private-value"),
            ("Role", ".ROBLOSECURITY synthetic-private-value"),
            ("Role", "_|WARNING:" + "-DO-NOT-SHARE-THIS synthetic-private-value")
        ]
        for (name, value) in forbidden {
            XCTAssertThrowsError(try AccountField(name: name, value: value)) { error in
                XCTAssertFalse(error.localizedDescription.contains(value))
            }
            let data = try JSONSerialization.data(withJSONObject: ["name": name, "value": value])
            XCTAssertThrowsError(try JSONDecoder().decode(AccountField.self, from: data)) { error in
                XCTAssertFalse(error.localizedDescription.contains(value))
            }
        }
        let valid = Data(#"{"name":"Role","value":"Builder"}"#.utf8)
        XCTAssertEqual(try JSONDecoder().decode(AccountField.self, from: valid),
                       try AccountField(name: "Role", value: "Builder"))
    }

    func testCredentialMetadataCannotEnterBackupOrStoredOrganizerAtomically() throws {
        var organizer = Organizer()
        try organizer.save(Account(username: "Existing", label: "Keep me"))
        let original = organizer
        for (name, value) in [("password", "synthetic-private-value"),
                              ("Role", ".ROBLOSECURITY synthetic-private-value")] {
            let profile: [String: Any] = [
                "id": "207B608C-A95B-452A-A762-33EB484EF2D3",
                "username": "Imported", "label": "Must not import",
                "customFields": [["name": name, "value": value]]
            ]
            let backup = try JSONSerialization.data(withJSONObject: [
                "version": 2, "profiles": [profile], "favorites": []
            ])
            XCTAssertThrowsError(try organizer.mergeBackup(backup)) { error in
                XCTAssertFalse(error.localizedDescription.contains(value))
            }
            XCTAssertEqual(organizer, original)
            let stored = try JSONSerialization.data(withJSONObject: [
                "accounts": [profile], "experiences": []
            ])
            XCTAssertThrowsError(try JSONDecoder().decode(Organizer.self, from: stored))
        }
        let exported = try organizer.backupData()
        var restored = Organizer()
        try restored.mergeBackup(exported)
        XCTAssertEqual(restored.accounts.map(\.username), ["Existing"])
        XCTAssertNil(restored.accounts.first?.customFields)
    }
}
