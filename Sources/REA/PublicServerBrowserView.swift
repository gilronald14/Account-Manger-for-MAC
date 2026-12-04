import AppKit
import SwiftUI
import REACore

struct PublicServerBrowserView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @AppStorage("shufflePrefersLeast") private var shufflePrefersLeast = false
    @State private var request = PageRequest()
    @State private var page: PublicRobloxServerPage?
    @State private var selected: UUID?
    @State private var hideFull = false
    @State private var sortOrder = SortOrder.fewest
    @State private var loading = true
    @State private var errorMessage: String?
    @State private var handoff: String?

    let placeID: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Public Servers").font(.title2.bold())
            Text("Place \(placeID)").foregroundStyle(.secondary)
            HStack {
                Picker("Players", selection: $sortOrder) {
                    Text("Fewest First").tag(SortOrder.fewest)
                    Text("Most First").tag(SortOrder.most)
                }
                .pickerStyle(.segmented)
                .accessibilityIdentifier("public-server-sort")
                Toggle("Hide full", isOn: $hideFull)
                    .accessibilityIdentifier("public-server-hide-full")
            }
            List(visibleServers, selection: $selected) { server in
                VStack(alignment: .leading) {
                    Text("\(server.playing) of \(server.maxPlayers) players")
                        .accessibilityIdentifier("public-server-population-\(server.id)")
                    Text("\(server.availableSlots) open · \(server.id.uuidString.lowercased())")
                        .accessibilityIdentifier("public-server-job-\(server.id)")
                        .foregroundStyle(.secondary)
                        .font(.caption.monospaced())
                }
                .tag(server.id)
                .contextMenu {
                    Button("Copy Job ID") { copy(server.id) }
                }
            }
            .overlay {
                if loading {
                    ProgressView("Loading servers")
                } else if let errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.secondary)
                        .padding()
                } else if visibleServers.isEmpty {
                    Text("No servers match on this page.").foregroundStyle(.secondary)
                }
            }
            .accessibilityIdentifier("public-server-list")
            .onChange(of: visibleServers.map(\.id)) { ids in
                if let selected, !ids.contains(selected) { self.selected = nil }
            }

            HStack {
                Button("Previous") {
                    if let cursor = page?.previousPageCursor { request = PageRequest(cursor: cursor) }
                }
                .disabled(loading || page?.previousPageCursor == nil)
                .accessibilityIdentifier("public-server-previous")
                Button("Next") {
                    if let cursor = page?.nextPageCursor { request = PageRequest(cursor: cursor) }
                }
                .disabled(loading || page?.nextPageCursor == nil)
                .accessibilityIdentifier("public-server-next")
                Button("Refresh") { request = PageRequest() }
                    .disabled(loading)
                    .accessibilityIdentifier("public-server-refresh")
                Spacer()
                Button("Select Least Populated") {
                    selected = visibleServers.min { $0.playing < $1.playing }?.id
                }
                .disabled(loading || visibleServers.isEmpty)
                .accessibilityIdentifier("public-server-least")
                Button("Shuffle Selection") {
                    let candidates = shufflePrefersLeast
                        ? visibleServers.filter { $0.playing == visibleServers.map(\.playing).min() }
                        : visibleServers
                    selected = candidates.randomElement()?.id
                }
                    .disabled(loading || visibleServers.isEmpty)
                    .accessibilityIdentifier("public-server-shuffle")
            }

            HStack {
                Button("Copy Job ID") {
                    if let selected { copy(selected) }
                }
                .disabled(selected == nil)
                .accessibilityIdentifier("public-server-copy")
                Button("Open Experience on Roblox") {
                    guard let destination = try? ExperienceDestination(input: placeID) else { return }
                    openURL(destination.url) { accepted in
                        DeveloperDiagnostics.shared.record(accepted ? .browserAccepted : .browserRejected)
                        if accepted { HandoffNotifications.postIfEnabled() }
                        handoff = accepted
                            ? "Experience link handed to your browser."
                            : "Could not open your browser."
                    }
                }
                Spacer()
                Button("Done") { dismiss() }.keyboardShortcut(.cancelAction)
                    .accessibilityIdentifier("public-server-done")
            }
            Text("Sorting and selection use this page. Pick a server on Roblox to join.")
                .foregroundStyle(.secondary)
                .font(.callout)
            if let handoff { Text(handoff).foregroundStyle(.secondary) }
        }
        .padding(20)
        .frame(minWidth: 620, minHeight: 430)
        .task(id: request) { await load(request) }
    }

    private enum SortOrder: Hashable { case fewest, most }

    private struct PageRequest: Equatable {
        var cursor: String?
        let id = UUID()
    }

    private var visibleServers: [PublicRobloxServer] {
        let servers = page?.data ?? []
        return servers.filter { !hideFull || $0.availableSlots > 0 }.sorted { first, second in
            if first.playing == second.playing { return first.id.uuidString < second.id.uuidString }
            return sortOrder == .fewest ? first.playing < second.playing : first.playing > second.playing
        }
    }

    @MainActor
    private func load(_ requestedPage: PageRequest) async {
        loading = true
        errorMessage = nil
        page = nil
        selected = nil
        do {
            let result = try await PublicRobloxServers.load(placeID: placeID, cursor: requestedPage.cursor)
            guard !Task.isCancelled, requestedPage == request else { return }
            page = result
        } catch {
            guard !Task.isCancelled, requestedPage == request else { return }
            errorMessage = (error as? PublicRobloxServers.Failure)?.errorDescription
                ?? "Public server information is unavailable."
        }
        loading = false
    }

    private func copy(_ id: UUID) {
        let clipboard = NSPasteboard.general
        clipboard.clearContents()
        let copied = clipboard.setString(id.uuidString.lowercased(), forType: .string)
        handoff = copied ? "Job ID copied." : "Could not copy the Job ID."
    }
}
