import XCTest
@testable import REACore

final class ThemeTests: XCTestCase {
    func testVersionedRoundTripAndPresentation() throws {
        var theme = ThemeConfiguration()
        theme.name = "Offline theme"
        theme.textSize = 17
        theme.compact = true
        theme.showHeaders = false
        XCTAssertEqual(try ThemeConfiguration.decode(theme.encoded()), theme)
        XCTAssertEqual(ThemeConfiguration.contrast("#000000", "#FFFFFF"), 21, accuracy: 0.001)
    }

    func testRejectsUnreadableMalformedAndFutureThemes() throws {
        var theme = ThemeConfiguration()
        theme.foreground = theme.background
        XCTAssertThrowsError(try theme.encoded())
        theme = ThemeConfiguration()
        theme.selection = theme.foreground
        XCTAssertThrowsError(try theme.encoded())
        theme = ThemeConfiguration()
        theme.accent = theme.background
        XCTAssertThrowsError(try theme.encoded())
        theme = ThemeConfiguration()
        theme.border = "#GG0000"
        XCTAssertThrowsError(try theme.encoded())
        theme = ThemeConfiguration()
        theme.version = 2
        XCTAssertThrowsError(try theme.encoded())
        theme = ThemeConfiguration()
        theme.textSize = 21
        XCTAssertThrowsError(try theme.encoded())
        XCTAssertThrowsError(try ThemeConfiguration.decode(Data(repeating: 32, count: 16_385)))
        XCTAssertThrowsError(try ThemeConfiguration.decode(Data("{}".utf8)))
    }
}
