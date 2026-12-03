import Foundation
import XCTest
import REACore
@testable import REA

final class ProfileColumnPrivacyTests: XCTestCase {
    func testMaskedCellsDoNotExposeIdentityOrDescription() throws {
        let account = try Account(username: "PrivateUser", label: "Visible Alias", group: "Local Group",
                                  description: "PRIVATE_DESCRIPTION", publicUserID: "123")
        for field in ["username", "publicID", "description"] {
            XCTAssertEqual(profileColumnText(account, column: field, hideUsernames: true), "")
        }
        XCTAssertEqual(profileColumnText(account, column: "alias", hideUsernames: true), "Visible Alias")
        XCTAssertEqual(profileColumnText(account, column: "group", hideUsernames: true), "Local Group")
        XCTAssertEqual(profileColumnText(account, column: "username", hideUsernames: false), "PrivateUser")
        XCTAssertEqual(profileColumnText(account, column: "publicID", hideUsernames: false), "123")
        XCTAssertEqual(profileColumnText(account, column: "unknown", hideUsernames: false), "")
        let unlabeled = try Account(username: "PrivateUser", label: "")
        XCTAssertEqual(profileColumnText(unlabeled, column: "alias", hideUsernames: true), "Profile")
    }
}
