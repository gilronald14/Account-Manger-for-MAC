import AppKit
import Combine
import Foundation
import SwiftUI
import UniformTypeIdentifiers

struct DiagnosticsView: View {
    @State private var thermalState = ProcessInfo.processInfo.thermalState
    @State private var exportError: String?

    var body: some View {
        Form {
            LabeledContent("Build architecture", value: architecture)
            LabeledContent("macOS version", value: ProcessInfo.processInfo.operatingSystemVersionString)
            LabeledContent("Physical memory", value: physicalMemory)
            LabeledContent("System thermal state", value: thermalDescription)
            Button("Export Diagnostics") { exportDiagnostics() }
                .accessibilityLabel("Export Diagnostics")
                .accessibilityIdentifier("export-diagnostics")
            if let exportError {
                Text(exportError).foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .onReceive(NotificationCenter.default.publisher(for: ProcessInfo.thermalStateDidChangeNotification)
            .receive(on: RunLoop.main)) { _ in
                thermalState = ProcessInfo.processInfo.thermalState
            }
        .onAppear {
            thermalState = ProcessInfo.processInfo.thermalState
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
