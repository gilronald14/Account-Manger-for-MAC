import Foundation
import XCTest
@testable import REACore

final class ProfileDetailsTests: XCTestCase {
    func testExistingAccountDecodesWithoutNewFields() throws {
        let json = #"{"id":"1CC91C8E-6917-4CB6-B52D-8D8C72EFDE12","username":"Player","label":"Main"}"#
        let account = try JSONDecoder().decode(Account.self, from: Data(json.utf8))
        XCTAssertEqual(account.username, "Player")
        XCTAssertNil(account.notes)
        XCTAssertNil(account.group)
    }

    func testProfileDetailsAreTrimmedValidatedAndPersisted() throws {
        let account = try Account(username: "Example_1", label: "Main", notes: " Local note ", group: " Friends ")
        var organizer = Organizer()
        try organizer.save(account)
        let decoded = try JSONDecoder().decode(Organizer.self, from: JSONEncoder().encode(organizer))
        XCTAssertEqual(decoded.accounts.first?.notes, "Local note")
        XCTAssertEqual(decoded.accounts.first?.group, "Friends")
        XCTAssertThrowsError(try Account(username: "Example_2", label: "", notes: String(repeating: "x", count: 501)))
    }

    func testUsernameImportIsAtomicAndSkipsDuplicates() throws {
        var organizer = Organizer()
        XCTAssertEqual(try organizer.importUsernames("Example_1\nexample_1\r\nExample_2"), 2)
        XCTAssertThrowsError(try organizer.importUsernames("Example_3\nplayer:password"))
        XCTAssertEqual(organizer.accounts.map(\.username), ["Example_1", "Example_2"])
    }

    func testRecentHandoffsSurviveReloadAndRemoval() throws {
        var organizer = Organizer()
        try organizer.add(Experience(placeID: "1", name: "First"))
        try organizer.add(Experience(placeID: "2", name: "Second"))
        organizer.recordHandoff("1")
        organizer.recordHandoff("2")
        organizer.recordHandoff("1")
        var decoded = try JSONDecoder().decode(Organizer.self, from: JSONEncoder().encode(organizer))
        XCTAssertEqual(decoded.recentExperiences.map(\.placeID), ["1", "2"])
        decoded.removeExperience("1")
        XCTAssertEqual(decoded.recentExperiences.map(\.placeID), ["2"])
    }

    func testGroupRenameAndRemovalPreserveProfiles() throws {
        var organizer = Organizer()
        let original = try Account(username: "Example_1", label: "Main", notes: "Local note", group: "Friends")
        try organizer.save(original)
        try organizer.save(Account(username: "Example_2", label: "", group: "Other"))
        XCTAssertThrowsError(try organizer.renameGroup("Friends", to: "Other"))
        try organizer.renameGroup("Friends", to: "Team")
        XCTAssertEqual(organizer.accounts.first?.group, "Team")
        try organizer.removeGroup("Team")
        XCTAssertNil(organizer.accounts.first?.group)
        XCTAssertEqual(organizer.accounts.first?.id, original.id)
        XCTAssertEqual(organizer.accounts.first?.notes, original.notes)
        XCTAssertEqual(organizer.accounts.last?.group, "Other")
    }
}
