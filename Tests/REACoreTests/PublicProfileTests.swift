import Foundation
import XCTest
@testable import REACore

final class PublicProfileTests: XCTestCase {
    func testCanonicalPublicProfileAndHostileDestinations() throws {
        let expected = "https://www.roblox.com/users/123/profile"
        for input in [" 000123 ", expected, "https://ROBLOX.com/users/00123/profile/"] {
            let profile = try PublicProfileDestination(input: input)
            XCTAssertEqual(profile.userID, "123")
            XCTAssertEqual(profile.url.absoluteString, expected)
        }
        for input in ["", "0", "-1", "18446744073709551616", "1e3",
            "https://www.roblox.com.evil.test/users/123/profile",
            "https://evil.test@www.roblox.com/users/123/profile",
            "http://www.roblox.com/users/123/profile",
            "https://www.roblox.com:443/users/123/profile",
            "https://www.roblox.com/users/123/profile?token=synthetic",
            "https://www.roblox.com/users/123/profile#fragment",
            "https://www.roblox.com/users/%31/profile",
            "https://www.roblox.com/games/123",
            "https://www.roblox.com/users/123/profile/extra"] {
            XCTAssertThrowsError(try PublicProfileDestination(input: input), input)
        }
    }

    func testPublicMetadataSurvivesEditGroupHandoffReloadAndBackup() throws {
        var organizer = Organizer()
        let account = try Account(username: "Example", label: "", group: "Team",
                                  publicUserID: "https://www.roblox.com/users/00123/profile")
        try organizer.save(account)
        try organizer.editAccount(id: account.id, username: "Example", label: "Alias", notes: "", group: "Team")
        try organizer.renameGroup("Team", to: "Other")
        try organizer.recordProfileHandoff(account.id, placeID: "99")
        try organizer.removeGroup("Other")
        let restored = try JSONDecoder().decode(Organizer.self, from: JSONEncoder().encode(organizer))
        XCTAssertEqual(restored.accounts.first?.publicUserID, "123")
        var backup = Organizer()
        try backup.mergeBackup(restored.backupData())
        XCTAssertEqual(backup.accounts.first?.publicUserID, "123")
        XCTAssertNil(backup.accounts.first?.lastUsed)
        try organizer.editAccount(id: account.id, username: "Example", label: "", notes: "", group: "", publicUserID: "")
        XCTAssertNil(organizer.accounts.first?.publicUserID)
    }

    func testLegacyAndInvalidImportRemainSafe() throws {
        let legacy = #"{"accounts":[{"id":"00000000-0000-0000-0000-000000000001","username":"Legacy","label":""}],"experiences":[]}"#
        let restored = try JSONDecoder().decode(Organizer.self, from: Data(legacy.utf8))
        XCTAssertNil(restored.accounts.first?.publicUserID)
        var organizer = restored
        let before = organizer
        let invalid = #"{"version":2,"profiles":[{"id":"00000000-0000-0000-0000-000000000002","username":"Invalid","label":"","publicUserID":"https://evil.test/123"}],"favorites":[]}"#
        XCTAssertThrowsError(try organizer.mergeBackup(Data(invalid.utf8)))
        XCTAssertEqual(organizer, before)
    }
}
