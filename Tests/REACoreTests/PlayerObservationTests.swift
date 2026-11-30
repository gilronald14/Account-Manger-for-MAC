import Foundation
import XCTest
@testable import REACore

final class PlayerObservationTests: XCTestCase {
    func testOnlyPlayerCandidatesMatch() {
        XCTAssertTrue(ObservedPlayer.matchesCandidate(
            bundleIdentifier: nil, bundlePath: "/Applications/Roblox.app/Contents/MacOS/Roblox.app"
        ))
        XCTAssertTrue(ObservedPlayer.matchesCandidate(
            bundleIdentifier: "com.Roblox.RobloxPlayer", bundlePath: "/Applications/Roblox.app"
        ))
        XCTAssertFalse(ObservedPlayer.matchesCandidate(
            bundleIdentifier: "com.roblox.RobloxStudio", bundlePath: "/Applications/Roblox Studio.app"
        ))
        XCTAssertFalse(ObservedPlayer.matchesCandidate(
            bundleIdentifier: nil, bundlePath: "/tmp/Roblox.app"
        ))
        XCTAssertFalse(ObservedPlayer.matchesCandidate(
            bundleIdentifier: "com.roblox.RobloxStudio",
            bundlePath: "/Applications/Roblox.app/Contents/MacOS/Roblox.app"
        ))
    }

    func testInitialSampleAndProcessReplacement() {
        let time = Date(timeIntervalSince1970: 1_000)
        let player = ObservedPlayer(processID: 10, launchDate: time, bundlePath: "/sample.app")
        let replacement = ObservedPlayer(processID: 10, launchDate: time.addingTimeInterval(3), bundlePath: "/sample.app")
        var observation = PlayerObservation()
        observation.update([player], at: time)
        XCTAssertTrue(observation.hasSample)
        XCTAssertTrue(observation.events.isEmpty)
        observation.update([replacement, replacement], at: time.addingTimeInterval(4))
        XCTAssertEqual(observation.players, [replacement])
        XCTAssertEqual(observation.events.map(\.kind), [.appeared, .disappeared])
        XCTAssertTrue(observation.events.allSatisfy { $0.processID == 10 })
    }

    func testHistoryIsBounded() {
        let time = Date(timeIntervalSince1970: 1_000)
        let player = ObservedPlayer(processID: 10, launchDate: time, bundlePath: "/sample.app")
        var observation = PlayerObservation()
        observation.update([], at: time)
        for index in 1...30 {
            observation.update(index.isMultiple(of: 2) ? [] : [player], at: time.addingTimeInterval(Double(index)))
        }
        XCTAssertEqual(observation.events.count, 20)
        XCTAssertEqual(observation.events.first?.kind, .disappeared)
        XCTAssertEqual(observation.events.first?.time, time.addingTimeInterval(30))
    }
}
