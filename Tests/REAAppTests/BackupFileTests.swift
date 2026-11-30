import Darwin
import Foundation
import XCTest
import REACore
@testable import REA

final class BackupFileTests: XCTestCase {
    func testRegularFileRoundTripsAndOversizedFileIsRejected() throws {
        try withDirectory { directory in
            let file = directory.appendingPathComponent("organizer.json")
            let expected = Data(#"{"version":2}"#.utf8)
            try expected.write(to: file)
            XCTAssertEqual(try BackupDocument.read(file), expected)

            try Data(repeating: 0, count: Organizer.maximumBackupSize).write(to: file)
            XCTAssertThrowsError(try BackupDocument.read(file))
        }
    }

    func testSymbolicLinkAndNamedPipeAreRejectedWithoutWaitingForAWriter() throws {
        try withDirectory { directory in
            let regular = directory.appendingPathComponent("regular.json")
            try Data("{}".utf8).write(to: regular)
            let link = directory.appendingPathComponent("linked.json")
            try FileManager.default.createSymbolicLink(at: link, withDestinationURL: regular)
            XCTAssertThrowsError(try BackupDocument.read(link))

            let pipe = directory.appendingPathComponent("pipe.json")
            XCTAssertEqual(pipe.path.withCString { mkfifo($0, 0o600) }, 0)
            XCTAssertThrowsError(try BackupDocument.read(pipe))
        }
    }

    private func withDirectory(_ run: (URL) throws -> Void) throws {
        let manager = FileManager.default
        let directory = manager.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try manager.createDirectory(at: directory, withIntermediateDirectories: false)
        defer { try? manager.removeItem(at: directory) }
        try run(directory)
    }
}
