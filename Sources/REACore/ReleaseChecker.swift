import Foundation

public enum ReleaseChecker {
    public struct Version: Comparable, CustomStringConvertible, Sendable {
        private let numbers: [String]
        private let prerelease: [String]

        public init?(_ text: String) {
            guard !text.isEmpty, text.utf8.count <= 128 else { return nil }
            let value = text.hasPrefix("v") ? String(text.dropFirst()) : text
            let build = value.split(separator: "+", maxSplits: 1, omittingEmptySubsequences: false)
            if build.count == 2, !Self.validIdentifiers(build[1], allowNumericZeros: true) { return nil }
            guard let base = build.first, !base.isEmpty else { return nil }
            let release = base.split(separator: "-", maxSplits: 1, omittingEmptySubsequences: false)
            guard let core = release.first, !core.isEmpty else { return nil }
            let components = core.split(separator: ".", omittingEmptySubsequences: false).map(String.init)
            guard components.count == 3, components.allSatisfy({
                Self.numeric($0) && ($0.count == 1 || $0.first != "0")
            }) else { return nil }
            if release.count == 2, !Self.validIdentifiers(release[1], allowNumericZeros: false) { return nil }
            numbers = components
            prerelease = release.count == 2 ? release[1].split(separator: ".").map(String.init) : []
        }

        public var isStable: Bool { prerelease.isEmpty }
        public var description: String {
            numbers.joined(separator: ".") + (prerelease.isEmpty ? "" : "-" + prerelease.joined(separator: "."))
        }

        private static func numeric(_ value: String) -> Bool {
            !value.isEmpty && value.utf8.allSatisfy { (48...57).contains($0) }
        }

        private static func validIdentifiers(_ value: Substring, allowNumericZeros: Bool) -> Bool {
            guard !value.isEmpty else { return false }
            return value.split(separator: ".", omittingEmptySubsequences: false).allSatisfy { token in
                !token.isEmpty && token.utf8.allSatisfy {
                    (48...57).contains($0) || (65...90).contains($0) || (97...122).contains($0) || $0 == 45
                } && (allowNumericZeros || !numeric(String(token)) || token.count == 1 || token.first != "0")
            }
        }

        private static func numericLess(_ lhs: String, _ rhs: String) -> Bool {
            lhs.count == rhs.count ? lhs < rhs : lhs.count < rhs.count
        }

        public static func < (lhs: Self, rhs: Self) -> Bool {
            for (first, second) in zip(lhs.numbers, rhs.numbers) where first != second {
                return numericLess(first, second)
            }
            if lhs.prerelease.isEmpty || rhs.prerelease.isEmpty {
                return !lhs.prerelease.isEmpty && rhs.prerelease.isEmpty
            }
            for (first, second) in zip(lhs.prerelease, rhs.prerelease) where first != second {
                let firstNumeric = numeric(first), secondNumeric = numeric(second)
                if firstNumeric && secondNumeric { return numericLess(first, second) }
                if firstNumeric != secondNumeric { return firstNumeric }
                return first < second
            }
            return lhs.prerelease.count < rhs.prerelease.count
        }
    }

    public struct Asset: Equatable, Identifiable, Sendable {
        public static let maximumSize: Int64 = 100 * 1_024 * 1_024
        static let names: Set<String> = ["REA-Account-Manager-arm64.zip", "REA-Account-Manager-arm64.dmg"]
        public let name: String
        public let size: Int64
        public let sha256: String
        public let url: URL
        public var id: String { name }

        func isValid(tag: String) -> Bool {
            guard Self.names.contains(name), size > 0, size <= Self.maximumSize,
                  sha256.utf8.count == 64, sha256.utf8.allSatisfy({
                      (48...57).contains($0) || (97...102).contains($0)
                  }), let version = Version(tag), version.isStable,
                  let parts = URLComponents(url: url, resolvingAgainstBaseURL: false)
            else { return false }
            return parts.scheme == "https" && parts.percentEncodedHost?.lowercased() == "github.com" &&
                parts.user == nil && parts.password == nil && parts.port == nil &&
                parts.query == nil && parts.fragment == nil &&
                parts.path == "/gilronald14/Account-Manger-for-MAC/releases/download/\(tag)/\(name)"
        }
    }

    public struct Release: Equatable, Sendable {
        public let version: Version
        public let url: URL
        public let tag: String
        public let assets: [Asset]
    }

    public enum Outcome: Equatable, Sendable {
        case available(Release), noNewerRelease(Version), noPublishedRelease
    }

    public enum Failure: LocalizedError {
        case unknownVersion, unavailable, rateLimited
        public var errorDescription: String? {
            switch self {
            case .unknownVersion: return "This build's version could not be compared. Browse REA Builds for development versions."
            case .unavailable: return "Could not check published REA releases. Try again later or browse REA Builds."
            case .rateLimited: return "GitHub is limiting update checks. Wait before trying again."
            }
        }
    }

    private struct Payload: Decodable {
        let tag_name: String
        let html_url: String
        let draft: Bool
        let prerelease: Bool
        let assets: [AssetPayload]?
    }

    private struct AssetPayload: Decodable {
        let name: String
        let state: String
        let size: Int64
        let digest: String?
        let browser_download_url: String
    }

    static func request() -> URLRequest {
        let url = URL(string: "https://api.github.com/repos/gilronald14/Account-Manger-for-MAC/releases/latest")!
        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
        request.httpShouldHandleCookies = false
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue("2026-03-10", forHTTPHeaderField: "X-GitHub-Api-Version")
        request.setValue("REA-Account-Manager", forHTTPHeaderField: "User-Agent")
        return request
    }

    static func decode(_ data: Data, currentVersion: String) throws -> Outcome {
        guard let installed = Version(currentVersion) else { throw Failure.unknownVersion }
        guard data.count <= 262_144, let payload = try? JSONDecoder().decode(Payload.self, from: data),
              !payload.draft, !payload.prerelease, let version = Version(payload.tag_name), version.isStable,
              payload.html_url.utf8.count <= 4096, let page = URLComponents(string: payload.html_url),
              page.scheme == "https", page.percentEncodedHost?.lowercased() == "github.com",
              page.user == nil, page.password == nil, page.port == nil, page.query == nil, page.fragment == nil,
              page.path == "/gilronald14/Account-Manger-for-MAC/releases/tag/\(payload.tag_name)",
              let url = URL(string: "https://github.com/gilronald14/Account-Manger-for-MAC/releases/tag/\(payload.tag_name)")
        else { throw Failure.unavailable }
        guard version > installed else { return .noNewerRelease(version) }
        let candidates = (payload.assets ?? []).filter { Asset.names.contains($0.name) }
        guard Set(candidates.map(\.name)).count == candidates.count else { throw Failure.unavailable }
        let assets = candidates.compactMap { item -> Asset? in
            guard item.state == "uploaded", let digest = item.digest, digest.hasPrefix("sha256:"),
                  item.browser_download_url.utf8.count <= 4_096,
                  let rawURL = URL(string: item.browser_download_url) else { return nil }
            let asset = Asset(name: item.name, size: item.size,
                              sha256: String(digest.dropFirst(7)).lowercased(), url: rawURL)
            guard asset.isValid(tag: payload.tag_name) else { return nil }
            var canonical = URLComponents()
            canonical.scheme = "https"
            canonical.host = "github.com"
            canonical.path = "/gilronald14/Account-Manger-for-MAC/releases/download/\(payload.tag_name)/\(item.name)"
            guard let canonicalURL = canonical.url else { return nil }
            return Asset(name: asset.name, size: asset.size, sha256: asset.sha256, url: canonicalURL)
        }
        return .available(Release(version: version, url: url, tag: payload.tag_name, assets: assets))
    }

    public static func check(currentVersion: String) async throws -> Outcome {
        try await check(currentVersion: currentVersion, configuration: .ephemeral)
    }

    static func check(currentVersion: String, configuration: URLSessionConfiguration) async throws -> Outcome {
        try Task.checkCancellation()
        guard Version(currentVersion) != nil else { throw Failure.unknownVersion }
        do {
            let data = try await BoundedPublicRequest.load(request(), configuration: configuration)
            try Task.checkCancellation()
            return try decode(data, currentVersion: currentVersion)
        } catch BoundedPublicRequest.Failure.notFound {
            try Task.checkCancellation()
            return .noPublishedRelease
        } catch BoundedPublicRequest.Failure.rateLimited {
            try Task.checkCancellation()
            throw Failure.rateLimited
        } catch let error as CancellationError { throw error }
        catch let error as URLError where error.code == .cancelled { throw error }
        catch let error as Failure { throw error }
        catch { throw Failure.unavailable }
    }
}
