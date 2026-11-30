import Foundation
import XCTest
@testable import REACore

final class AccountWorkspaceTests: XCTestCase {
    func testEmptyGroupOrderCollapseAndRenameSurviveReload() throws {
        var organizer = Organizer()
        try organizer.createGroup("Empty")
        try organizer.save(Account(username: "Example", label: "", group: "Occupied"))
        try organizer.setGroupCollapsed("Empty", to: true)
        let emptyID = organizer.groups.first?.id
        organizer.moveGroup("Empty", .down)
        try organizer.renameGroup("Empty", to: "Archive")

        let restored = try reload(organizer)
        XCTAssertEqual(restored, organizer)
        XCTAssertEqual(restored.groups.map(\.name), ["Occupied", "Archive"])
        XCTAssertEqual(restored.groups.last?.id, emptyID)
        XCTAssertEqual(restored.groups.last?.isCollapsed, true)
    }

    func testGroupRemovalAndOrdinaryEditingPreserveProfileMetadata() throws {
        var organizer = Organizer()
        let field = try AccountField(name: "Role", value: "Builder")
        let account = try Account(username: "Example", label: "", group: "Team", description: "Local bio",
                                  customFields: [field], preferredPlaceID: "000123")
        try organizer.save(account)

        let date = Date(timeIntervalSince1970: 100)
        try organizer.recordProfileHandoff(account.id, placeID: "44", at: date)
        try organizer.recordProfileHandoff(account.id, placeID: "123", at: date)
        try organizer.recordProfileHandoff(account.id, placeID: "44", at: date)
        try organizer.renameGroup("Team", to: "Other")
        try organizer.removeGroup("Other")
        try organizer.editAccount(id: account.id, username: "Example", label: "Alias", notes: "", group: "")

        let restored = try XCTUnwrap(reload(organizer).accounts.first)
        XCTAssertNil(restored.group)
        XCTAssertEqual(restored.description, "Local bio")
        XCTAssertEqual(restored.customFields, [field])
        XCTAssertEqual(restored.preferredPlaceID, "123")
        XCTAssertEqual(restored.recentPlaceIDs, ["44", "123"])
        XCTAssertEqual(restored.lastUsed, date)
    }

    func testDragOrderingKeepsOtherGroupSlotsAndRejectsCrossGroupMoves() throws {
        var organizer = Organizer()
        let first = try Account(username: "First", label: "", group: "Team")
        let other = try Account(username: "Other", label: "", group: "Other")
        let second = try Account(username: "Second", label: "", group: "Team")
        let third = try Account(username: "Third", label: "", group: "Team")
        for account in [first, other, second, third] {
            try organizer.save(account)
        }

        organizer.moveAccount(first.id, before: other.id)
        XCTAssertEqual(organizer.accounts.map(\.id), [first.id, other.id, second.id, third.id])
        organizer.moveAccount(third.id, before: first.id)
        XCTAssertEqual(organizer.accounts.map(\.id), [third.id, other.id, first.id, second.id])
        organizer.moveAccount(third.id, before: second.id)
        XCTAssertEqual(organizer.accounts.map(\.id), [first.id, other.id, third.id, second.id])
    }

    func testBackupRestoresEmptyGroupsAndMetadataWithoutHandoffHistory() throws {
        var original = Organizer()
        try original.createGroup("Archive")
        try original.setGroupCollapsed("Archive", to: true)
        let account = try Account(username: "Example", label: "", group: "Team", description: "Bio",
                                  customFields: [AccountField(name: "Role", value: "Builder")], preferredPlaceID: "123")
        try original.save(account)
        try original.recordProfileHandoff(account.id, placeID: "123")

        var restored = Organizer()
        try restored.mergeBackup(original.backupData())
        XCTAssertEqual(restored.groups.map(\.name), ["Archive", "Team"])
        XCTAssertEqual(restored.groups.first?.isCollapsed, true)
        XCTAssertEqual(restored.accounts.first?.customFields, account.customFields)
        XCTAssertEqual(restored.accounts.first?.preferredPlaceID, "123")
        XCTAssertNil(restored.accounts.first?.lastUsed)
        XCTAssertNil(restored.accounts.first?.recentPlaceIDs)
    }

    func testVersionOneBackupCreatesNamedGroups() throws {
        let backup = """
        {"version":1,"profiles":[
          {"id":"00000000-0000-0000-0000-000000000001","username":"Legacy","label":"","group":"Team"}
        ],"favorites":[]}
        """
        var organizer = Organizer()
        try organizer.mergeBackup(Data(backup.utf8))
        XCTAssertEqual(organizer.groups.map(\.name), ["Team"])
        XCTAssertEqual(organizer.accounts.first?.group, "Team")
    }

    private func reload(_ organizer: Organizer) throws -> Organizer {
        try JSONDecoder().decode(Organizer.self, from: JSONEncoder().encode(organizer))
    }
}
