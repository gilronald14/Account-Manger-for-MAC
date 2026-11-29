import Foundation
import XCTest
@testable import REACore

final class OrganizerDecodingTests: XCTestCase {
    func testDuplicateProfileIdentifiersAreRejected() {
        let json = """
        {"accounts":[
            {"id":"210A9B2D-1122-4357-86FC-686CCF796357","username":"Example1","label":""},
            {"id":"210A9B2D-1122-4357-86FC-686CCF796357","username":"Example2","label":""}
        ],"experiences":[]}
        """
        XCTAssertThrowsError(try JSONDecoder().decode(Organizer.self, from: Data(json.utf8)))
    }

    func testStaleAndRepeatedHistoryIsIgnored() throws {
        let json = """
        {"accounts":[],"experiences":[{"placeID":"22","name":"Sample"}],
        "recentHandoffs":["99","22","22"]}
        """
        let organizer = try JSONDecoder().decode(Organizer.self, from: Data(json.utf8))
        XCTAssertEqual(organizer.recentExperiences.map(\.id), ["22"])
    }
}
