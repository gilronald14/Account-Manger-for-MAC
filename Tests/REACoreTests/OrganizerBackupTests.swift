import Foundation
import XCTest
@testable import REACore

final class OrganizerBackupTests: XCTestCase {
    func testBackupMergesWithoutReplacingExistingEntries() throws {
        var source = Organizer()
        try source.save(Account(username: "Existing", label: "Old label"))
        try source.save(Account(username: "New_User", label: "New label", notes: "Local note", group: "Group"))
        try source.add(Experience(placeID: "123", name: "Favorite"))

        var target = Organizer()
        let existing = try Account(username: "existing", label: "Current label")
        try target.save(existing)
        let data = try source.backupData()
        try target.mergeBackup(data)
        try target.mergeBackup(data)

        XCTAssertEqual(target.accounts.first, existing)
        XCTAssertEqual(target.accounts.count, 2)
        XCTAssertEqual(target.accounts.last?.notes, "Local note")
        XCTAssertEqual(target.experiences.map(\.placeID), ["123"])
    }

    func testMalformedAndOversizedBackupsLeaveExistingDataIntact() throws {
        var organizer = Organizer()
        try organizer.save(Account(username: "Existing", label: "Current"))
        let original = organizer
        let malformed = #"{"version":1,"profiles":[],"favorites":[{"placeID":"invalid","name":"Invalid"}]}"#
        XCTAssertThrowsError(try organizer.mergeBackup(Data(malformed.utf8)))
        XCTAssertThrowsError(try organizer.mergeBackup(Data(repeating: 0, count: Organizer.maximumBackupSize)))
        XCTAssertEqual(organizer, original)
    }

    func testDocumentedMetadataMigrationExample() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let data = try Data(contentsOf: root.appendingPathComponent("docs/examples/metadata-import.json"))
        let payload = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        XCTAssertEqual(Set(payload.keys), ["version", "profiles", "favorites", "groups"])
        let profiles = try XCTUnwrap(payload["profiles"] as? [[String: Any]])
        let allowed: Set<String> = ["id", "username", "label", "group", "description", "customFields", "preferredPlaceID"]
        XCTAssertTrue(profiles.allSatisfy { Set($0.keys).isSubset(of: allowed) })

        var organizer = Organizer()
        try organizer.mergeBackup(data)
        try organizer.mergeBackup(data)
        XCTAssertEqual(organizer.accounts.map(\.username), ["ExampleBuilder", "ExampleTester"])
        XCTAssertEqual(organizer.accounts.map(\.group), ["Building", "Playing"])
        XCTAssertEqual(organizer.accounts.first?.customFields, [try AccountField(name: "Role", value: "Builder")])
        XCTAssertEqual(organizer.accounts.first?.preferredPlaceID, "1818")
        XCTAssertTrue(organizer.accounts.allSatisfy { $0.lastUsed == nil })
        XCTAssertEqual(organizer.experiences.map(\.placeID), ["1818"])
        XCTAssertEqual(organizer.groups.map(\.name), ["Building", "Playing"])

        var existing = Organizer()
        try existing.save(Account(username: "examplebuilder", label: "Keep my alias"))
        try existing.mergeBackup(data)
        XCTAssertEqual(existing.accounts.first?.label, "Keep my alias")
        XCTAssertEqual(existing.accounts.count, 2)
    }

}
