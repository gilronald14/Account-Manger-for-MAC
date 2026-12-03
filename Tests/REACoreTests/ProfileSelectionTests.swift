import Foundation
import XCTest
@testable import REACore

final class ProfileSelectionTests: XCTestCase {
    func testSelectionReloadRemovalAndBackupIsolation() throws {
        var organizer = Organizer()
        let first = try Account(username: "First", label: "")
        let second = try Account(username: "Second", label: "")
        try organizer.save(first)
        try organizer.save(second)
        organizer.selectAccounts([first.id, second.id, UUID()])
        var restored = try JSONDecoder().decode(Organizer.self, from: JSONEncoder().encode(organizer))
        XCTAssertEqual(restored.selectedAccountIDs, [first.id, second.id])
        restored.removeAccount(first.id)
        XCTAssertEqual(restored.selectedAccountIDs, [second.id])
        restored.selectAccounts([])
        XCTAssertTrue(restored.selectedAccountIDs.isEmpty)

        var backup = Organizer()
        try backup.mergeBackup(organizer.backupData())
        XCTAssertTrue(backup.selectedAccountIDs.isEmpty)
        XCTAssertEqual(backup.accounts.map(\.username), organizer.accounts.map(\.username))
        XCTAssertTrue(Set(backup.accounts.map(\.id)).isDisjoint(with: organizer.selectedAccountIDs))
    }

    func testLegacyMalformedAndMissingSelectionsDoNotPreventLoading() throws {
        let id = "00000000-0000-0000-0000-000000000001"
        for selection in ["", #","selectedAccountIDs":"invalid""#,
                          #","selectedAccountIDs":["invalid"]"#,
                          #","selectedAccountIDs":["00000000-0000-0000-0000-000000000002"]"#] {
            let json = #"{"accounts":[{"id":""# + id + #"","username":"First","label":""}],"experiences":[]"# + selection + "}"
            let organizer = try JSONDecoder().decode(Organizer.self, from: Data(json.utf8))
            XCTAssertEqual(organizer.accounts.count, 1)
            XCTAssertTrue(organizer.selectedAccountIDs.isEmpty)
        }
    }
}
