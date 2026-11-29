import Foundation
import XCTest
@testable import REACore

final class ProfileOrderingTests: XCTestCase {
    func testLegacyPayloadReordersWithinGroupAndReloads() throws {
        let legacy = """
        {
          "accounts": [
            {"id":"00000000-0000-0000-0000-000000000001","username":"First","label":"","group":"Team"},
            {"id":"00000000-0000-0000-0000-000000000002","username":"Other","label":""},
            {"id":"00000000-0000-0000-0000-000000000003","username":"Second","label":"","group":"Team"}
          ],
          "experiences": []
        }
        """
        var organizer = try JSONDecoder().decode(Organizer.self, from: Data(legacy.utf8))
        let first = try XCTUnwrap(organizer.accounts.first)
        let second = try XCTUnwrap(organizer.accounts.last)

        XCTAssertFalse(organizer.canMoveAccount(first.id, .up))
        XCTAssertTrue(organizer.canMoveAccount(first.id, .down))
        organizer.moveAccount(first.id, .down)
        XCTAssertEqual(organizer.accounts.map(\.username), ["Second", "Other", "First"])

        var restored = try JSONDecoder().decode(Organizer.self, from: JSONEncoder().encode(organizer))
        XCTAssertEqual(restored, organizer)
        XCTAssertFalse(restored.canMoveAccount(second.id, .up))
        XCTAssertFalse(restored.canMoveAccount(first.id, .down))
        restored.moveAccount(first.id, .up)
        XCTAssertEqual(restored.accounts.map(\.username), ["First", "Other", "Second"])
    }

    func testMissingIDsAndGroupBoundariesLeaveOrderIntact() throws {
        var organizer = Organizer()
        let solo = try Account(username: "Solo", label: "")
        try organizer.save(solo)
        try organizer.save(Account(username: "Other", label: "", group: "Team"))
        let original = organizer
        let missing = UUID()

        XCTAssertFalse(organizer.canMoveAccount(missing, .up))
        XCTAssertFalse(organizer.canMoveAccount(solo.id, .down))
        organizer.moveAccount(missing, .up)
        organizer.moveAccount(solo.id, .down)
        XCTAssertEqual(organizer, original)
    }
}
