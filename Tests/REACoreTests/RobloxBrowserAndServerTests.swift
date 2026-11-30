import Foundation
import XCTest
@testable import REACore

final class RobloxBrowserAndServerTests: XCTestCase {
    func testOfficialRoutesUseHTTPSAndExpectedHosts() throws {
        let account = try Account(username: "Demo_User", label: "Example")
        let fixedRoutes: [RobloxBrowserDestination] = [
            .signIn, .accountSwitcher, .accountSwitcherHelp, .accountSettings,
            .accountSecurityHelp, .quickLoginHelp, .experienceCharts
        ]
        for destination in fixedRoutes + [.playerSearch(account)] {
            let url = destination.url
            XCTAssertEqual(url.scheme, "https")
            XCTAssertTrue(["www.roblox.com", "en.help.roblox.com"].contains(url.host ?? ""))
            XCTAssertNil(url.user)
            XCTAssertNil(url.port)
        }

        let search = RobloxBrowserDestination.playerSearch(account).url
        XCTAssertEqual(search.path, "/search/users")
        XCTAssertEqual(URLComponents(url: search, resolvingAgainstBaseURL: false)?.queryItems,
                       [URLQueryItem(name: "keyword", value: "Demo_User")])
        XCTAssertEqual(RobloxBrowserDestination.accountSwitcher.url.path, "/home")
    }

    func testPublicRequestUsesCanonicalPlaceAndOpaqueCursor() throws {
        let request = try PublicRobloxServers.request(placeID: "000123", cursor: "key=a+b&next#")
        let url = try XCTUnwrap(request.url)
        XCTAssertEqual(url.host, "games.roblox.com")
        XCTAssertEqual(url.path, "/v1/games/123/servers/Public")
        XCTAssertEqual(URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems?.last?.value,
                       "key=a+b&next#")
        XCTAssertTrue(url.absoluteString.contains("%2B"))
        XCTAssertFalse(request.httpShouldHandleCookies)
        XCTAssertNil(request.value(forHTTPHeaderField: "Authorization"))
        XCTAssertThrowsError(try PublicRobloxServers.request(placeID: "https://example.test/games/123"))
        XCTAssertThrowsError(try PublicRobloxServers.request(placeID: "123", cursor: "line\nbreak"))
    }

    func testServerAdapterDiscardsUnneededDataAndHandlesOverCapacity() throws {
        let data = Data("""
        {
          "nextPageCursor":"next",
          "data":[
            {"id":"00000000-0000-4000-8000-000000000001","playing":3,"maxPlayers":5,"playerTokens":["unused"]},
            {"id":"00000000-0000-4000-8000-000000000002","playing":6,"maxPlayers":5}
          ]
        }
        """.utf8)

        let page = try PublicRobloxServers.decodePage(data)
        XCTAssertEqual(page.nextPageCursor, "next")
        XCTAssertNil(page.previousPageCursor)
        XCTAssertEqual(page.data.map(\.availableSlots), [2, 0])
    }

    func testMalformedServerDataFailsAndEmptyPageIsRepresentable() throws {
        let item = """
        {"id":"00000000-0000-4000-8000-000000000001","playing":3,"maxPlayers":5}
        """
        XCTAssertThrowsError(try PublicRobloxServers.decodePage(Data("{\"data\":[\(item),\(item)]}".utf8)))
        XCTAssertThrowsError(try PublicRobloxServers.decodePage(Data("{\"data\":[{\"playing\":-1}]}".utf8)))
        XCTAssertEqual(try PublicRobloxServers.decodePage(Data("{\"data\":[]}".utf8)).data, [])
    }
}
