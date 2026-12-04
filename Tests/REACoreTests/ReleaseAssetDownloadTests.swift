import Foundation
import CryptoKit
import CoreServices
import XCTest
@testable import REACore

final class ReleaseAssetDownloadTests: XCTestCase {
    private let fileName = "REA-Account-Manager-arm64.zip"
    private let tag = "v1.0.0"

    func testAssetMetadataRequiresCanonicalPackageSizeAndPublishedDigest() throws {
        let bytes = Data("synthetic package".utf8)
        let release = try parsedRelease(bytes)
        XCTAssertEqual(release.assets.count, 1)
        XCTAssertEqual(release.assets.first?.sha256, digest(bytes))
        XCTAssertEqual(release.assets.first?.url.absoluteString, assetURL)
        for overrides in [
            ["name": "run.sh"], ["state": "new"], ["size": 0], ["size": -1],
            ["size": ReleaseChecker.Asset.maximumSize + 1],
            ["digest": "sha1:" + digest(bytes)], ["digest": "sha256:" + String(repeating: "z", count: 64)],
            ["browser_download_url": assetURL + "?token=synthetic"],
            ["browser_download_url": assetURL + "#fragment"],
            ["browser_download_url": assetURL.replacingOccurrences(of: "https:", with: "http:")],
            ["browser_download_url": assetURL.replacingOccurrences(of: "github.com", with: "evil.test@github.com")],
            ["browser_download_url": assetURL.replacingOccurrences(of: "github.com", with: "github.com:443")],
            ["browser_download_url": assetURL.replacingOccurrences(of: "gilronald14", with: "other")]
        ] as [[String: Any]] {
            XCTAssertTrue(try parsedRelease(bytes, overrides: overrides).assets.isEmpty)
        }
        XCTAssertTrue(try parsedRelease(bytes, overrides: ["digest": NSNull()]).assets.isEmpty)
        let item = assetPayload(bytes)
        XCTAssertThrowsError(try ReleaseChecker.decode(payload([item, item]), currentVersion: "0.4.2"))
        guard case .noNewerRelease = try ReleaseChecker.decode(payload([item]), currentVersion: "2.0.0")
        else { return XCTFail("Downgrade offered") }
    }

    func testStreamedDownloadVerifiedSaveAndQuarantine() async throws {
        let bytes = Data(repeating: 82, count: 131_073)
        let release = try parsedRelease(bytes)
        let asset = try XCTUnwrap(release.assets.first)
        let root = try temporaryRoot()
        defer { try? FileManager.default.removeItem(at: root) }
        AssetDownloadProtocol.reset(body: bytes)
        let file = try await fetch(release, asset, root: root)
        defer { file.discard() }
        XCTAssertEqual(try Data(contentsOf: file.fileURL), bytes)
        let request = try XCTUnwrap(AssetDownloadProtocol.recorded.first)
        XCTAssertEqual(request.url, asset.url)
        XCTAssertFalse(request.httpShouldHandleCookies)
        XCTAssertNil(request.value(forHTTPHeaderField: "Authorization"))
        XCTAssertNil(request.value(forHTTPHeaderField: "Cookie"))
        XCTAssertEqual(request.value(forHTTPHeaderField: "Accept-Encoding"), "identity")
        XCTAssertEqual(request.value(forHTTPHeaderField: "Accept"), "application/octet-stream")
        try assertQuarantined(file.fileURL)
        let mode = try FileManager.default.attributesOfItem(atPath: file.fileURL.path)[.posixPermissions] as? NSNumber
        XCTAssertEqual(mode?.intValue, 0o600)
        let target = root.appendingPathComponent("saved.zip")
        try Data("preserve until verified".utf8).write(to: target)
        try file.save(to: target)
        XCTAssertEqual(try Data(contentsOf: target), bytes)
        try assertQuarantined(target)
        file.discard()
        XCTAssertFalse(FileManager.default.fileExists(atPath: file.fileURL.path))
    }

    func testHTTPSizeAndHashFailuresDiscardPartialFiles() async throws {
        let bytes = Data("expected synthetic bytes".utf8)
        let release = try parsedRelease(bytes)
        let asset = try XCTUnwrap(release.assets.first)
        let root = try temporaryRoot()
        defer { try? FileManager.default.removeItem(at: root) }
        let cases: [(Int, Data, [String: String], ReleaseAssetDownload.Failure)] = [
            (404, Data(), [:], .unavailable), (500, Data(), [:], .unavailable),
            (429, Data(), [:], .rateLimited),
            (403, Data(), ["X-RateLimit-Remaining": "0"], .rateLimited),
            (403, Data(), ["Retry-After": "60"], .rateLimited),
            (200, Data(bytes.dropLast()), [:], .sizeMismatch),
            (200, bytes + Data([0]), [:], .sizeMismatch),
            (200, Data(repeating: 0, count: bytes.count), [:], .integrity),
            (200, bytes, ["Content-Length": String(bytes.count + 1)], .sizeMismatch)
        ]
        for (status, body, headers, expected) in cases {
            AssetDownloadProtocol.reset(status: status, body: body, headers: headers)
            do {
                let unexpected = try await fetch(release, asset, root: root)
                unexpected.discard()
                XCTFail("Invalid download accepted")
            } catch let error as ReleaseAssetDownload.Failure {
                XCTAssertEqual(String(describing: error), String(describing: expected))
            }
            XCTAssertTrue(try FileManager.default.contentsOfDirectory(at: root, includingPropertiesForKeys: nil).isEmpty)
        }
    }

    func testInvalidVersionOrAssetAndPreCancellationStartNoRequest() async throws {
        let bytes = Data("synthetic package".utf8)
        let release = try parsedRelease(bytes)
        let asset = try XCTUnwrap(release.assets.first)
        let root = try temporaryRoot()
        defer { try? FileManager.default.removeItem(at: root) }
        for installed in ["1.0.0", "2.0.0", "unknown"] {
            AssetDownloadProtocol.reset(body: bytes)
            do {
                _ = try await fetch(release, asset, root: root, installed: installed)
                XCTFail("Invalid version offered a download")
            } catch let error as ReleaseAssetDownload.Failure {
                guard case .invalidRelease = error else { return XCTFail("Wrong version error") }
            }
            XCTAssertTrue(AssetDownloadProtocol.recorded.isEmpty)
        }
        let invalid = ReleaseChecker.Asset(name: asset.name, size: asset.size, sha256: asset.sha256,
                                           url: URL(string: "https://evil.test/package.zip")!)
        let forged = ReleaseChecker.Release(version: release.version, url: release.url,
                                             tag: release.tag, assets: [invalid])
        AssetDownloadProtocol.reset(body: bytes)
        do {
            _ = try await fetch(forged, invalid, root: root)
            XCTFail("Untrusted asset requested")
        } catch let error as ReleaseAssetDownload.Failure {
            guard case .invalidRelease = error else { return XCTFail("Wrong asset error") }
        }
        XCTAssertTrue(AssetDownloadProtocol.recorded.isEmpty)
        let task = Task {
            withUnsafeCurrentTask { $0?.cancel() }
            return try await self.fetch(release, asset, root: root)
        }
        do { _ = try await task.value; XCTFail("Pre-cancelled download accepted") }
        catch is CancellationError {}
        XCTAssertTrue(AssetDownloadProtocol.recorded.isEmpty)
        XCTAssertTrue(try FileManager.default.contentsOfDirectory(at: root, includingPropertiesForKeys: nil).isEmpty)
    }

    func testOnlySingleCredentialFreeOfficialCDNRedirectIsAccepted() throws {
        let release = try parsedRelease(Data("synthetic".utf8))
        let asset = try XCTUnwrap(release.assets.first)
        let cdn = URL(string: "https://release-assets.githubusercontent.com/github-production-release-asset/123/file?token=synthetic")!
        let delegate = ReleaseAssetRedirects(original: asset.url)
        let session = URLSession(configuration: .ephemeral)
        defer { session.invalidateAndCancel() }
        let task = session.dataTask(with: asset.url)
        let response = try XCTUnwrap(HTTPURLResponse(url: asset.url, statusCode: 302, httpVersion: nil, headerFields: nil))
        var incoming = URLRequest(url: cdn)
        incoming.setValue("synthetic", forHTTPHeaderField: "Authorization")
        incoming.setValue("synthetic", forHTTPHeaderField: "Cookie")
        var decision: URLRequest?
        delegate.urlSession(session, task: task, willPerformHTTPRedirection: response, newRequest: incoming) { decision = $0 }
        XCTAssertEqual(decision?.url, cdn)
        XCTAssertFalse(try XCTUnwrap(decision).httpShouldHandleCookies)
        XCTAssertNil(decision?.value(forHTTPHeaderField: "Authorization"))
        XCTAssertNil(decision?.value(forHTTPHeaderField: "Cookie"))
        delegate.urlSession(session, task: task, willPerformHTTPRedirection: response, newRequest: incoming) { decision = $0 }
        XCTAssertNil(decision)
        for bad in [
            "http://release-assets.githubusercontent.com/github-production-release-asset/1",
            "https://evil.test/github-production-release-asset/1",
            "https://release-assets.githubusercontent.com.evil.test/github-production-release-asset/1",
            "https://user@release-assets.githubusercontent.com/github-production-release-asset/1",
            "https://release-assets.githubusercontent.com:443/github-production-release-asset/1",
            "https://release-assets.githubusercontent.com/other/1",
            "https://release-assets.githubusercontent.com/github-production-release-asset/1#fragment"
        ] {
            XCTAssertFalse(ReleaseAssetRedirects.isCDN(try XCTUnwrap(URL(string: bad))))
        }
    }

    func testInFlightCancellationDiscardsOwnedFiles() async throws {
        let bytes = Data(repeating: 82, count: 131_073)
        let release = try parsedRelease(bytes)
        let asset = try XCTUnwrap(release.assets.first)
        let root = try temporaryRoot()
        defer { try? FileManager.default.removeItem(at: root) }
        let started = expectation(description: "Public transport started")
        AssetDownloadProtocol.reset(body: bytes, hold: true) { started.fulfill() }
        let task = Task { try await self.fetch(release, asset, root: root) }
        await fulfillment(of: [started], timeout: 3)
        task.cancel()
        do {
            let unexpected = try await task.value
            unexpected.discard()
            XCTFail("Cancelled in-flight download completed")
        } catch is CancellationError {}
        catch let error as URLError { XCTAssertEqual(error.code, .cancelled) }
        XCTAssertTrue(try FileManager.default.contentsOfDirectory(at: root, includingPropertiesForKeys: nil).isEmpty)
    }

    func testSaveReverificationRejectsTamperingAndPreservesExistingFile() async throws {
        let bytes = Data("synthetic archive".utf8)
        let release = try parsedRelease(bytes)
        let asset = try XCTUnwrap(release.assets.first)
        let root = try temporaryRoot()
        defer { try? FileManager.default.removeItem(at: root) }
        AssetDownloadProtocol.reset(body: bytes)
        let file = try await fetch(release, asset, root: root)
        defer { file.discard() }
        XCTAssertThrowsError(try file.save(to: file.fileURL))
        let target = root.appendingPathComponent("existing.zip")
        let previous = Data("previous valid download".utf8)
        try previous.write(to: target)
        try Data(repeating: 0, count: bytes.count).write(to: file.fileURL)
        XCTAssertThrowsError(try file.save(to: target))
        XCTAssertEqual(try Data(contentsOf: target), previous)
        let leftovers = try FileManager.default.contentsOfDirectory(atPath: root.path)
        XCTAssertFalse(leftovers.contains { $0.hasPrefix(".REA-update-") })
    }

    private var assetURL: String {
        "https://github.com/gilronald14/Account-Manger-for-MAC/releases/download/" + tag + "/" + fileName
    }

    private func digest(_ data: Data) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }

    private func assetPayload(_ bytes: Data) -> [String: Any] {
        ["name": fileName, "state": "uploaded", "size": bytes.count,
         "digest": "sha256:" + digest(bytes), "browser_download_url": assetURL]
    }

    private func payload(_ assets: [[String: Any]]) throws -> Data {
        try JSONSerialization.data(withJSONObject: [
            "tag_name": tag, "draft": false, "prerelease": false,
            "html_url": "https://github.com/gilronald14/Account-Manger-for-MAC/releases/tag/" + tag,
            "assets": assets
        ])
    }

    private func parsedRelease(_ bytes: Data, overrides: [String: Any] = [:]) throws -> ReleaseChecker.Release {
        var item = assetPayload(bytes)
        item.merge(overrides) { _, replacement in replacement }
        let result = try ReleaseChecker.decode(payload([item]), currentVersion: "0.4.2")
        guard case .available(let release) = result else { throw ReleaseChecker.Failure.unavailable }
        return release
    }

    private func temporaryRoot() throws -> URL {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("REA-asset-test-" + UUID().uuidString)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false,
                                                attributes: [.posixPermissions: 0o700])
        return root
    }

    private func fetch(_ release: ReleaseChecker.Release, _ asset: ReleaseChecker.Asset,
                       root: URL, installed: String = "0.4.2") async throws -> ReleaseAssetDownload.VerifiedDownload {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [AssetDownloadProtocol.self]
        return try await ReleaseAssetDownload.download(release: release, asset: asset, currentVersion: installed,
                                                        configuration: configuration, temporaryRoot: root)
    }

    private func assertQuarantined(_ url: URL) throws {
        let values = try url.resourceValues(forKeys: [.quarantinePropertiesKey])
        XCTAssertEqual(values.quarantineProperties?[kLSQuarantineTypeKey as String] as? String,
                       kLSQuarantineTypeWebDownload as String)
    }
}

private final class AssetDownloadProtocol: URLProtocol {
    private static let lock = NSLock()
    private static var status = 200
    private static var body = Data()
    private static var headers: [String: String] = [:]
    private static var requests: [URLRequest] = []
    private static var hold = false
    private static var onStart: (() -> Void)?

    static func reset(status: Int = 200, body: Data, headers: [String: String] = [:],
                      hold: Bool = false, onStart: (() -> Void)? = nil) {
        lock.lock(); defer { lock.unlock() }
        self.status = status; self.body = body; self.headers = headers
        self.hold = hold; self.onStart = onStart; requests = []
    }
    static var recorded: [URLRequest] {
        lock.lock(); defer { lock.unlock() }
        return requests
    }
    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        Self.lock.lock()
        Self.requests.append(request)
        let status = Self.status, body = Self.body, headers = Self.headers
        let hold = Self.hold, callback = Self.onStart
        Self.lock.unlock()
        let response = HTTPURLResponse(url: request.url!, statusCode: status, httpVersion: nil, headerFields: headers)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: hold ? Data(body.prefix(65_536)) : body)
        callback?()
        if !hold { client?.urlProtocolDidFinishLoading(self) }
    }
    override func stopLoading() {}
}
