import XCTest
@testable import REACore

final class FavoriteEditingTests: XCTestCase {
    func testRenameKeepsPlaceAndRecentHistory() throws {
        var organizer = Organizer()
        try organizer.add(Experience(placeID: "123", name: "Original"))
        organizer.recordHandoff("123")
        try organizer.renameExperience("123", to: "Updated")
        XCTAssertEqual(organizer.recentExperiences.first?.name, "Updated")
        XCTAssertEqual(organizer.experiences.first?.placeID, "123")
        XCTAssertThrowsError(try organizer.renameExperience("123", to: ""))
        XCTAssertEqual(organizer.experiences.first?.name, "Updated")
    }
}
