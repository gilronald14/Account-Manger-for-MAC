import AppKit
import ImageIO
import SwiftUI
import REACore

func boundedPublicAvatarImage(_ data: Data) -> NSImage? {
    guard data.count <= 262_144, data.starts(with: [137, 80, 78, 71, 13, 10, 26, 10]),
          let source = CGImageSourceCreateWithData(data as CFData, nil),
          CGImageSourceGetCount(source) == 1,
          let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
          let width = properties[kCGImagePropertyPixelWidth] as? NSNumber,
          let height = properties[kCGImagePropertyPixelHeight] as? NSNumber,
          (1...256).contains(width.intValue), (1...256).contains(height.intValue)
    else { return nil }
    return NSImage(data: data)
}

@MainActor
struct PublicAvatarView: View {
    let userID: String
    @AppStorage("disablePublicImages") private var disablePublicImages = false
    @State private var image: NSImage?
    @State private var message: String?
    @State private var loading = false
    @State private var generation = UUID()
    @State private var task: Task<Void, Never>?

    var body: some View {
        HStack(spacing: 8) {
            if let image {
                Image(nsImage: image)
                    .resizable().scaledToFit()
                    .frame(width: 48, height: 48)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Public avatar for the entered profile ID")
                    .accessibilityIdentifier("public-avatar-image")
            }
            VStack(alignment: .leading, spacing: 4) {
                Button(loading ? "Loading Public Avatar…" : "Load Public Avatar") { load() }
                    .accessibilityIdentifier("load-public-avatar")
                    .disabled(disablePublicImages || loading || image != nil)
                Text(disablePublicImages ? "Public images are disabled in Settings." : (message ?? "Optional public image for entered ID \(userID)."))
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .onChange(of: disablePublicImages) { _ in reset() }
        .onChange(of: userID) { _ in reset() }
        .onReceive(NotificationCenter.default.publisher(for: .reaClearPublicImages)) { _ in reset() }
        .onDisappear { reset() }
    }

    private func reset() {
        generation = UUID()
        task?.cancel()
        task = nil
        image = nil
        message = nil
        loading = false
    }

    private func load() {
        guard !disablePublicImages, !loading else { return }
        let token = UUID()
        generation = token
        loading = true
        message = nil
        task = Task {
            do {
                let data = try await PublicAvatar.load(userID: userID)
                guard !disablePublicImages, !Task.isCancelled, generation == token else { return }
                guard let decoded = boundedPublicAvatarImage(data) else { throw PublicAvatar.Failure.unavailable }
                image = decoded
                message = "Public image; account ownership and sign-in are unverified."
            } catch {
                guard !disablePublicImages, !Task.isCancelled, generation == token else { return }
                message = (error as? PublicAvatar.Failure)?.errorDescription ?? "The public avatar is unavailable."
            }
            if generation == token { loading = false }
        }
    }
}
