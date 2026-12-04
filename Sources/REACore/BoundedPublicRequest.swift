import Foundation

/// Cookie-free public reads, bounded bodies and no redirect handoff.
enum BoundedPublicRequest {
    enum Failure: Error { case unavailable, rateLimited, oversized, notFound }

    static func load(_ request: URLRequest, configuration: URLSessionConfiguration,
                     onRedirectDecision: (@Sendable (URLRequest?) -> Void)? = nil) async throws -> Data {
        configuration.httpShouldSetCookies = false
        configuration.httpCookieStorage = nil
        configuration.urlCredentialStorage = nil
        configuration.urlCache = nil
        configuration.timeoutIntervalForResource = 20
        let session = URLSession(configuration: configuration, delegate: RejectRedirects(onDecision: onRedirectDecision), delegateQueue: nil)
        defer { session.invalidateAndCancel() }

        let (bytes, response) = try await session.bytes(for: request)
        guard let http = response as? HTTPURLResponse else { throw Failure.unavailable }
        if http.statusCode == 429 || (http.statusCode == 403 &&
            (http.value(forHTTPHeaderField: "X-RateLimit-Remaining") == "0" ||
             !(http.value(forHTTPHeaderField: "Retry-After") ?? "").isEmpty)) {
            throw Failure.rateLimited
        }
        if http.statusCode == 404 { throw Failure.notFound }
        guard http.statusCode == 200 else { throw Failure.unavailable }

        var data = Data()
        for try await byte in bytes {
            guard data.count < 262_144 else { throw Failure.oversized }
            data.append(byte)
        }
        return data
    }
}

private final class RejectRedirects: NSObject, URLSessionTaskDelegate {
    private let onDecision: (@Sendable (URLRequest?) -> Void)?

    init(onDecision: (@Sendable (URLRequest?) -> Void)? = nil) {
        self.onDecision = onDecision
        super.init()
    }

    func urlSession(
        _ session: URLSession,
        task: URLSessionTask,
        willPerformHTTPRedirection response: HTTPURLResponse,
        newRequest request: URLRequest,
        completionHandler: @escaping (URLRequest?) -> Void
    ) {
        let decision: URLRequest? = nil
        completionHandler(decision)
        onDecision?(decision)
    }
}
