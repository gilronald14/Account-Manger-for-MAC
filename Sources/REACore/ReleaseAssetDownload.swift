import Foundation
import CryptoKit
import CoreServices

public enum ReleaseAssetDownload {
    public enum Failure: LocalizedError {
        case unavailable, rateLimited, invalidRelease, sizeMismatch, integrity, storage, quarantine
        public var errorDescription: String? {
            switch self {
            case .unavailable: return "Could not download this published update. Try again later."
            case .rateLimited: return "GitHub is limiting downloads. Wait before trying again."
            case .invalidRelease: return "A newer stable release with a valid published SHA-256 digest is required."
            case .sizeMismatch: return "The download size did not match the published release. No update was saved."
            case .integrity: return "The download did not match GitHub's published SHA-256 digest. No update was saved."
            case .storage: return "Could not save the verified download. Choose another folder on your Mac."
            case .quarantine: return "Could not preserve macOS download protection. Choose a normal Mac folder."
            }
        }
    }

    public struct VerifiedDownload: Sendable {
        public let fileURL: URL
        public let asset: ReleaseChecker.Asset
        private let origin: URL
        private let directory: URL

        fileprivate init(fileURL: URL, asset: ReleaseChecker.Asset, origin: URL, directory: URL) {
            self.fileURL = fileURL
            self.asset = asset
            self.origin = origin
            self.directory = directory
        }

        public func discard() {
            try? FileManager.default.removeItem(at: directory)
        }

        /// Copies to a private sibling, verifies the copied bytes, then commits the requested save.
        public func save(to destination: URL) throws {
            try Task.checkCancellation()
            guard destination.isFileURL,
                  destination.pathExtension.lowercased() == fileURL.pathExtension.lowercased()
            else { throw Failure.storage }
            let manager = FileManager.default
            var relationship: FileManager.URLRelationship = .other
            try manager.getRelationship(&relationship, ofDirectoryAt: directory,
                                        toItemAt: destination.deletingLastPathComponent())
            guard relationship == .other else { throw Failure.storage }
            if manager.fileExists(atPath: destination.path) {
                let values = try destination.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey])
                guard values.isRegularFile == true, values.isSymbolicLink != true else { throw Failure.storage }
            }
            let staging = destination.deletingLastPathComponent()
                .appendingPathComponent(".REA-update-" + UUID().uuidString + ".partial")
            defer { try? manager.removeItem(at: staging) }
            do {
                try manager.copyItem(at: fileURL, to: staging)
                try ReleaseAssetDownload.verify(staging, asset: asset)
                try ReleaseAssetDownload.quarantine(staging, asset: asset, origin: origin)
                try Task.checkCancellation()
                if manager.fileExists(atPath: destination.path) {
                    _ = try manager.replaceItemAt(destination, withItemAt: staging,
                                                  backupItemName: nil, options: .usingNewMetadataOnly)
                } else {
                    try manager.moveItem(at: staging, to: destination)
                }
            } catch let error as CancellationError { throw error }
            catch let error as Failure { throw error }
            catch { throw Failure.storage }
        }
    }

    public static func download(release: ReleaseChecker.Release, asset: ReleaseChecker.Asset,
                                currentVersion: String) async throws -> VerifiedDownload {
        try await download(release: release, asset: asset, currentVersion: currentVersion,
                           configuration: .ephemeral, temporaryRoot: FileManager.default.temporaryDirectory)
    }

    static func request(_ asset: ReleaseChecker.Asset) -> URLRequest {
        var request = URLRequest(url: asset.url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 30)
        request.httpShouldHandleCookies = false
        request.setValue("application/octet-stream", forHTTPHeaderField: "Accept")
        request.setValue("identity", forHTTPHeaderField: "Accept-Encoding")
        request.setValue("REA-Account-Manager", forHTTPHeaderField: "User-Agent")
        return request
    }

    static func download(release: ReleaseChecker.Release, asset: ReleaseChecker.Asset,
                         currentVersion: String, configuration: URLSessionConfiguration,
                         temporaryRoot: URL) async throws -> VerifiedDownload {
        try Task.checkCancellation()
        guard let installed = ReleaseChecker.Version(currentVersion),
              release.version > installed, release.version.isStable,
              ReleaseChecker.Version(release.tag) == release.version,
              release.assets.contains(asset), asset.isValid(tag: release.tag)
        else { throw Failure.invalidRelease }

        configuration.httpShouldSetCookies = false
        configuration.httpCookieStorage = nil
        configuration.urlCredentialStorage = nil
        configuration.urlCache = nil
        configuration.timeoutIntervalForResource = 120
        let delegateQueue = OperationQueue()
        delegateQueue.maxConcurrentOperationCount = 1
        let session = URLSession(configuration: configuration,
                                 delegate: ReleaseAssetRedirects(original: asset.url),
                                 delegateQueue: delegateQueue)
        defer { session.invalidateAndCancel() }
        let directory = temporaryRoot.appendingPathComponent("REA-update-" + UUID().uuidString, isDirectory: true)
        var keep = false
        defer { if !keep { try? FileManager.default.removeItem(at: directory) } }
        do {
            let (bytes, response) = try await session.bytes(for: request(asset))
            try Task.checkCancellation()
            guard let http = response as? HTTPURLResponse,
                  let finalURL = http.url,
                  finalURL == asset.url || ReleaseAssetRedirects.isCDN(finalURL)
            else { throw Failure.unavailable }
            if http.statusCode == 429 || (http.statusCode == 403 &&
                (http.value(forHTTPHeaderField: "X-RateLimit-Remaining") == "0" ||
                 !(http.value(forHTTPHeaderField: "Retry-After") ?? "").isEmpty)) {
                throw Failure.rateLimited
            }
            guard http.statusCode == 200 else { throw Failure.unavailable }
            guard http.expectedContentLength < 0 || http.expectedContentLength == asset.size
            else { throw Failure.sizeMismatch }

            let manager = FileManager.default
            try manager.createDirectory(at: directory, withIntermediateDirectories: false,
                                        attributes: [.posixPermissions: 0o700])
            let file = directory.appendingPathComponent(asset.name)
            guard manager.createFile(atPath: file.path, contents: nil,
                                     attributes: [.posixPermissions: 0o600]) else { throw Failure.storage }
            let handle = try FileHandle(forWritingTo: file)
            var closed = false
            defer { if !closed { try? handle.close() } }
            var buffer = Data()
            buffer.reserveCapacity(65_536)
            var received: Int64 = 0
            var hash = SHA256()
            for try await byte in bytes {
                guard received < asset.size, received < ReleaseChecker.Asset.maximumSize
                else { throw Failure.sizeMismatch }
                buffer.append(byte)
                received += 1
                if buffer.count == 65_536 {
                    try Task.checkCancellation()
                    try handle.write(contentsOf: buffer)
                    hash.update(data: buffer)
                    buffer.removeAll(keepingCapacity: true)
                }
            }
            try Task.checkCancellation()
            guard received == asset.size else { throw Failure.sizeMismatch }
            if !buffer.isEmpty {
                try handle.write(contentsOf: buffer)
                hash.update(data: buffer)
            }
            guard hex(hash.finalize()) == asset.sha256 else { throw Failure.integrity }
            try handle.close()
            closed = true
            try quarantine(file, asset: asset, origin: release.url)
            try Task.checkCancellation()
            keep = true
            return VerifiedDownload(fileURL: file, asset: asset, origin: release.url, directory: directory)
        } catch let error as CancellationError { throw error }
        catch let error as URLError where error.code == .cancelled { throw error }
        catch let error as Failure { throw error }
        catch is URLError { throw Failure.unavailable }
        catch { throw Failure.storage }
    }

    static func verify(_ file: URL, asset: ReleaseChecker.Asset) throws {
        try Task.checkCancellation()
        let values = try file.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey, .fileSizeKey])
        guard values.isRegularFile == true, values.isSymbolicLink != true,
              Int64(values.fileSize ?? -1) == asset.size else { throw Failure.sizeMismatch }
        let handle = try FileHandle(forReadingFrom: file)
        defer { try? handle.close() }
        var hash = SHA256()
        var count: Int64 = 0
        while let data = try handle.read(upToCount: 65_536), !data.isEmpty {
            try Task.checkCancellation()
            guard count <= asset.size - Int64(data.count) else { throw Failure.sizeMismatch }
            count += Int64(data.count)
            hash.update(data: data)
        }
        guard count == asset.size else { throw Failure.sizeMismatch }
        guard hex(hash.finalize()) == asset.sha256 else { throw Failure.integrity }
    }

    private static func hex(_ digest: SHA256.Digest) -> String {
        digest.map { String(format: "%02x", $0) }.joined()
    }

    private static func quarantine(_ file: URL, asset: ReleaseChecker.Asset, origin: URL) throws {
        let properties: [String: Any] = [
            kLSQuarantineTypeKey as String: kLSQuarantineTypeWebDownload as String,
            kLSQuarantineAgentNameKey as String: "REA Account Manager",
            kLSQuarantineAgentBundleIdentifierKey as String: "com.gilronald14.rea",
            kLSQuarantineDataURLKey as String: asset.url,
            kLSQuarantineOriginURLKey as String: origin
        ]
        do {
            try (file as NSURL).setResourceValue(properties, forKey: .quarantinePropertiesKey)
            let values = try file.resourceValues(forKeys: [.quarantinePropertiesKey])
            guard values.quarantineProperties?[kLSQuarantineTypeKey as String] as? String ==
                    kLSQuarantineTypeWebDownload as String else { throw Failure.quarantine }
        } catch { throw Failure.quarantine }
    }
}

/// Only one canonical GitHub-to-release-CDN handoff; all credentials/headers are rebuilt.
final class ReleaseAssetRedirects: NSObject, URLSessionTaskDelegate, @unchecked Sendable {
    private let original: URL
    // The URLSession's delegate queue is serial.
    private var followed = false

    init(original: URL) { self.original = original; super.init() }

    static func isCDN(_ url: URL) -> Bool {
        guard url.absoluteString.utf8.count <= 32_768,
              let parts = URLComponents(url: url, resolvingAgainstBaseURL: false) else { return false }
        return parts.scheme == "https" && parts.percentEncodedHost?.lowercased() == "release-assets.githubusercontent.com" &&
            parts.user == nil && parts.password == nil && parts.port == nil && parts.fragment == nil &&
            parts.path.hasPrefix("/github-production-release-asset/")
    }

    func urlSession(_ session: URLSession, task: URLSessionTask,
                    willPerformHTTPRedirection response: HTTPURLResponse,
                    newRequest request: URLRequest, completionHandler: @escaping (URLRequest?) -> Void) {
        guard !followed, response.url == original, let destination = request.url, Self.isCDN(destination)
        else { completionHandler(nil); return }
        followed = true
        var clean = URLRequest(url: destination, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 30)
        clean.httpShouldHandleCookies = false
        clean.setValue("application/octet-stream", forHTTPHeaderField: "Accept")
        clean.setValue("identity", forHTTPHeaderField: "Accept-Encoding")
        clean.setValue("REA-Account-Manager", forHTTPHeaderField: "User-Agent")
        completionHandler(clean)
    }
}
