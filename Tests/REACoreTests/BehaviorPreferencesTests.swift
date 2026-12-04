import Foundation
import XCTest
@testable import REACore

final class BehaviorPreferencesTests: XCTestCase {
    func testLocalAgeUsesHandoffThenCreationWithoutClaimingGameplay() {
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let created = now.addingTimeInterval(-40 * 86_400)
        let handoff = now.addingTimeInterval(-3 * 86_400 - 500)
        XCTAssertEqual(LocalProfileAge.days(lastHandoff: handoff, createdAt: created, now: now), 3)
        XCTAssertEqual(LocalProfileAge.days(lastHandoff: nil, createdAt: created, now: now), 40)
        XCTAssertNil(LocalProfileAge.days(lastHandoff: nil, createdAt: nil, now: now))
        XCTAssertNil(LocalProfileAge.days(lastHandoff: now.addingTimeInterval(1), createdAt: created, now: now))
        XCTAssertNil(LocalProfileAge.days(lastHandoff: Date(timeIntervalSince1970: .infinity), createdAt: created, now: now))
    }

    func testExplicitRegionChangesFormattingWithoutChangingInstantOrTimeZone() throws {
        let date = Date(timeIntervalSince1970: 1_700_000_000)
        let zone = try XCTUnwrap(TimeZone(secondsFromGMT: 0))
        let us = RegionFormat.unitedStates.date(date, timeZone: zone)
        let gb = RegionFormat.unitedKingdom.date(date, timeZone: zone)
        XCTAssertFalse(us.isEmpty)
        XCTAssertFalse(gb.isEmpty)
        XCTAssertNotEqual(us, gb)
        XCTAssertEqual(RegionFormat.philippines.locale.identifier, "en_PH")
        XCTAssertEqual(date.timeIntervalSince1970, 1_700_000_000)
    }
}
