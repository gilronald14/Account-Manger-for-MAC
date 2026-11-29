import Foundation
import XCTest
@testable import REACore

final class ExperienceDestinationTests: XCTestCase {
    func testPlaceIDAndOfficialLinksCanonicalizeToTheSamePage() throws {
        let expected = try ExperienceDestination(input: "12345")
        XCTAssertEqual(expected.placeID, "12345")
        XCTAssertEqual(expected.url.absoluteString, "https://www.roblox.com/games/12345")
        for input in [
            " 00012345 ",
            "https://www.roblox.com/games/12345/",
            "https://roblox.com/games/12345/Sample-Experience",
            " HTTPS://www.ROBLOX.com/games/12345/Sample-Experience?refPageId=sample#about "
        ] {
            XCTAssertEqual(try ExperienceDestination(input: input), expected, input)
        }
    }

    func testUnsupportedLinksAreRejected() {
        for input in [
            "http://www.roblox.com/games/12345",
            "roblox://games/12345",
            "https://roblox.com.example.com/games/12345",
            "https://create.roblox.com/games/12345",
            "https://example.com@www.roblox.com/games/12345",
            "https://www.roblox.com:443/games/12345",
            "https://www.roblox.com/games/%31",
            "https://www.roblox.com/games/0",
            "https://www.roblox.com/games/12345/%2e%2e",
            "https://www.roblox.com/games/12345/slug/additional",
            "https://www.roblox.com/games/12345?privateServerLinkCode=example",
            "https://www.roblox.com/games/12345?gameInstanceId=example",
            "https://www.roblox.com/share?code=example&type=Server",
            "https://www.roblox.com/users/12345/profile"
        ] {
            XCTAssertThrowsError(try ExperienceDestination(input: input), input)
        }
    }

    func testBookmarkDeduplicatesAURLAgainstTheSameNumericID() throws {
        var organizer = Organizer()
        try organizer.add(Experience(placeID: "12345", name: "Sample"))
        let samePlace = try Experience(
            placeID: "https://www.roblox.com/games/12345/Sample",
            name: "Same place"
        )
        XCTAssertEqual(samePlace.placeID, "12345")
        XCTAssertThrowsError(try organizer.add(samePlace))
    }
}
