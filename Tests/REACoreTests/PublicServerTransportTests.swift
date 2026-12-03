import Foundation
import XCTest
@testable import REACore

final class PublicServerTransportTests: XCTestCase {
    private func configuration() -> URLSessionConfiguration {
        let value = URLSessionConfiguration.ephemeral
        value.protocolClasses = [ServerProtocolFixture.self]
        return value
    }

    func testValidResponseUsesCookieFreeCanonicalTransport() async throws {
        ServerProtocolFixture.reset()
        let page = try await PublicRobloxServers.load(placeID: "123", cursor: "valid",
                                                      configuration: configuration())
        XCTAssertTrue(page.data.isEmpty)
        XCTAssertEqual(ServerProtocolFixture.hosts, ["games.roblox.com"])
        XCTAssertTrue(ServerProtocolFixture.noCredentials)
    }

    func testRateLimitHasDistinctError() async throws {
        ServerProtocolFixture.reset()
        do {
            _ = try await PublicRobloxServers.load(placeID: "123", cursor: "rate",
                                                   configuration: configuration())
            XCTFail("Expected rate limiting.")
        } catch let error as PublicRobloxServers.Failure {
            guard case .rateLimited = error else { return XCTFail("Unexpected response error.") }
        }
    }

    func testRedirectIsRejectedWithoutContactingNewHost() async throws {
        ServerProtocolFixture.reset()
        let rejected = expectation(description: "Session delegate explicitly rejects redirect")
        do {
            _ = try await PublicRobloxServers.load(placeID: "123", cursor: "redirect",
                configuration: configuration(), onRedirectDecision: { decision in
                    XCTAssertNil(decision)
                    ServerProtocolFixture.finishRedirect()
                    rejected.fulfill()
                })
            XCTFail("Expected redirect rejection.")
        } catch let error as PublicRobloxServers.Failure {
            guard case .unavailable = error else { return XCTFail("Unexpected redirect error.") }
        } catch let error as URLError {
            XCTAssertEqual(error.code, .unknown)
        }
        await fulfillment(of: [rejected], timeout: 3)
        XCTAssertEqual(ServerProtocolFixture.hosts, ["games.roblox.com"])
    }

    func testOversizedUnfinishedBodyIsRejectedAndCanceled() async throws {
        let stopped = expectation(description: "Oversized response transport canceled")
        ServerProtocolFixture.reset { stopped.fulfill() }
        do {
            _ = try await PublicRobloxServers.load(placeID: "123", cursor: "oversize",
                                                   configuration: configuration())
            XCTFail("Expected byte-limit rejection.")
        } catch let error as PublicRobloxServers.Failure {
            guard case .invalidPage = error else { return XCTFail("Unexpected byte-limit error.") }
        }
        await fulfillment(of: [stopped], timeout: 3)
    }
}

private final class ServerProtocolFixture: URLProtocol {
    private static let lock = NSLock()
    private static var requests: [URLRequest] = []
    private static var redirect: ServerProtocolFixture?
    private static var onStop: (() -> Void)?

    static func reset(onStop: (() -> Void)? = nil) {
        lock.lock()
        defer { lock.unlock() }
        requests = []
        redirect = nil
        self.onStop = onStop
    }

    static func finishRedirect() {
        lock.lock()
        let pending = redirect
        redirect = nil
        lock.unlock()
        if let pending { pending.client?.urlProtocolDidFinishLoading(pending) }
    }

    static var hosts: [String] {
        lock.lock()
        defer { lock.unlock() }
        return requests.compactMap { $0.url?.host }
    }

    static var noCredentials: Bool {
        lock.lock()
        defer { lock.unlock() }
        return requests.allSatisfy {
            !$0.httpShouldHandleCookies &&
            $0.value(forHTTPHeaderField: "Cookie") == nil &&
            $0.value(forHTTPHeaderField: "Authorization") == nil
        }
    }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    private var scenario: String? {
        URLComponents(url: request.url!, resolvingAgainstBaseURL: false)?
            .queryItems?.first(where: { $0.name == "cursor" })?.value
    }

    override func startLoading() {
        Self.lock.lock()
        Self.requests.append(request)
        Self.lock.unlock()
        if scenario == "redirect" {
            Self.lock.lock()
            Self.redirect = self
            Self.lock.unlock()
            let destination = URL(string: "https://never-contact.invalid/")!
            let response = HTTPURLResponse(url: request.url!, statusCode: 302, httpVersion: nil,
                                           headerFields: ["Location": destination.absoluteString])!
            client?.urlProtocol(self, wasRedirectedTo: URLRequest(url: destination),
                                redirectResponse: response)
            return
        }
        let response = HTTPURLResponse(url: request.url!, statusCode: scenario == "rate" ? 429 : 200,
                                       httpVersion: nil, headerFields: ["Content-Type": "application/json"])!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        if scenario == "oversize" {
            client?.urlProtocol(self, didLoad: Data(repeating: 32, count: 262_145))
            // Deliberately unfinished: the byte cap must cancel this transport.
            return
        }
        client?.urlProtocol(self, didLoad: Data("{\"data\":[]}".utf8))
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {
        guard scenario == "oversize" else { return }
        Self.lock.lock()
        let callback = Self.onStop
        Self.onStop = nil
        Self.lock.unlock()
        callback?()
    }
}
