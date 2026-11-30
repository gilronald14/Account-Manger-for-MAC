import Foundation
import XCTest
@testable import REACore

final class OrganizerPerformanceTests: XCTestCase {
    func testDecodeAndSearchOneHundredProfiles() throws {
        var organizer = Organizer()
        for index in 0..<100 {
            try organizer.save(Account(username: "Sample_\(index)", label: "Profile \(index)",
                                        notes: "Fictional profile", group: "Group \(index % 5)"))
        }
        let encoded = try JSONEncoder().encode(organizer)
        measure {
            do {
                let data = try JSONDecoder().decode(Organizer.self, from: encoded)
                let matches = data.accounts.filter { $0.username.localizedCaseInsensitiveContains("sample_9") }
                XCTAssertEqual(data.accounts.count, 100)
                XCTAssertEqual(matches.count, 11)
            } catch {
                XCTFail("Organizer could not be decoded: \(error)")
            }
        }
    }
}
