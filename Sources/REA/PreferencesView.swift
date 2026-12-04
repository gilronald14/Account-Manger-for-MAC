import SwiftUI
import ServiceManagement
import REACore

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
    @AppStorage("showAccountColumns") private var showAccountColumns = false
    @AppStorage("columnUsername") private var columnUsername = true
    @AppStorage("columnGroup") private var columnGroup = true
    @AppStorage("columnDescription") private var columnDescription = false
    @AppStorage("columnHandoff") private var columnHandoff = false
    @AppStorage("columnPublicID") private var columnPublicID = false
    @AppStorage("accent") private var accent = AppAccent.system
    @AppStorage("compactProfiles") private var compactProfiles = false
    @AppStorage("profileTextSize") private var profileTextSize = 13
    @AppStorage("showProfileNotes") private var showProfileNotes = true
    @AppStorage("hideUsernames") private var hideUsernames = false
    @AppStorage("sortByRecentHandoff") private var sortByRecentHandoff = false
    @AppStorage("manualAccountOrder") private var manualAccountOrder = false
    @AppStorage("appearance") private var appearance = AppAppearance.system
    @AppStorage("recentLimit") private var recentLimit = 10
    @AppStorage("themeJSON") private var themeJSON = ""
    @AppStorage("showPanelHeaders") private var showPanelHeaders = true
    @State private var resetError: String?
    @State private var confirmReset = false
    @State private var editTheme = false
    @State private var importTheme = false
    @State private var exportTheme = false
    @State private var themeDocument: BackupDocument?
    @State private var themeError: String?
    @State private var readingTheme = false

    private var currentTheme: ThemeConfiguration {
        var value = ThemeConfiguration.stored(themeJSON) ?? ThemeConfiguration()
        value.textSize = profileTextSize
        value.compact = compactProfiles
        value.showHeaders = showPanelHeaders
        return value
    }

    private func resetAppearance() {
        appearance = .system
        accent = .system
        themeJSON = ""
        showPanelHeaders = true
        compactProfiles = false
        profileTextSize = 13
        showProfileNotes = true
    }

    private func applyTheme(_ theme: ThemeConfiguration) throws {
        let data = try theme.encoded()
        themeJSON = String(decoding: data, as: UTF8.self)
        profileTextSize = theme.textSize
        compactProfiles = theme.compact
        showPanelHeaders = theme.showHeaders
    }

    var body: some View {
        TabView {
            Form {
                Toggle("Hide usernames", isOn: $hideUsernames)
                    .accessibilityIdentifier("settings-hide-usernames")
                Toggle("Account columns", isOn: $showAccountColumns)
                    .accessibilityIdentifier("settings-account-columns")
                    .help("Resize column headers and choose fields in View → Visible Account Columns.")
                Stepper("Recently opened limit: \(recentLimit)", value: $recentLimit, in: 1...10)
                LabeledContent("Multi Roblox", value: "Unavailable")
                Link("Browse REA Builds", destination: URL(string:
                    "https://github.com/gilronald14/Account-Manger-for-MAC/actions/workflows/mac.yml"
                )!)
                .accessibilityIdentifier("browse-rea-builds")
                ReleaseUpdateView()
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
                .accessibilityIdentifier("appearance-picker")
                Picker("Accent", selection: $accent) {
                    ForEach(AppAccent.allCases) { choice in
                        Text(choice.rawValue).tag(choice)
                    }
                }
                .accessibilityIdentifier("accent-picker")
                Stepper("Profile text size: \(profileTextSize)", value: $profileTextSize, in: 11...20)
                Toggle("Compact profile rows", isOn: $compactProfiles)
                    .accessibilityIdentifier("compact-profiles")
                Toggle("Show profile notes", isOn: $showProfileNotes)
                    .accessibilityIdentifier("show-profile-notes")
                Toggle("Show panel headings", isOn: $showPanelHeaders)
                HStack {
                    Button("Customize Theme…") { editTheme = true }
                        .help("Saving replaces the current custom profile palette.")
                        .accessibilityIdentifier("customize-theme")
                    Button("Use Native Colors") { themeJSON = "" }
                        .accessibilityIdentifier("theme-native")
                        .disabled(themeJSON.isEmpty)
                }
                Button("Reset Appearance") { resetAppearance() }
                    .accessibilityIdentifier("reset-appearance")
                Text("Profile palette: \(ThemeConfiguration.stored(themeJSON)?.name ?? "Native")")
                    .accessibilityIdentifier("active-theme-name")
                HStack {
                    Button("Import Theme…") { importTheme = true }
                        .accessibilityIdentifier("theme-import")
                        .disabled(readingTheme)
                    Button("Export Theme…") {
                        do { themeDocument = BackupDocument(data: try currentTheme.encoded()); exportTheme = true }
                        catch { themeError = error.localizedDescription }
                    }
                    .accessibilityIdentifier("theme-export")
                }
            }
            .formStyle(.grouped)
            .tabItem { Label("Appearance", systemImage: "paintbrush") }

            Form {
                LabeledContent("Version", value: Bundle.main.object(forInfoDictionaryKey:
                    "CFBundleShortVersionString") as? String ?? "Development")

                LabeledContent("Profile storage", value: "Local Keychain")
                LabeledContent("Authentication", value: "Roblox website")
                Section("Sign-in guidance") {
                    Text("Use Safari AutoFill or your macOS password manager on the official Roblox website. On macOS13–14, saved passwords are in System Settings or Safari; newer macOS versions offer the Passwords app. REA never reads them.")
                    Link("Apple Password Manager Help", destination: URL(string: "https://support.apple.com/105115")!)
                }
                Section("Roblox graphics") {
                    Text("While playing, press Esc and open Settings. Choose Automatic graphics, or Manual and adjust the quality slider. If Maximum Frame Rate is available, use that in-client control; options vary by client and device.")
                    Link("Official Graphics Help", destination: URL(string: "https://en.help.roblox.com/hc/en-us/articles/203314310-Graphics-Quality")!)
                }
            }
            .formStyle(.grouped)
            .tabItem { Label("About", systemImage: "info.circle") }

            DiagnosticsView()
                .tabItem { Label("Diagnostics", systemImage: "waveform.path.ecg") }
            BehaviorSettingsView()
                .tabItem { Label("Behavior", systemImage: "switch.2") }
        }
        .padding(12)
        .frame(width: 520, height: 560)
        .preferredColorScheme(appearance.colorScheme)
        .tint(accent.color)
        .sheet(isPresented: $editTheme) {
            ThemeEditor(draft: currentTheme, save: applyTheme)
        }
        .fileImporter(isPresented: $importTheme, allowedContentTypes: [.json]) { result in
            guard case let .success(url) = result else { return }
            readingTheme = true
            Task {
                defer { readingTheme = false }
                do {
                    let data = try await Task.detached(priority: .userInitiated) {
                        try BackupDocument.read(url)
                    }.value
                    try applyTheme(ThemeConfiguration.decode(data))
                } catch { themeError = "Could not import this theme. " + error.localizedDescription }
            }
        }
        .fileExporter(isPresented: $exportTheme, document: themeDocument,
                      contentType: .json, defaultFilename: "REA Theme") { result in
            themeDocument = nil
            if case let .failure(error) = result { themeError = error.localizedDescription }
        }
        .alert("Theme", isPresented: Binding(
            get: { themeError != nil }, set: { if !$0 { themeError = nil } }
        )) {
            Button("OK") { themeError = nil }
                .keyboardShortcut(.defaultAction)
                .accessibilityIdentifier("theme-error-ok")
        } message: { Text(themeError ?? "") }
        .alert("Reset Preferences", isPresented: Binding(
            get: { resetError != nil }, set: { if !$0 { resetError = nil } }
        )) {
            Button("OK") { resetError = nil }
        } message: { Text(resetError ?? "") }
        .confirmationDialog("Reset appearance and organizer preferences?", isPresented: $confirmReset) {
            Button("Reset Preferences", role: .destructive) {
                do {
                    if [SMAppService.Status.enabled, .requiresApproval].contains(SMAppService.mainApp.status) {
                        try SMAppService.mainApp.unregister()
                    }
                } catch {
                    resetError = "Could not disable launch at login. Preferences were not reset. Check macOS Login Items."
                    return
                }
                HandoffNotifications.disable()
                UserDefaults.standard.set(false, forKey: "developerDiagnostics")
                UserDefaults.standard.set(false, forKey: "verboseDiagnostics")
                DeveloperDiagnostics.shared.clear()
                NotificationCenter.default.post(name: .reaClearPublicImages, object: nil)
                UserDefaults.standard.set(false, forKey: "disablePublicImages")
                UserDefaults.standard.set(10, forKey: "accountControlRefreshSeconds")
                UserDefaults.standard.set(false, forKey: "accountControlStatusUpdates")
                UserDefaults.standard.set(false, forKey: "showLocalAge")
                UserDefaults.standard.set(false, forKey: "shufflePrefersLeast")
                UserDefaults.standard.set(RegionFormat.system.rawValue, forKey: "regionFormat")
                hideUsernames = false
                showAccountColumns = false
                columnUsername = true
                columnGroup = true
                columnDescription = false
                columnHandoff = false
                columnPublicID = false
                manualAccountOrder = false
                sortByRecentHandoff = false
                resetAppearance()
                recentLimit = 10
            }
            .accessibilityIdentifier("confirm-reset-preferences")
        }
    }
}
