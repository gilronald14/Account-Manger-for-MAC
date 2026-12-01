import SwiftUI

enum AppAppearance: String, CaseIterable, Identifiable {
    case system = "System"
    case light = "Light"
    case dark = "Dark"

    var id: Self { self }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

enum AppAccent: String, CaseIterable, Identifiable {
    case system = "System", blue = "Blue", teal = "Teal", purple = "Purple", orange = "Orange"

    var id: Self { self }

    var color: Color? {
        switch self {
        case .system: return nil
        case .blue: return .blue
        case .teal: return .teal
        case .purple: return .purple
        case .orange: return .orange
        }
    }
}

struct PreferencesView: View {
    @AppStorage("accent") private var accent = AppAccent.system
    @AppStorage("compactProfiles") private var compactProfiles = false
    @AppStorage("profileTextSize") private var profileTextSize = 13
    @AppStorage("showProfileNotes") private var showProfileNotes = true
    @AppStorage("hideUsernames") private var hideUsernames = false
    @AppStorage("sortByRecentHandoff") private var sortByRecentHandoff = false
    @AppStorage("manualAccountOrder") private var manualAccountOrder = false
    @AppStorage("appearance") private var appearance = AppAppearance.system
    @AppStorage("recentLimit") private var recentLimit = 10
    @State private var confirmReset = false

    var body: some View {
        TabView {
            Form {
                Toggle("Hide usernames", isOn: $hideUsernames)
                    .accessibilityIdentifier("settings-hide-usernames")
                Stepper("Recently opened limit: \(recentLimit)", value: $recentLimit, in: 1...10)
                LabeledContent("Multi Roblox", value: "Unavailable")
                Link("Browse REA Builds", destination: URL(string:
                    "https://github.com/gilronald14/Account-Manger-for-MAC/actions/workflows/mac.yml"
                )!)
                Button("Reset Preferences") { confirmReset = true }
                    .accessibilityIdentifier("settings-reset-preferences")
            }
            .formStyle(.grouped)
            .tabItem { Label("General", systemImage: "gearshape") }

            Form {
                Picker("Appearance", selection: $appearance) {
                    ForEach(AppAppearance.allCases) { choice in
                        Text(choice.rawValue).tag(choice)
                    }
                }
                Picker("Accent", selection: $accent) {
                    ForEach(AppAccent.allCases) { choice in
                        Text(choice.rawValue).tag(choice)
                    }
                }
                Stepper("Profile text size: \(profileTextSize)", value: $profileTextSize, in: 11...20)
                Toggle("Compact profile rows", isOn: $compactProfiles)
                Toggle("Show profile notes", isOn: $showProfileNotes)
            }
            .formStyle(.grouped)
            .tabItem { Label("Appearance", systemImage: "paintbrush") }

            Form {
                LabeledContent("Version", value: Bundle.main.object(forInfoDictionaryKey:
                    "CFBundleShortVersionString") as? String ?? "Development")

                LabeledContent("Profile storage", value: "Local Keychain")
                LabeledContent("Authentication", value: "Roblox website")
            }
            .formStyle(.grouped)
            .tabItem { Label("About", systemImage: "info.circle") }

            DiagnosticsView()
                .tabItem { Label("Diagnostics", systemImage: "waveform.path.ecg") }
        }
        .padding(12)
        .frame(width: 480, height: 350)
        .preferredColorScheme(appearance.colorScheme)
        .tint(accent.color)
        .confirmationDialog("Reset appearance and organizer preferences?", isPresented: $confirmReset) {
            Button("Reset Preferences", role: .destructive) {
                hideUsernames = false
                manualAccountOrder = false
                sortByRecentHandoff = false
                appearance = .system
                recentLimit = 10
                accent = .system
                compactProfiles = false
                profileTextSize = 13
                showProfileNotes = true
            }
            .accessibilityIdentifier("confirm-reset-preferences")
        }
    }
}
