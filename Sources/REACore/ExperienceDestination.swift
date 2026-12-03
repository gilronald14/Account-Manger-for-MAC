import Foundation

/// A public experience page. Canonicalization drops query data such as tracking links.
public struct ExperienceDestination: Equatable {
    public let placeID: String
    public let url: URL

    public init(input: String) throws {
        let input = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let number = Self.number(input) ?? Self.placeNumber(fromPublicPage: input),
              let url = Self.publicURL(forPlaceID: String(number)) else {
            throw InputError.placeID
        }
        placeID = String(number)
        self.url = url
    }

    static func publicURL(forPlaceID placeID: String) -> URL? {
        guard let value = number(placeID) else { return nil }
        return URL(string: "https://www.roblox.com/games/\(value)")
    }

    private static func number(_ input: String) -> UInt64? {
        guard !input.isEmpty, input.utf8.allSatisfy({ (48...57).contains($0) }),
              let value = UInt64(input), value > 0 else { return nil }
        return value
    }

    private static func placeNumber(fromPublicPage input: String) -> UInt64? {
        guard let components = RobloxPage.components(input) else { return nil }

        // A private or reserved server link must not silently turn into a public join.
        let inviteParameters = ["privateserverlinkcode", "linkcode", "gameinstanceid", "accesscode", "jobid"]
        guard !(components.queryItems ?? []).contains(where: {
            inviteParameters.contains($0.name.lowercased())
        }) else { return nil }

        return placeNumber(fromPath: components.percentEncodedPath)
    }
}

extension ExperienceDestination {
    fileprivate static func placeNumber(fromPath rawPath: String) -> UInt64? {
        var path = rawPath.components(separatedBy: "/")
        if path.last == "" { path.removeLast() }
        guard (3...4).contains(path.count), path[0].isEmpty,
              path[1] == "games", let place = number(path[2]) else { return nil }
        if path.count == 4 {
            guard let slug = path[3].removingPercentEncoding, !slug.isEmpty,
                  slug != ".", slug != "..", !slug.contains("/"), !slug.contains("\\") else { return nil }
        }
        return place
    }
}

/// A user-supplied Roblox invitation for immediate browser handoff.
public struct PrivateServerInvitation {
    public let url: URL

    public init(input: String) throws {
        let input = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let components = RobloxPage.components(input),
              components.fragment == nil,
              let query = components.queryItems else { throw InvalidInvitation() }

        var destination = URLComponents()
        destination.scheme = "https"
        destination.host = "www.roblox.com"
        if components.percentEncodedPath == "/share",
           query.count == 2, query.contains(URLQueryItem(name: "type", value: "Server")),
           let code = query.first(where: { $0.name == "code" })?.value,
           Self.validCode(code) {
            destination.path = "/share"
            destination.queryItems = [URLQueryItem(name: "code", value: code),
                                      URLQueryItem(name: "type", value: "Server")]
        } else if let place = ExperienceDestination.placeNumber(fromPath: components.percentEncodedPath),
                  query.count == 1, query[0].name == "privateServerLinkCode",
                  let code = query[0].value, Self.validCode(code) {
            destination.path = "/games/\(place)"
            destination.queryItems = [URLQueryItem(name: "privateServerLinkCode", value: code)]
        } else {
            throw InvalidInvitation()
        }
        guard let url = destination.url else { throw InvalidInvitation() }
        self.url = url
    }

    private static func validCode(_ input: String) -> Bool {
        (1...256).contains(input.utf8.count) && input.utf8.allSatisfy {
            (48...57).contains($0) || (65...90).contains($0) || (97...122).contains($0) ||
            $0 == 45 || $0 == 95
        }
    }
}

private struct InvalidInvitation: LocalizedError {
    var errorDescription: String? { "Paste a Roblox private server invitation link." }
}

private enum RobloxPage {
    static func components(_ input: String) -> URLComponents? {
        guard input.utf8.count <= 4096, !input.contains("\\"),
              let components = URLComponents(string: input),
              components.scheme?.lowercased() == "https",
              let host = components.percentEncodedHost?.lowercased(),
              host == "roblox.com" || host == "www.roblox.com",
              components.user == nil, components.password == nil,
              components.port == nil else { return nil }
        return components
    }
}

/// User-entered public metadata; does not verify ownership or an authenticated identity.
public struct PublicProfileDestination: Equatable {
    public let userID: String
    public let url: URL

    public init(input: String) throws {
        let input = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard input.utf8.count <= 4096 else { throw InputError.publicProfile }
        let rawID: String
        if input.utf8.allSatisfy({ (48...57).contains($0) }) {
            rawID = input
        } else {
            guard let page = RobloxPage.components(input),
                  page.query == nil, page.fragment == nil else { throw InputError.publicProfile }
            var path = page.percentEncodedPath.components(separatedBy: "/")
            if path.last == "" { path.removeLast() }
            guard path.count == 4, path[0].isEmpty, path[1] == "users",
                  path[3] == "profile" else { throw InputError.publicProfile }
            rawID = path[2]
        }
        guard !rawID.isEmpty, rawID.utf8.count <= 20, rawID.utf8.allSatisfy({ (48...57).contains($0) }),
              let number = UInt64(rawID), number > 0,
              let url = URL(string: "https://www.roblox.com/users/\(number)/profile")
        else { throw InputError.publicProfile }
        userID = String(number)
        self.url = url
    }
}
