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
}
