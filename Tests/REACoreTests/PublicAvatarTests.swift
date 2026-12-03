import Foundation
import XCTest
@testable import REACore

final class PublicAvatarTests: XCTestCase {
    func testCanonicalRequestAndNarrowCDNValidation() throws {
        let request = try PublicAvatar.request(userID: "0001")
        XCTAssertEqual(request.url?.host, "thumbnails.roblox.com")
        XCTAssertEqual(request.url?.path, "/v1/users/avatar-headshot")
        XCTAssertFalse(request.httpShouldHandleCookies)
        XCTAssertNil(request.value(forHTTPHeaderField: "Cookie"))
        XCTAssertNil(request.value(forHTTPHeaderField: "Authorization"))
        let query = URLComponents(url: try XCTUnwrap(request.url), resolvingAgainstBaseURL: false)?.queryItems
        XCTAssertEqual(query?.first(where: { $0.name == "userIds" })?.value, "1")
        XCTAssertEqual(query?.first(where: { $0.name == "size" })?.value, "150x150")
        XCTAssertEqual(try PublicAvatar.imageURL(from: payload(url: "https://tr.rbxcdn.com/example.png"), userID: "1").host, "tr.rbxcdn.com")
        for url in ["http://tr.rbxcdn.com/example.png", "https://tr.rbxcdn.com.evil.test/a",
                    "https://evil.test@tr.rbxcdn.com/a", "https://tr.rbxcdn.com:443/a",
                    "https://tr.rbxcdn.com/a?secret=synthetic", "https://tr.rbxcdn.com/a#fragment",
                    "https://other.rbxcdn.com/a"] {
            XCTAssertThrowsError(try PublicAvatar.imageURL(from: payload(url: url), userID: "1"))
        }
    }

    func testWrongTargetPendingAndMalformedMetadataAreRejected() throws {
        XCTAssertThrowsError(try PublicAvatar.imageURL(from: payload(url: "https://tr.rbxcdn.com/a", target: 2), userID: "1"))
        XCTAssertThrowsError(try PublicAvatar.imageURL(from: payload(url: "https://tr.rbxcdn.com/a", state: "Pending"), userID: "1"))
        XCTAssertThrowsError(try PublicAvatar.imageURL(from: Data(#"{"data":[]}"#.utf8), userID: "1"))
        XCTAssertThrowsError(try PublicAvatar.imageURL(from: Data(repeating: 32, count: 262_145), userID: "1"))
    }

    func testTwoPhaseTransportHasNoCredentials() async throws {
        AvatarProtocolFixture.reset()
        let data = try await PublicAvatar.load(userID: "1", configuration: configuration())
        XCTAssertEqual(data, Data([137, 80, 78, 71, 13, 10, 26, 10]))
        XCTAssertEqual(AvatarProtocolFixture.hosts, ["thumbnails.roblox.com", "tr.rbxcdn.com"])
        XCTAssertTrue(AvatarProtocolFixture.noCredentials)
    }

    func testUnapprovedImageHostIsNotRequested() async throws {
        AvatarProtocolFixture.reset()
        do {
            _ = try await PublicAvatar.load(userID: "2", configuration: configuration())
            XCTFail("Expected destination rejection")
        } catch let error as PublicAvatar.Failure {
            guard case .unavailable = error else { return XCTFail("Unexpected failure") }
        }
        XCTAssertEqual(AvatarProtocolFixture.hosts, ["thumbnails.roblox.com"])
    }

    func testRateLimitedMetadataDoesNotFetchImage() async throws {
        AvatarProtocolFixture.reset()
        do {
            _ = try await PublicAvatar.load(userID: "3", configuration: configuration())
            XCTFail("Expected rate limit")
        } catch let error as PublicAvatar.Failure {
            guard case .rateLimited = error else { return XCTFail("Unexpected failure") }
        }
        XCTAssertEqual(AvatarProtocolFixture.hosts, ["thumbnails.roblox.com"])
    }

    private func configuration() -> URLSessionConfiguration {
        let value = URLSessionConfiguration.ephemeral
        value.protocolClasses = [AvatarProtocolFixture.self]
        return value
    }

    private func payload(url: String, target: UInt64 = 1, state: String = "Completed") -> Data {
        try! JSONSerialization.data(withJSONObject: ["data": [
            ["targetId": target, "state": state, "imageUrl": url]
        ]])
    }
}

private final class AvatarProtocolFixture: URLProtocol {
    private static let lock = NSLock()
    private static var requests: [URLRequest] = []

    static func reset() { lock.lock(); requests = []; lock.unlock() }
    static var hosts: [String] {
        lock.lock(); defer { lock.unlock() }
        return requests.compactMap { $0.url?.host }
    }
    static var noCredentials: Bool {
        lock.lock(); defer { lock.unlock() }
        return requests.allSatisfy {
            !$0.httpShouldHandleCookies && $0.value(forHTTPHeaderField: "Cookie") == nil &&
            $0.value(forHTTPHeaderField: "Authorization") == nil
        }
    }
    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        Self.lock.lock(); Self.requests.append(request); Self.lock.unlock()
        let url = request.url!
        let id = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems?
            .first(where: { $0.name == "userIds" })?.value ?? "1"
        let response = HTTPURLResponse(url: url, statusCode: id == "3" ? 429 : 200,
                                       httpVersion: nil, headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        if url.host == "thumbnails.roblox.com" {
            let image = id == "2" ? "https://never-contact.invalid/a.png" : "https://tr.rbxcdn.com/example.png"
            let body = try! JSONSerialization.data(withJSONObject: ["data": [
                ["targetId": Int(id)!, "state": "Completed", "imageUrl": image]
            ]])
            client?.urlProtocol(self, didLoad: body)
        } else {
            client?.urlProtocol(self, didLoad: Data([137, 80, 78, 71, 13, 10, 26, 10]))
        }
        client?.urlProtocolDidFinishLoading(self)
    }
    override func stopLoading() {}
}
