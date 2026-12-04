import Foundation
import XCTest
@testable import REACore

final class MetadataUtilitiesTests: XCTestCase {
    func testAppendPreservesFieldsAndHistoryAndRejectsOversizeAtomically() throws {
        var organizer = Organizer()
        let date = Date(timeIntervalSince1970: 1_700_000_000)
        let profile = try Account(username: "Example", label: "Alias", notes: "Note", group: "Team",
            description: "First", customFields: [AccountField(name: "Role", value: "Builder")],
            preferredPlaceID: "1818", lastUsed: date, recentPlaceIDs: ["1818"],
            createdAt: date, modifiedAt: date, publicUserID: "1",
            preferredJobID: "01234567-89ab-cdef-0123-456789abcdef")
        try organizer.save(profile)
        try organizer.appendDescription(id: profile.id, text: "Second")
        let changed = try XCTUnwrap(organizer.accounts.first)
        XCTAssertEqual(changed.description, "FirstSecond")
        XCTAssertEqual(changed.id, profile.id)
        XCTAssertEqual(changed.customFields, profile.customFields)
        XCTAssertEqual(changed.notes, profile.notes)
        XCTAssertEqual(changed.group, profile.group)
        XCTAssertEqual(changed.preferredJobID, profile.preferredJobID)
        XCTAssertEqual(changed.lastUsed, date)
        XCTAssertEqual(changed.recentPlaceIDs, ["1818"])
        XCTAssertEqual(changed.createdAt, date)
        XCTAssertNotEqual(changed.modifiedAt, date)
        let before = organizer
        XCTAssertThrowsError(try organizer.appendDescription(id: profile.id, text: String(repeating: "x", count: 251)))
        XCTAssertEqual(organizer, before)
        XCTAssertThrowsError(try organizer.appendDescription(id: UUID(), text: "Text"))
        XCTAssertEqual(organizer, before)
        try organizer.appendDescription(id: profile.id, text: "")
        XCTAssertEqual(organizer, before)
    }

    func testSelectedExportIsPortableAndExcludesOtherProfilesFavoritesAndHandoff() throws {
        var organizer = Organizer()
        let one = try Account(username: "First", label: "First Alias", group: "Team", description: "Public",
                              lastUsed: Date(), recentPlaceIDs: ["1818"])
        let two = try Account(username: "Second", label: "", group: "Other")
        try organizer.save(one)
        try organizer.save(two)
        try organizer.add(Experience(placeID: "1818", name: "Favorite"))
        let data = try organizer.backupData(accountIDs: [one.id])
        let json = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        let profiles = try XCTUnwrap(json["profiles"] as? [[String: Any]])
        XCTAssertEqual(profiles.count, 1)
        XCTAssertEqual(profiles.first?["username"] as? String, "First")
        XCTAssertNil(profiles.first?["lastUsed"])
        XCTAssertNil(profiles.first?["recentPlaceIDs"])
        XCTAssertEqual((json["favorites"] as? [Any])?.count, 0)
        XCTAssertEqual((json["groups"] as? [[String: Any]])?.compactMap { $0["name"] as? String }, ["Team"])
        var restored = Organizer()
        try restored.mergeBackup(data)
        XCTAssertEqual(restored.accounts.map(\.username), ["First"])
        XCTAssertEqual(restored.accounts.first?.description, "Public")
        let all = try JSONSerialization.jsonObject(with: organizer.backupData()) as? [String: Any]
        XCTAssertEqual((all?["profiles"] as? [Any])?.count, 2)
        XCTAssertThrowsError(try organizer.backupData(accountIDs: []))
        XCTAssertThrowsError(try organizer.backupData(accountIDs: [one.id, UUID()]))
        XCTAssertEqual(organizer.accounts.count, 2)
    }
}
