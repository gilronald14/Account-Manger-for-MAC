import Foundation
import XCTest
import REACore
@testable import REA

final class ProfileMetadataDraftTests: XCTestCase {
    func testCredentialNamedFieldsAndKnownCookieMarkersAreRejectedWithoutEcho() throws {
        for name in ["Password", "Access Token", "API_Key", " .ROBLOSECURITY ", "Recovery code"] {
            var draft = ProfileMetadataDraft()
            draft.fields = [.init(name: name, value: "synthetic")]
            XCTAssertThrowsError(try draft.validatedFields()) { error in
                XCTAssertFalse(error.localizedDescription.contains("synthetic"))
            }
        }
        var draft = ProfileMetadataDraft()
        draft.fields = [.init(name: "Role", value: ".ROBLOSECURITY synthetic")]
        XCTAssertThrowsError(try draft.validatedFields())
        draft.fields = [.init(name: "Role", value: "_|WARNING:" + "-DO-NOT-SHARE-THIS synthetic")]
        XCTAssertThrowsError(try draft.validatedFields())
        draft.fields = [.init(name: "Role", value: "Builder")]
        XCTAssertEqual(try draft.validatedFields(), [try AccountField(name: "Role", value: "Builder")])
    }

    func testCustomFieldValidationIsAtomicAndBackupRoundTrips() throws {
        var organizer = Organizer()
        let account = try Account(username: "Example", label: "", customFields: [
            AccountField(name: "Role", value: "Builder")
        ], preferredPlaceID: "42", preferredJobID: "01234567-89ab-cdef-0123-456789abcdef")
        XCTAssertEqual(ProfileMetadataDraft(account: account).preferredJobID, account.preferredJobID)
        XCTAssertEqual(ProfileMetadataDraft().preferredJobID, "")
        try organizer.save(account)
        let before = organizer
        for fields in [
            [try AccountField(name: "Role", value: "One"), try AccountField(name: "role", value: "Two")],
            try (0...10).map { try AccountField(name: "Field\($0)", value: "") }
        ] {
            XCTAssertThrowsError(try organizer.editAccount(id: account.id, username: account.username,
                label: "", notes: "", group: "", customFields: fields))
            XCTAssertEqual(organizer, before)
        }
        XCTAssertThrowsError(try AccountField(name: " ", value: ""))
        XCTAssertThrowsError(try AccountField(name: String(repeating: "x", count: 41), value: ""))
        XCTAssertThrowsError(try AccountField(name: "Role", value: String(repeating: "x", count: 251)))
        try organizer.editAccount(id: account.id, username: account.username, label: "", notes: "",
                                  group: "", customFields: [AccountField(name: "Team", value: "Blue")])
        var restored = Organizer()
        try restored.mergeBackup(organizer.backupData())
        XCTAssertEqual(restored.accounts.first?.customFields, [try AccountField(name: "Team", value: "Blue")])
        try organizer.editAccount(id: account.id, username: account.username, label: "", notes: "",
                                  group: "", customFields: [])
        XCTAssertNil(organizer.accounts.first?.customFields)
    }
}
