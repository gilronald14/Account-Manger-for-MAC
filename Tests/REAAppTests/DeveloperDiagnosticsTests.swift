import Foundation
import XCTest
@testable import REA

@MainActor
final class DeveloperDiagnosticsTests: XCTestCase {
    func testExplicitOptInsBoundedFixedEventsAndClear() throws {
        let suite = "REA.Diagnostics.Tests." + UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let diagnostics = DeveloperDiagnostics(defaults: defaults)
        diagnostics.record(.browserAccepted)
        XCTAssertTrue(diagnostics.events.isEmpty)
        defaults.set(true, forKey: "developerDiagnostics")
        diagnostics.record(.metadataSaved)
        XCTAssertTrue(diagnostics.events.isEmpty)
        defaults.set(true, forKey: "verboseDiagnostics")
        for _ in 0..<100 { diagnostics.record(.metadataSaved) }
        XCTAssertEqual(diagnostics.events.count, 50)
        XCTAssertTrue(diagnostics.events.allSatisfy { $0.code == .metadataSaved })
        diagnostics.record(.browserRejected)
        XCTAssertEqual(diagnostics.events.count, 50)
        XCTAssertEqual(diagnostics.events.last?.code, .browserRejected)
        diagnostics.clear()
        XCTAssertTrue(diagnostics.events.isEmpty)
        defaults.set(false, forKey: "developerDiagnostics")
        diagnostics.record(.browserAccepted)
        XCTAssertTrue(diagnostics.events.isEmpty)
    }
}
