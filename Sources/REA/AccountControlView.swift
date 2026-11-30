import AppKit
import SwiftUI
import REACore

@MainActor
struct AccountControlView: View {
    var profileLabel: String? = nil
    var destinationLabel: String? = nil
    var handoffStatus: String? = nil

    @Environment(\.dismiss) private var dismiss
    @AppStorage("accountControlRefreshSeconds") private var refreshSeconds = 10
    @AppStorage("accountControlStatusUpdates") private var showStatusUpdates = false
    @StateObject private var monitor = PlayerMonitor()
    @State private var actionMessage: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Form {
                Section("Selected profile") {
                    LabeledContent("Profile", value: profileLabel ?? "None selected")
                    LabeledContent("Saved experience", value: destinationLabel ?? "None selected")
                    LabeledContent("Roblox session", value: "Check in Roblox")
                    LabeledContent("Browser handoff", value: handoffStatus ?? "No handoff reported")
                }

                Section("Roblox Player") {
                    LabeledContent("Observation", value: playerStatus)
                    if monitor.unverifiedCount > 0 {
                        Text("One or more candidates could not be verified.")
                            .foregroundStyle(.secondary)
                    }
                    if monitor.observation.players.count > 1 {
                        Text("More than one Player process is visible. Process counts do not identify signed-in accounts.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(monitor.observation.players) { player in
                        LabeledContent("Process \(player.processID)") {
                            Button("Bring Forward") {
                                actionMessage = monitor.activate(player)
                                    ? "macOS accepted the activation request."
                                    : "macOS could not activate this Player."
                            }
                            .disabled(player.launchDate == nil)
                        }
                    }
                    if let actionMessage {
                        Text(actionMessage)
                            .foregroundStyle(.secondary)
                    }
                    Text("To reconnect, return to the Roblox website, confirm the active account and select Play.")
                        .foregroundStyle(.secondary)
                }

                Section("System resources") {
                    LabeledContent("Memory pressure", value: monitor.memoryPressure)
                    LabeledContent("Thermal state", value: thermalLabel)
                    Text("For individual Player CPU and memory use, open Activity Monitor.")
                        .foregroundStyle(.secondary)
                }

                Section("Observation settings") {
                    Picker("Refresh interval", selection: $refreshSeconds) {
                        Text("Every 5 seconds").tag(5)
                        Text("Every 10 seconds").tag(10)
                        Text("Every 30 seconds").tag(30)
                    }
                    Toggle("Show latest observation", isOn: $showStatusUpdates)
                    if showStatusUpdates, let latest = monitor.observation.events.first {
                        Text(eventLabel(latest))
                    }
                }

                Section("Recent observations") {
                    if monitor.observation.events.isEmpty {
                        Text("No Player changes observed while Account Control is open.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(monitor.observation.events) { event in
                        LabeledContent(eventLabel(event), value: event.time.formatted(date: .omitted, time: .standard))
                    }
                }
            }
            .formStyle(.grouped)

            HStack {
                Spacer()
                Button("Done") { dismiss() }
                    .keyboardShortcut(.defaultAction)
            }
            .padding()
        }
        .frame(idealWidth: 570, idealHeight: 610)
        .task(id: refreshSeconds) {
            let interval = [5, 10, 30].contains(refreshSeconds) ? refreshSeconds : 10
            while !Task.isCancelled {
                await monitor.refresh()
                try? await Task.sleep(for: .seconds(interval))
            }
        }
        .onAppear { monitor.startSystemObservation() }
        .onDisappear { monitor.stopSystemObservation() }
        .onReceive(NSWorkspace.shared.notificationCenter.publisher(for: NSWorkspace.didLaunchApplicationNotification)) { _ in
            Task { await monitor.refresh() }
        }
        .onReceive(NSWorkspace.shared.notificationCenter.publisher(for: NSWorkspace.didTerminateApplicationNotification)) { _ in
            Task { await monitor.refresh() }
        }
    }

    private var playerStatus: String {
        if !monitor.observation.hasSample { return "Checking" }
        let count = monitor.observation.players.count
        if count == 1 { return "One Player observed" }
        if count > 1 { return "\(count) Player processes observed" }
        return "No verified Player observed"
    }

    private var thermalLabel: String {
        switch monitor.thermalState {
        case .nominal: return "Nominal"
        case .fair: return "Fair"
        case .serious: return "Serious"
        case .critical: return "Critical"
        @unknown default: return "Unknown"
        }
    }

    private func eventLabel(_ event: PlayerObservation.Event) -> String {
        switch event.kind {
        case .appeared: return "Player \(event.processID) appeared"
        case .disappeared: return "Player \(event.processID) no longer observed"
        }
    }
}
