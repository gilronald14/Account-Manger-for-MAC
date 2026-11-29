import Foundation
import XCTest
@testable import REACore

final class PrivateServerInvitationTests: XCTestCase {
    func testOfficialInvitationFormats() throws {
        let shared = try PrivateServerInvitation(
            input: " https://roblox.com/share?type=Server&code=fixture_123 "
        )
        XCTAssertEqual(shared.url.absoluteString, "https://www.roblox.com/share?code=fixture_123&type=Server")

        let legacy = try PrivateServerInvitation(
            input: "https://www.roblox.com/games/12345/Sample?privateServerLinkCode=fixture_456"
        )
        XCTAssertEqual(legacy.url.absoluteString, "https://www.roblox.com/games/12345?privateServerLinkCode=fixture_456")
    }

    func testInvitationsRejectUntrustedOriginsAndUnexpectedParameters() {
        for input in [
            "https://www.roblox.com.example.com/share?code=fixture&type=Server",
            "http://www.roblox.com/share?code=fixture&type=Server",
            "https://name@www.roblox.com/share?code=fixture&type=Server",
            "https://www.roblox.com:443/share?code=fixture&type=Server",
            "https://www.roblox.com/share?code=&type=Server",
            "https://www.roblox.com/share?code=one&code=two&type=Server",
            "https://www.roblox.com/share?code=fixture&type=Experience",
            "https://www.roblox.com/share?code=fixture&type=Server&redirect=example",
            "https://www.roblox.com/share?code=one%26type%3DServer&type=Server",
            "https://www.roblox.com/share?code=fixture&type=Server#example",
            "https://www.roblox.com/games/12345?linkCode=fixture",
            "https://www.roblox.com/games/12345?privateServerLinkCode=fixture&gameInstanceId=other"
        ] {
            XCTAssertThrowsError(try PrivateServerInvitation(input: input), input)
        }
    }
}
