import AppKit
import SwiftUI
import UniformTypeIdentifiers
import REACore

@MainActor
struct ReleaseDownloadView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var working = false
    @State private var message = "Choose a package to download and verify."
    @State private var chosenAsset: ReleaseChecker.Asset?
    @State private var confirmDownload = false
    @State private var generation = UUID()
    @State private var task: Task<Void, Never>?
    @State private var activePanel: NSSavePanel?

    let release: ReleaseChecker.Release

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Download REA \(release.version)").font(.title2.bold())
            Text("REA checks the package against GitHub's published SHA-256 digest before saving. This checks file integrity, not Apple signing or notarization.")
            ForEach(release.assets) { asset in
                Button("Download and Verify \(asset.url.pathExtension.uppercased()) (\(ByteCountFormatter.string(fromByteCount: asset.size, countStyle: .file)))") {
                    chosenAsset = asset
                    confirmDownload = true
                }
                .accessibilityIdentifier("download-release-" + asset.url.pathExtension)
                .disabled(working)
            }
            if working {
                ProgressView("Downloading and verifying…")
                Button("Cancel Download") { cancel() }
                    .accessibilityIdentifier("cancel-release-download")
            }
            Text(message)
                .accessibilityIdentifier("release-download-status")
            Text("No automatic installation or execution. Back up your organizer before manually changing builds, and review the release notes.")
                .font(.caption).foregroundStyle(.secondary)
            HStack {
                Link("Release Notes", destination: release.url)
                Spacer()
                Button("Done") { dismiss() }
                    .keyboardShortcut(.cancelAction)
                    .disabled(working)
            }
        }
        .padding(20)
        .frame(width: 480)
        .fixedSize(horizontal: false, vertical: true)
        .interactiveDismissDisabled(working)
        .confirmationDialog("Download this newer stable release?", isPresented: $confirmDownload,
                            presenting: chosenAsset) { asset in
            Button("Download and Verify") { download(asset) }
            Button("Cancel", role: .cancel) {}
        } message: { _ in
            Text("The package is saved only after its size and SHA-256 match the published release. macOS download protection remains enabled.")
        }
        .onDisappear { cancel() }
    }

    private func cancel() {
        generation = UUID()
        task?.cancel()
        task = nil
        activePanel?.cancel(nil)
        activePanel = nil
        working = false
        message = "Download cancelled."
    }

    private func download(_ asset: ReleaseChecker.Asset) {
        guard !working else { return }
        let token = UUID()
        generation = token
        working = true
        message = "Downloading and checking SHA-256…"
        let installed = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        task = Task {
            do {
                let file = try await ReleaseAssetDownload.download(release: release, asset: asset,
                                                                   currentVersion: installed)
                defer { file.discard() }
                guard !Task.isCancelled, generation == token else { return }
                message = "SHA-256 verified. Choose where to save the package."
                guard let destination = await saveDestination(asset) else {
                    if generation == token { message = "Download not saved."; working = false }
                    return
                }
                guard !Task.isCancelled, generation == token else { return }
                let scoped = destination.startAccessingSecurityScopedResource()
                defer { if scoped { destination.stopAccessingSecurityScopedResource() } }
                let worker = Task.detached(priority: .userInitiated) { try file.save(to: destination) }
                try await withTaskCancellationHandler {
                    try await worker.value
                } onCancel: { worker.cancel() }
                guard !Task.isCancelled, generation == token else { return }
                message = "Verified package saved. Review it before installing manually."
            } catch {
                guard !Task.isCancelled, generation == token else { return }
                message = (error as? ReleaseAssetDownload.Failure)?.errorDescription
                    ?? "Could not complete the verified download."
            }
            if generation == token { working = false; task = nil }
        }
    }

    private func saveDestination(_ asset: ReleaseChecker.Asset) async -> URL? {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = asset.name
        panel.allowedContentTypes = [asset.url.pathExtension == "zip" ? .zip : .diskImage]
        panel.canCreateDirectories = true
        panel.isExtensionHidden = false
        panel.directoryURL = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask).first
        panel.prompt = "Save Verified Download"
        activePanel = panel
        let response: NSApplication.ModalResponse = await withCheckedContinuation { continuation in
            if let window = NSApp.keyWindow {
                panel.beginSheetModal(for: window) { continuation.resume(returning: $0) }
            } else {
                panel.begin { continuation.resume(returning: $0) }
            }
        }
        activePanel = nil
        return response == .OK ? panel.url : nil
    }
}
