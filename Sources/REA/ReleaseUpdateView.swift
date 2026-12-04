import SwiftUI
import REACore

@MainActor
struct ReleaseUpdateView: View {
    @State private var showDownload = false
    @State private var checking = false
    @State private var outcome: ReleaseChecker.Outcome?
    @State private var errorMessage: String?
    @State private var generation = UUID()
    @State private var task: Task<Void, Never>?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Button(checking ? "Checking for Updates…" : "Check for Updates") { check() }
                .accessibilityIdentifier("check-for-updates")
                .disabled(checking)
            if let outcome {
                Text(message(outcome))
                    .accessibilityIdentifier("update-check-status")
                if case let .available(release) = outcome {
                    Link("View Release and Notes on GitHub", destination: release.url)
                        .accessibilityIdentifier("view-published-release")
                    Button("Download and Verify…") { showDownload = true }
                        .accessibilityIdentifier("download-published-release")
                        .disabled(release.assets.isEmpty)
                    if release.assets.isEmpty {
                        Text("This release has no supported package with a published SHA-256 digest.")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
            } else if let errorMessage {
                Text(errorMessage).accessibilityIdentifier("update-check-status")
            }
            Text("Checks published stable releases on request. Use Browse REA Builds for development builds.")
                .font(.caption).foregroundStyle(.secondary)
        }
        .sheet(isPresented: $showDownload) {
            if case let .available(release) = outcome { ReleaseDownloadView(release: release) }
        }
        .onDisappear {
            showDownload = false
            generation = UUID()
            task?.cancel()
            task = nil
            checking = false
            outcome = nil
            errorMessage = nil
        }
    }

    private func message(_ outcome: ReleaseChecker.Outcome) -> String {
        switch outcome {
        case .available(let release): return "A newer published REA release is available: \(release.version)."
        case .noNewerRelease(let version): return "No newer stable release found. Latest published version: \(version)."
        case .noPublishedRelease: return "No published stable REA release is available."
        }
    }

    private func check() {
        guard !checking else { return }
        let token = UUID()
        generation = token
        outcome = nil
        errorMessage = nil
        checking = true
        let installed = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        task = Task {
            do {
                let result = try await ReleaseChecker.check(currentVersion: installed)
                guard !Task.isCancelled, generation == token else { return }
                outcome = result
            } catch {
                guard !Task.isCancelled, generation == token else { return }
                errorMessage = (error as? ReleaseChecker.Failure)?.errorDescription
                    ?? "Could not check published REA releases."
            }
            if generation == token { checking = false }
        }
    }
}
