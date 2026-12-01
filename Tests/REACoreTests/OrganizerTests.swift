import Foundation
import XCTest
@testable import REACore

final class OrganizerTests: XCTestCase {

    func testFavoriteOrderPersistsWithoutReorderingRecentHandoffs() throws {
        var organizer = Organizer()
        for id in ["1", "2", "3"] { try organizer.add(Experience(placeID: id, name: "Favorite " + id)) }
        organizer.recordHandoff("1")
        organizer.recordHandoff("2")
        XCTAssertFalse(organizer.canMoveExperience("1", .up))
        XCTAssertFalse(organizer.canMoveExperience("3", .down))
        XCTAssertFalse(organizer.canMoveExperience("missing", .up))
        organizer.moveExperience("missing", .down)
        organizer.moveExperience("1", .up)
        XCTAssertEqual(organizer.experiences.map(\.id), ["1", "2", "3"])
        organizer.moveExperience("3", .up)
        organizer.moveExperience("3", .up)
        XCTAssertEqual(organizer.experiences.map(\.id), ["3", "1", "2"])
        XCTAssertEqual(organizer.recentExperiences.map(\.id), ["2", "1"])
        let restored = try JSONDecoder().decode(Organizer.self, from: JSONEncoder().encode(organizer))
        XCTAssertEqual(restored, organizer)
        var recovered = Organizer()
        try recovered.mergeBackup(organizer.backupData())
        XCTAssertEqual(recovered.experiences, organizer.experiences)
        XCTAssertTrue(recovered.recentExperiences.isEmpty)
    }

    func testAccountEditingAndDuplicateDetection() throws {
        var organizer = Organizer()
        let first = try Account(username: " Player_1 ", label: " Main ")
        try organizer.save(first)
        XCTAssertEqual(organizer.accounts.first?.label, "Main")
        XCTAssertThrowsError(try organizer.save(Account(username: "player_1", label: "")))

        let updated = try Account(id: first.id, username: "Player_2", label: "")
        try organizer.save(updated)
        XCTAssertEqual(organizer.accounts, [updated])
        organizer.removeAccount(updated.id)
        XCTAssertTrue(organizer.accounts.isEmpty)
    }

    func testExperienceURLAndInvalidInput() throws {
        let experience = try Experience(placeID: " 000123 ", name: "Test place")
        XCTAssertEqual(experience.url?.absoluteString, "https://www.roblox.com/games/123")
        for input in ["0", "-5", "+1", "123/456", "https://example.com/123", "１２３", "18446744073709551616"] {
            XCTAssertThrowsError(try Experience(placeID: input, name: "Test"))
        }
        XCTAssertThrowsError(try Account(username: "someone@example.com", label: ""))
        XCTAssertThrowsError(try Account(username: "player", label: String(repeating: "x", count: 61)))
    }

    func testPersistenceRoundTripAndBookmarkRemoval() throws {
        var original = Organizer()
        try original.save(Account(username: "Player", label: "Main"))
        let bookmark = try Experience(placeID: "123", name: "Test")
        try original.add(bookmark)
        XCTAssertThrowsError(try original.add(Experience(placeID: "0123", name: "Duplicate")))

        var decoded = try JSONDecoder().decode(Organizer.self, from: JSONEncoder().encode(original))
        XCTAssertEqual(decoded, original)
        decoded.removeExperience(bookmark.id)
        XCTAssertTrue(decoded.experiences.isEmpty)
        XCTAssertEqual(decoded.accounts, original.accounts)
    }
}
