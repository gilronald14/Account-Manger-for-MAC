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
}
