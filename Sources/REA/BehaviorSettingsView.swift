import AppKit
import ServiceManagement
import SwiftUI
import UserNotifications
import REACore

@MainActor
enum HandoffNotifications {
    static let preference = "notifyBrowserHandoff"

    static func postIfEnabled() {
        guard UserDefaults.standard.bool(forKey: preference) else { return }
        Task {
            let center = UNUserNotificationCenter.current()
            let settings = await center.notificationSettings()
            guard UserDefaults.standard.bool(forKey: preference),
                  settings.authorizationStatus == .authorized else { return }
            let content = UNMutableNotificationContent()
            content.title = "REA Account Manager"
            content.body = "An experience link was handed to your browser. Player sign-in and joining are not verified."
            let request = UNNotificationRequest(identifier: "rea-browser-handoff", content: content, trigger: nil)
            try? await center.add(request)
        }
    }

    static func disable() {
        UserDefaults.standard.set(false, forKey: preference)
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["rea-browser-handoff"])
        center.removeDeliveredNotifications(withIdentifiers: ["rea-browser-handoff"])
    }
}

@MainActor
struct BehaviorSettingsView: View {
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("disablePublicImages") private var disablePublicImages = false
    @AppStorage("regionFormat") private var regionFormat = RegionFormat.system
    @AppStorage("showLocalAge") private var showLocalAge = false
    @AppStorage("shufflePrefersLeast") private var shufflePrefersLeast = false
    @AppStorage("notifyBrowserHandoff") private var notifyBrowserHandoff = false
    @State private var loginStatus = SMAppService.mainApp.status
    @State private var notificationStatus = "Not checked"
    @State private var message: String?
    @State private var requesting = false
    @State private var notificationTask: Task<Void, Never>?

    var body: some View {
        Form {
            Section("Startup") {
                Button(loginStatus == .notFound ? "Launch at Login Unavailable" : (loginStatus == .notRegistered ? "Enable Launch at Login" : "Disable Launch at Login")) {
                    do {
                        if SMAppService.mainApp.status == .notRegistered {
                            try SMAppService.mainApp.register()
                        } else {
                            try SMAppService.mainApp.unregister()
                        }
                        message = nil
                    } catch { message = "Could not change launch at login. Check macOS Login Items." }
                    refreshLogin()
                }
                .accessibilityIdentifier("settings-launch-login")
                .disabled(loginStatus == .notFound)
                LabeledContent("Login item", value: loginDescription)
                if loginStatus == .requiresApproval {
                    Button("Open Login Items") { SMAppService.openSystemSettingsLoginItems() }
                }
            }
            Section("Presentation") {
                Picker("Date region", selection: $regionFormat) {
                    ForEach(RegionFormat.allCases) { Text($0.rawValue).tag($0) }
                }
                .accessibilityIdentifier("settings-region")
                Toggle("Disable public images", isOn: $disablePublicImages)
                    .accessibilityIdentifier("settings-disable-images")
                Toggle("Show local profile inactivity", isOn: $showLocalAge)
                    .accessibilityIdentifier("settings-local-age")
                Text("Inactivity uses the last browser handoff, or local creation date. It does not check credentials or gameplay.")
                    .font(.caption).foregroundStyle(.secondary)
                Toggle("Shuffle prefers least populated", isOn: $shufflePrefersLeast)
                    .accessibilityIdentifier("settings-shuffle-least")
                Text("Uses only the displayed public-server page. Selection does not join a server.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Section("Notifications") {
                Toggle("Notify after browser handoff", isOn: Binding(
                    get: { notifyBrowserHandoff },
                    set: { enabled in
                        if enabled { requestNotifications() }
                        else { HandoffNotifications.disable() }
                    }
                ))
                .disabled(requesting)
                .accessibilityIdentifier("settings-notifications")
                LabeledContent("macOS permission", value: notificationStatus)
                Text("Optional generic notifications contain no profile names, IDs or destination links. Turning off leaves macOS permission unchanged.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            if let message { Text(message).foregroundStyle(.secondary) }
        }
        .formStyle(.grouped)
        .onAppear { refreshLogin(); refreshNotifications() }
        .onDisappear { notificationTask?.cancel(); notificationTask = nil }
        .onChange(of: scenePhase) { phase in
            if phase == .active { refreshLogin(); refreshNotifications() }
        }
    }

    private var loginDescription: String {
        switch loginStatus {
        case .enabled: return "Enabled"
        case .requiresApproval: return "Needs approval in System Settings"
        case .notRegistered: return "Off"
        case .notFound: return "Unavailable for this installation"
        @unknown default: return "Unknown"
        }
    }

    private func refreshLogin() { loginStatus = SMAppService.mainApp.status }

    private func refreshNotifications() {
        Task {
            let settings = await UNUserNotificationCenter.current().notificationSettings()
            switch settings.authorizationStatus {
            case .notDetermined: notificationStatus = "Not requested"
            case .denied: notificationStatus = "Denied in System Settings"
            case .authorized: notificationStatus = "Allowed"
            case .provisional: notificationStatus = "Provisional"
            case .ephemeral: notificationStatus = "Temporary"
            @unknown default: notificationStatus = "Unknown"
            }
        }
    }

    private func requestNotifications() {
        requesting = true
        notificationTask = Task {
            defer { requesting = false; refreshNotifications() }
            do {
                let allowed = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert])
                guard !Task.isCancelled else { return }
                notifyBrowserHandoff = allowed
                message = allowed ? nil : "Notifications are off. You can change permission in System Settings."
            } catch {
                guard !Task.isCancelled else { return }
                notifyBrowserHandoff = false
                message = "Could not request notification permission."
            }
        }
    }
}
