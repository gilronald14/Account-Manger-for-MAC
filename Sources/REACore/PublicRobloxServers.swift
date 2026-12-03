import Foundation

public struct PublicRobloxServer: Identifiable, Decodable, Equatable {
    public let id: UUID
    public let playing: Int
    public let maxPlayers: Int

    public var availableSlots: Int { max(0, maxPlayers - playing) }

    private enum CodingKeys: String, CodingKey { case id, playing, maxPlayers }

    public init(from decoder: Decoder) throws {
        let row = try decoder.container(keyedBy: CodingKeys.self)
        id = try row.decode(UUID.self, forKey: .id)
        playing = try row.decode(Int.self, forKey: .playing)
        maxPlayers = try row.decode(Int.self, forKey: .maxPlayers)
        guard playing >= 0, maxPlayers > 0 else {
            throw DecodingError.dataCorruptedError(
                forKey: .maxPlayers, in: row, debugDescription: "Invalid server capacity."
            )
        }
    }
}

public struct PublicRobloxServerPage: Decodable, Equatable {
    public let data: [PublicRobloxServer]
    public let previousPageCursor: String?
    public let nextPageCursor: String?
}

public enum PublicRobloxServers {
    public static func request(placeID: String, cursor: String? = nil) throws -> URLRequest {
        let destination = try ExperienceDestination(input: placeID)
        guard let cursor = cursor, !cursor.isEmpty else {
            return makeRequest(placeID: destination.placeID, cursor: nil)
        }
        guard cursor.utf8.count <= 2048, !cursor.unicodeScalars.contains(where: {
            CharacterSet.controlCharacters.contains($0)
        }) else { throw Failure.invalidPage }
        return makeRequest(placeID: destination.placeID, cursor: cursor)
    }

    private static func makeRequest(placeID: String, cursor: String?) -> URLRequest {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "games.roblox.com"
        components.path = "/v1/games/\(placeID)/servers/Public"
        var items = [URLQueryItem(name: "limit", value: "10")]
        if let cursor { items.append(URLQueryItem(name: "cursor", value: cursor)) }
        components.queryItems = items
        components.percentEncodedQuery = components.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")

        var request = URLRequest(url: components.url!, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
        request.httpShouldHandleCookies = false
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        return request
    }

    public enum Failure: LocalizedError {
        case invalidPage, unavailable, rateLimited

        public var errorDescription: String? {
            switch self {
            case .invalidPage: return "Roblox returned an unavailable page. Refresh to try again."
            case .unavailable: return "Public server information is unavailable."
            case .rateLimited: return "Roblox is limiting server requests. Wait before refreshing."
            }
        }
    }

    public static func load(placeID: String, cursor: String? = nil) async throws -> PublicRobloxServerPage {
        try await load(placeID: placeID, cursor: cursor, configuration: .ephemeral)
    }

    static func load(placeID: String, cursor: String? = nil,
                     configuration: URLSessionConfiguration,
                     onRedirectDecision: (@Sendable (URLRequest?) -> Void)? = nil) async throws -> PublicRobloxServerPage {
        let request = try request(placeID: placeID, cursor: cursor)
        configuration.httpShouldSetCookies = false
        configuration.httpCookieStorage = nil
        configuration.urlCredentialStorage = nil
        configuration.urlCache = nil
        configuration.timeoutIntervalForResource = 20
        let session = URLSession(configuration: configuration, delegate: RejectRedirects(onDecision: onRedirectDecision), delegateQueue: nil)
        defer { session.invalidateAndCancel() }

        let (bytes, response) = try await session.bytes(for: request)
        guard let http = response as? HTTPURLResponse else { throw Failure.unavailable }
        if http.statusCode == 429 { throw Failure.rateLimited }
        guard http.statusCode == 200 else { throw Failure.unavailable }

        var data = Data()
        for try await byte in bytes {
            guard data.count < 262_144 else { throw Failure.invalidPage }
            data.append(byte)
        }
        return try decodePage(data)
    }

    public static func decodePage(_ data: Data) throws -> PublicRobloxServerPage {
        let page: PublicRobloxServerPage
        do { page = try JSONDecoder().decode(PublicRobloxServerPage.self, from: data) }
        catch { throw Failure.invalidPage }
        guard Set(page.data.map(\.id)).count == page.data.count else { throw Failure.invalidPage }
        return page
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
