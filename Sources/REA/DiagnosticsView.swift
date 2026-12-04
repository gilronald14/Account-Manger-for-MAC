import AppKit
import Combine
import Foundation
import SwiftUI
import UniformTypeIdentifiers
import REACore

struct DiagnosticsView: View {
    @AppStorage("developerDiagnostics") private var developerDiagnostics = false
    @AppStorage("verboseDiagnostics") private var verboseDiagnostics = false
    @AppStorage("disablePublicImages") private var disablePublicImages = false
    @ObservedObject private var diagnostics = DeveloperDiagnostics.shared
    @State private var thermalState = ProcessInfo.processInfo.thermalState
    @State private var exportError: String?
    @State private var apiStatus = "Not checked"
    @State private var checkingAPI = false
    @State private var apiTask: Task<Void, Never>?

    var body: some View {
        Form {
            Toggle("Enable developer diagnostics", isOn: $developerDiagnostics)
                .accessibilityIdentifier("settings-developer-diagnostics")
            Toggle("Verbose local event log", isOn: $verboseDiagnostics)
                .disabled(!developerDiagnostics)
                .accessibilityIdentifier("settings-verbose-diagnostics")
            Text("Off by default. Up to 50 fixed event labels and timestamps in memory only; no profiles, URLs, credentials or arbitrary errors.")
                .font(.caption).foregroundStyle(.secondary)
            if developerDiagnostics && verboseDiagnostics {
                ForEach(diagnostics.events.suffix(5)) { event in
                    HStack {
                        Text(event.time, style: .time)
                        Text(event.code.rawValue)
                    }.font(.caption)
                }
                Button("Clear Event Log") { diagnostics.clear() }
                    .accessibilityIdentifier("clear-event-log")
            }
            LabeledContent("Build architecture", value: architecture)
            LabeledContent("macOS version", value: ProcessInfo.processInfo.operatingSystemVersionString)
            LabeledContent("Physical memory", value: physicalMemory)
            LabeledContent("System thermal state", value: thermalDescription)
            Button("Export Diagnostics") { exportDiagnostics() }
                .accessibilityLabel("Export Diagnostics")
                .accessibilityIdentifier("export-diagnostics")
            Section("Integration availability") {
                LabeledContent("Authentication", value: "Official browser; no OAuth integration")
                LabeledContent("Public data", value: "Explicit public profile, avatar and server actions")
                LabeledContent("Test environment", value: testEnvironment)
                Button(checkingAPI ? "Checking Public Server API…" : "Check Public Server API") { checkPublicAPI() }
                    .disabled(checkingAPI)
                    .accessibilityIdentifier("check-public-api")
                Text(apiStatus).accessibilityIdentifier("public-api-status")
                Text("One explicit credential-free request for a fixed public experience. This does not check all Roblox services, sign-in or Player.")
                    .font(.caption).foregroundStyle(.secondary)
                Toggle("Disable public images", isOn: $disablePublicImages)
                Button("Clear Public Image Cache") {
                    NotificationCenter.default.post(name: .reaClearPublicImages, object: nil)
                }
                .accessibilityIdentifier("clear-public-images")
                Text("Clears current in-memory avatar previews. No persistent avatar or game-thumbnail cache is stored.")
                    .font(.caption).foregroundStyle(.secondary)
                LabeledContent("Local HTTP API", value: "Not exposed")
                LabeledContent("Multi Roblox", value: "Blocked; not delivered")
                Text("Availability describes implemented actions, not a live provider health check.")
                    .font(.caption).foregroundStyle(.secondary)
                Button("Open Application Support") { openApplicationSupport() }
                    .accessibilityIdentifier("open-application-support")
                Text("Primary organizer metadata stays in Keychain. This folder is for non-sensitive application files.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            if let exportError {
                Text(exportError).foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .onReceive(NotificationCenter.default.publisher(for: ProcessInfo.thermalStateDidChangeNotification)
            .receive(on: RunLoop.main)) { _ in
                thermalState = ProcessInfo.processInfo.thermalState
            }
        .onChange(of: developerDiagnostics) { enabled in
            if !enabled { verboseDiagnostics = false; diagnostics.clear() }
        }
        .onChange(of: verboseDiagnostics) { enabled in
            if !enabled { diagnostics.clear() }
        }
        .onDisappear {
            apiTask?.cancel(); apiTask = nil
            if checkingAPI { checkingAPI = false; apiStatus = "Check cancelled" }
        }
        .onAppear {
            thermalState = ProcessInfo.processInfo.thermalState
        }
    }

    private func checkPublicAPI() {
        guard !checkingAPI else { return }
        checkingAPI = true
        apiStatus = "Checking…"
        apiTask = Task {
            do {
                _ = try await PublicRobloxServers.load(placeID: "1818")
                guard !Task.isCancelled else { return }
                apiStatus = "Public server request succeeded."
            } catch {
                guard !Task.isCancelled else { return }
                apiStatus = "Public server request failed or is unavailable."
            }
            checkingAPI = false
        }
    }

    private var testEnvironment: String {
        #if DEBUG
        return "Debug build; not physical hardware acceptance"
        #else
        return "Packaged build; hardware acceptance not inferred"
        #endif
    }

    private func openApplicationSupport() {
        do {
            let root = try FileManager.default.url(for: .applicationSupportDirectory,
                                                   in: .userDomainMask, appropriateFor: nil, create: true)
            let folder = root.appendingPathComponent("REA Account Manager", isDirectory: true)
            if FileManager.default.fileExists(atPath: folder.path) {
                let values = try folder.resourceValues(forKeys: [.isDirectoryKey, .isSymbolicLinkKey])
                guard values.isDirectory == true, values.isSymbolicLink != true else {
                    throw CocoaError(.fileWriteNoPermission)
                }
            } else {
                try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: false,
                    attributes: [.posixPermissions: 0o700])
            }
            guard NSWorkspace.shared.open(folder) else { throw CocoaError(.fileReadUnknown) }
            exportError = nil
        } catch {
            exportError = "Could not open the application support folder."
        }
    }

    private func exportDiagnostics() {
        let report = [
            "appVersion": Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "Development",
            "buildArchitecture": architecture,
            "macOSVersion": ProcessInfo.processInfo.operatingSystemVersionString,
            "installedMemoryBytes": String(ProcessInfo.processInfo.physicalMemory),
            "thermalState": thermalDescription,
        ]
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.json]
        panel.nameFieldStringValue = "REA Diagnostics.json"
        exportError = nil
        panel.begin { response in
            guard response == .OK, let url = panel.url else { return }
            do {
                let encoder = JSONEncoder()
                encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
                try encoder.encode(report).write(to: url, options: .atomic)
            } catch {
                exportError = "Could not save the diagnostics report."
            }
        }
    }

    private var architecture: String {
        #if arch(arm64)
        return "ARM64"
        #elseif arch(x86_64)
        return "x86-64"
        #else
        return "Unknown"
        #endif
    }

    private var physicalMemory: String {
        let gibibytes = Double(ProcessInfo.processInfo.physicalMemory) / 1_073_741_824
        return "\(gibibytes.formatted(.number.precision(.fractionLength(0...1)))) GiB"
    }

    private var thermalDescription: String {
        switch thermalState {
        case .nominal: return "Nominal"
        case .fair: return "Fair"
        case .serious: return "Serious"
        case .critical: return "Critical"
        @unknown default: return "Unknown"
        }
    }
}
