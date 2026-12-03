import Foundation

public enum PublicAvatar {
    public enum Failure: LocalizedError {
        case unavailable, rateLimited
        public var errorDescription: String? {
            switch self {
            case .unavailable: return "The public avatar is unavailable."
            case .rateLimited: return "Roblox is limiting avatar requests. Try again later."
            }
        }
    }

    public static func request(userID: String) throws -> URLRequest {
        let profile = try PublicProfileDestination(input: userID)
        var url = URLComponents()
        url.scheme = "https"
        url.host = "thumbnails.roblox.com"
        url.path = "/v1/users/avatar-headshot"
        url.queryItems = [
            URLQueryItem(name: "userIds", value: profile.userID),
            URLQueryItem(name: "size", value: "150x150"),
            URLQueryItem(name: "format", value: "Png"),
            URLQueryItem(name: "isCircular", value: "false")
        ]
        return publicRequest(url.url!, accept: "application/json")
    }

    public static func imageURL(from data: Data, userID: String) throws -> URL {
        struct Payload: Decodable {
            struct Image: Decodable {
                let targetId: UInt64
                let state: String
                let imageUrl: String?
            }
            let data: [Image]
        }
        let profile = try PublicProfileDestination(input: userID)
        guard data.count <= 262_144,
              let payload = try? JSONDecoder().decode(Payload.self, from: data),
              payload.data.count == 1, let image = payload.data.first,
              String(image.targetId) == profile.userID, image.state == "Completed",
              let rawURL = image.imageUrl, rawURL.utf8.count <= 4096,
              !rawURL.contains("\\"),
              let url = URLComponents(string: rawURL),
              url.scheme == "https", url.percentEncodedHost?.lowercased() == "tr.rbxcdn.com",
              url.user == nil, url.password == nil, url.port == nil,
              url.query == nil, url.fragment == nil,
              let destination = url.url else { throw Failure.unavailable }
        return destination
    }

    public static func load(userID: String) async throws -> Data {
        try await load(userID: userID, configuration: .ephemeral)
    }

    static func load(userID: String, configuration: URLSessionConfiguration) async throws -> Data {
        do {
            let metadata = try await BoundedPublicRequest.load(try request(userID: userID), configuration: configuration)
            try Task.checkCancellation()
            let url = try imageURL(from: metadata, userID: userID)
            let image = try await BoundedPublicRequest.load(publicRequest(url, accept: "image/png"),
                                                           configuration: configuration)
            guard image.starts(with: [137, 80, 78, 71, 13, 10, 26, 10]) else { throw Failure.unavailable }
            return image
        } catch BoundedPublicRequest.Failure.rateLimited {
            throw Failure.rateLimited
        } catch let error as CancellationError { throw error }
        catch let error as URLError where error.code == .cancelled { throw error }
        catch { throw Failure.unavailable }
    }

    private static func publicRequest(_ url: URL, accept: String) -> URLRequest {
        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
        request.httpShouldHandleCookies = false
        request.setValue(accept, forHTTPHeaderField: "Accept")
        return request
    }
}
