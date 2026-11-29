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

struct PreferencesView: View {
    @AppStorage("hideUsernames") private var hideUsernames = false
    @AppStorage("manualAccountOrder") private var manualAccountOrder = false
    @AppStorage("appearance") private var appearance = AppAppearance.system
    @AppStorage("recentLimit") private var recentLimit = 10
    @State private var confirmReset = false

    var body: some View {
        TabView {
            Form {
                Toggle("Hide usernames", isOn: $hideUsernames)
                Stepper("Recently opened limit: \(recentLimit)", value: $recentLimit, in: 1...10)
                LabeledContent("Multi Roblox", value: "Unavailable")
                Link("Browse REA Builds", destination: URL(string:
                    "https://github.com/gilronald14/Account-Manger-for-MAC/actions/workflows/mac.yml"
                )!)
                Button("Reset Preferences") { confirmReset = true }
            }
            .formStyle(.grouped)
            .tabItem { Label("General", systemImage: "gearshape") }

            Form {
                Picker("Appearance", selection: $appearance) {
                    ForEach(AppAppearance.allCases) { choice in
                        Text(choice.rawValue).tag(choice)
                    }
                }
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
        .frame(width: 450, height: 280)
        .preferredColorScheme(appearance.colorScheme)
        .confirmationDialog("Reset appearance and organizer preferences?", isPresented: $confirmReset) {
            Button("Reset Preferences", role: .destructive) {
                hideUsernames = false
                manualAccountOrder = false
                appearance = .system
                recentLimit = 10
            }
        }
    }
}
