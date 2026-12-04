import Foundation
import XCTest
@testable import REACore

final class ReleaseCheckerTests: XCTestCase {
    func testSemanticVersionPrecedenceAndMalformedInput() throws {
        let ordered = ["2.0.0-alpha", "2.0.0-alpha.2", "2.0.0-alpha.12", "2.0.0-beta",
                       "2.0.0-beta.3", "2.0.0-rc.1", "2.0.0", "2.0.1", "2.0.10", "2.1.0", "12.0.0"]
        let versions = try ordered.map { try XCTUnwrap(ReleaseChecker.Version($0)) }
        for (first, second) in zip(versions, versions.dropFirst()) { XCTAssertLessThan(first, second) }
        XCTAssertEqual(ReleaseChecker.Version("v2.3.4+build.1"), ReleaseChecker.Version("2.3.4+build.02"))
        XCTAssertGreaterThan(try XCTUnwrap(ReleaseChecker.Version("1.0.0-999999999999999999999999")),
                             try XCTUnwrap(ReleaseChecker.Version("1.0.0-99")))
        for invalid in ["", "v", "+metadata", "-alpha", "1", "1.2", "1.2.3.4", "01.2.3",
                        "1.-2.3", "1.2.3-", "1.2.3+", "1.2.3-01", "1.2.3-alpha..1",
                        "1.2.3+bad+tag", "１.2.3", " 1.2.3 ", String(repeating: "9", count: 129)] {
            XCTAssertNil(ReleaseChecker.Version(invalid), invalid)
        }
    }

    func testOnlyNewerStableReleasesWithCanonicalRepositoryURLsAreOffered() throws {
        let newer = try ReleaseChecker.decode(payload(), currentVersion: "0.4.2")
        guard case .available(let release) = newer else { return XCTFail("Newer stable release missing") }
        XCTAssertEqual(release.version.description, "1.0.0")
        XCTAssertEqual(release.url.absoluteString, releaseURL())
        let buildTag = "v1.0.0+build.3"
        guard case .available(let built) = try ReleaseChecker.decode(
            payload(tag: buildTag, url: releaseURL(buildTag).replacingOccurrences(of: "+", with: "%2B")),
            currentVersion: "0.4.2") else { return XCTFail("Encoded build metadata route rejected") }
        XCTAssertEqual(built.version.description, "1.0.0")
        guard case .available = try ReleaseChecker.decode(payload(), currentVersion: "1.0.0-rc.1")
        else { return XCTFail("Stable release must follow its release candidate") }
        for installed in ["1.0.0", "1.0.0+local.7", "2.0.0"] {
            guard case .noNewerRelease = try ReleaseChecker.decode(payload(), currentVersion: installed)
            else { return XCTFail("Equal/older release offered") }
        }
        for url in ["https://evil.test/release", "https://github.com/other/repo/releases/tag/v1.0.0",
                    releaseURL() + "?download=1", releaseURL() + "#fragment",
                    releaseURL().replacingOccurrences(of: "https:", with: "http:"),
                    releaseURL().replacingOccurrences(of: "github.com", with: "evil.test@github.com"),
                    releaseURL().replacingOccurrences(of: "github.com", with: "github.com:443")] {
            XCTAssertThrowsError(try ReleaseChecker.decode(payload(url: url), currentVersion: "0.4.2"))
        }
        XCTAssertThrowsError(try ReleaseChecker.decode(payload(draft: true), currentVersion: "0.4.2"))
        XCTAssertThrowsError(try ReleaseChecker.decode(payload(prerelease: true), currentVersion: "0.4.2"))
        XCTAssertThrowsError(try ReleaseChecker.decode(payload(tag: "v1.0.0-rc.1"), currentVersion: "0.4.2"))
        XCTAssertThrowsError(try ReleaseChecker.decode(Data(), currentVersion: "0.4.2"))
        XCTAssertThrowsError(try ReleaseChecker.decode(Data(repeating: 32, count: 262_145), currentVersion: "0.4.2"))
    }

    func testCanonicalCredentialFreeRequestAndUnknownInstalledVersion() async throws {
        ReleaseProtocolFixture.reset(status: 200, body: payload())
        let result = try await ReleaseChecker.check(currentVersion: "0.4.2", configuration: configuration())
        guard case .available = result else { return XCTFail("Expected newer release") }
        let requests = ReleaseProtocolFixture.recorded
        XCTAssertEqual(requests.count, 1)
        let request = try XCTUnwrap(requests.first)
        XCTAssertEqual(request.url?.absoluteString,
            "https://api.github.com/repos/gilronald14/Account-Manger-for-MAC/releases/latest")
        XCTAssertFalse(request.httpShouldHandleCookies)
        XCTAssertNil(request.value(forHTTPHeaderField: "Authorization"))
        XCTAssertNil(request.value(forHTTPHeaderField: "Cookie"))
        XCTAssertEqual(request.value(forHTTPHeaderField: "Accept"), "application/vnd.github+json")
        XCTAssertEqual(request.value(forHTTPHeaderField: "X-GitHub-Api-Version"), "2026-03-10")
        ReleaseProtocolFixture.reset(status: 200, body: payload())
        do {
            _ = try await ReleaseChecker.check(currentVersion: "Development", configuration: configuration())
            XCTFail("Unknown installed version was guessed")
        } catch let failure as ReleaseChecker.Failure {
            guard case .unknownVersion = failure else { return XCTFail("Wrong local-version failure") }
        }
        XCTAssertTrue(ReleaseProtocolFixture.recorded.isEmpty)
    }

    func testHTTPResultsAndExistingPublicConsumerFailureMappings() async throws {
        ReleaseProtocolFixture.reset(status: 404, body: Data())
        let missing = try await ReleaseChecker.check(currentVersion: "0.4.2", configuration: configuration())
        XCTAssertEqual(missing, .noPublishedRelease)
        for (status, headers, limited) in [(429, [:], true), (403, ["X-RateLimit-Remaining": "0"], true),
                                           (403, ["Retry-After": "60"], true), (403, [:], false),
                                           (500, [:], false), (200, [:], false)] {
            ReleaseProtocolFixture.reset(status: status, body: Data(), headers: headers)
            do {
                _ = try await ReleaseChecker.check(currentVersion: "0.4.2", configuration: configuration())
                XCTFail("HTTP failure accepted")
            } catch let failure as ReleaseChecker.Failure {
                switch (limited, failure) {
                case (true, .rateLimited), (false, .unavailable): break
                default: XCTFail("Incorrect HTTP failure mapping")
                }
            }
        }
        ReleaseProtocolFixture.reset(status: 404, body: Data())
        do {
            _ = try await PublicRobloxServers.load(placeID: "42", configuration: configuration())
            XCTFail("Missing server page accepted")
        } catch let failure as PublicRobloxServers.Failure {
            guard case .unavailable = failure else { return XCTFail("Existing server mapping changed") }
        }
        ReleaseProtocolFixture.reset(status: 404, body: Data())
        do {
            _ = try await PublicAvatar.load(userID: "1", configuration: configuration())
            XCTFail("Missing avatar metadata accepted")
        } catch let failure as PublicAvatar.Failure {
            guard case .unavailable = failure else { return XCTFail("Existing avatar mapping changed") }
        }
        XCTAssertEqual(ReleaseProtocolFixture.recorded.count, 1)
    }

    func testAlreadyCancelledCheckDoesNotStartRequest() async throws {
        ReleaseProtocolFixture.reset(status: 200, body: payload())
        let task = Task {
            withUnsafeCurrentTask { $0?.cancel() }
            let configuration = URLSessionConfiguration.ephemeral
            configuration.protocolClasses = [ReleaseProtocolFixture.self]
            return try await ReleaseChecker.check(currentVersion: "0.4.2", configuration: configuration)
        }
        do {
            _ = try await task.value
            XCTFail("Cancelled check completed")
        } catch is CancellationError {}
        XCTAssertTrue(ReleaseProtocolFixture.recorded.isEmpty)
    }

    private func configuration() -> URLSessionConfiguration {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [ReleaseProtocolFixture.self]
        return configuration
    }

    private func releaseURL(_ tag: String = "v1.0.0") -> String {
        "https://github.com/gilronald14/Account-Manger-for-MAC/releases/tag/" + tag
    }

    private func payload(tag: String = "v1.0.0", url: String? = nil,
                         draft: Bool = false, prerelease: Bool = false) -> Data {
        try! JSONSerialization.data(withJSONObject: [
            "tag_name": tag, "html_url": url ?? releaseURL(tag), "draft": draft, "prerelease": prerelease
        ])
    }
}

private final class ReleaseProtocolFixture: URLProtocol {
    private static let lock = NSLock()
    private static var status = 200
    private static var body = Data()
    private static var headers: [String: String] = [:]
    private static var requests: [URLRequest] = []

    static func reset(status: Int, body: Data, headers: [String: String] = [:]) {
        lock.lock(); defer { lock.unlock() }
        self.status = status; self.body = body; self.headers = headers; requests = []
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
        Self.lock.unlock()
        let response = HTTPURLResponse(url: request.url!, statusCode: status,
                                       httpVersion: nil, headerFields: headers)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: body)
        client?.urlProtocolDidFinishLoading(self)
    }
    override func stopLoading() {}
}
