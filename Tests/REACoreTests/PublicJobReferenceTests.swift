import Foundation
import XCTest
@testable import REACore

final class PublicJobReferenceTests: XCTestCase {
    private let job = "01234567-89ab-cdef-0123-456789abcdef"

    func testCanonicalReferenceRequiresPlaceAndRejectsNonUUIDInput() throws {
        let account = try Account(username: "Example", label: "", preferredPlaceID: "00042",
                                  preferredJobID: " \(job.uppercased()) ")
        XCTAssertEqual(account.preferredPlaceID, "42")
        XCTAssertEqual(account.preferredJobID, job)
        for value in ["not-a-job", job.replacingOccurrences(of: "-", with: ""), "{\(job)}",
                      "https://www.roblox.com/games/42?jobId=\(job)", String(repeating: "x", count: 36)] {
            XCTAssertThrowsError(try Account(username: "Example", label: "", preferredPlaceID: "42",
                                            preferredJobID: value), value)
        }
        XCTAssertThrowsError(try Account(username: "Example", label: "", preferredJobID: job))
        XCTAssertNil(try Account(username: "Example", label: "", preferredJobID: " ").preferredJobID)
    }

    func testReferenceSurvivesEditsGroupsHandoffReloadAndBackupAndClearsExplicitly() throws {
        var organizer = Organizer()
        let account = try Account(username: "Example", label: "", group: "Team",
                                  preferredPlaceID: "42", preferredJobID: job)
        try organizer.save(account)
        try organizer.editAccount(id: account.id, username: "Example", label: "Alias", notes: "", group: "Team")
        try organizer.renameGroup("Team", to: "Other")
        try organizer.recordProfileHandoff(account.id, placeID: "99")
        try organizer.removeGroup("Other")
        let restored = try JSONDecoder().decode(Organizer.self, from: JSONEncoder().encode(organizer))
        XCTAssertEqual(restored.accounts.first?.preferredJobID, job)
        XCTAssertEqual(restored.accounts.first?.preferredPlaceID, "42")
        var backup = Organizer()
        try backup.mergeBackup(restored.backupData())
        XCTAssertEqual(backup.accounts.first?.preferredJobID, job)
        XCTAssertEqual(backup.accounts.first?.preferredPlaceID, "42")
        XCTAssertNotEqual(backup.accounts.first?.id, account.id)
        XCTAssertNil(backup.accounts.first?.lastUsed)
        let before = organizer
        XCTAssertThrowsError(try organizer.editAccount(id: account.id, username: "Example", label: "", notes: "",
                                                       group: "", preferredPlaceID: "99"))
        XCTAssertEqual(organizer, before)
        XCTAssertThrowsError(try organizer.editAccount(id: account.id, username: "Example", label: "", notes: "",
                                                       group: "", preferredPlaceID: "99", preferredJobID: job))
        XCTAssertEqual(organizer, before)
        var equivalent = organizer
        try equivalent.editAccount(id: account.id, username: "Example", label: "Alias", notes: "", group: "",
                                   preferredPlaceID: "00042")
        XCTAssertEqual(equivalent.accounts.first?.preferredJobID, job)
        var replacement = organizer
        let otherJob = "aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee"
        try replacement.editAccount(id: account.id, username: "Example", label: "Alias", notes: "", group: "",
                                    preferredPlaceID: "99", preferredJobID: otherJob)
        XCTAssertEqual(replacement.accounts.first?.preferredPlaceID, "99")
        XCTAssertEqual(replacement.accounts.first?.preferredJobID, otherJob)
        try replacement.editAccount(id: account.id, username: "Example", label: "Alias", notes: "", group: "",
                                    preferredPlaceID: "100", preferredJobID: "")
        XCTAssertEqual(replacement.accounts.first?.preferredPlaceID, "100")
        XCTAssertNil(replacement.accounts.first?.preferredJobID)
        XCTAssertThrowsError(try organizer.editAccount(id: account.id, username: "Example", label: "", notes: "",
                                                       group: "", preferredPlaceID: ""))
        XCTAssertEqual(organizer, before)
        try organizer.editAccount(id: account.id, username: "Example", label: "", notes: "", group: "",
                                  preferredJobID: "")
        XCTAssertNil(organizer.accounts.first?.preferredJobID)
        XCTAssertEqual(organizer.accounts.first?.preferredPlaceID, "42")
        try organizer.editAccount(id: account.id, username: "Example", label: "", notes: "", group: "",
                                  preferredPlaceID: "")
        XCTAssertNil(organizer.accounts.first?.preferredPlaceID)
        let cleared = try JSONDecoder().decode(Organizer.self, from: JSONEncoder().encode(organizer))
        XCTAssertNil(cleared.accounts.first?.preferredJobID)
        XCTAssertNil(cleared.accounts.first?.preferredPlaceID)
    }

    func testLegacyAndInvalidBackupPreserveExistingOrganizerAtomically() throws {
        let legacy = #"{"accounts":[{"id":"00000000-0000-0000-0000-000000000001","username":"Legacy","label":""}],"experiences":[]}"#
        var organizer = try JSONDecoder().decode(Organizer.self, from: Data(legacy.utf8))
        XCTAssertNil(organizer.accounts.first?.preferredJobID)
        let before = organizer
        let payload = """
        {"version":2,"groups":[{"name":"PartialGroup","isCollapsed":false}],"profiles":[
        {"id":"00000000-0000-0000-0000-000000000002","username":"Partial","label":"","preferredPlaceID":"42","preferredJobID":"\(job)"},
        {"id":"00000000-0000-0000-0000-000000000003","username":"BrokenJob","label":"","preferredPlaceID":"42","preferredJobID":"not-a-job"}],"favorites":[]}
        """
        XCTAssertThrowsError(try organizer.mergeBackup(Data(payload.utf8)))
        XCTAssertEqual(organizer, before)
    }
}
