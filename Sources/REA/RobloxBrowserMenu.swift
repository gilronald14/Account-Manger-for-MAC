import SwiftUI
import REACore

struct RobloxBrowserMenu: View {
    @Environment(\.openURL) private var openURL
    let selectedAccount: Account?
    let reportHandoff: (String) -> Void

    var body: some View {
        Menu("Open Roblox") {
            item("Sign In", .signIn)
            item("Open Account Switcher", .accountSwitcher)
            item("Account Settings", .accountSettings)
            if let selectedAccount {
                item("Find Selected Username on Roblox", .playerSearch(selectedAccount))
            }
            Divider()
            item("Browse Experiences", .experienceCharts)
            Menu("Help") {
                item("Account Switching", .accountSwitcherHelp)
                item("Quick Login", .quickLoginHelp)
                item("Account Security", .accountSecurityHelp)
            }
        }
    }

    private func item(_ label: String, _ destination: RobloxBrowserDestination) -> some View {
        Button(label) {
            openURL(destination.url) { accepted in
                reportHandoff(accepted
                    ? "Roblox link handed to your browser."
                    : "Could not open your browser.")
            }
        }
    }
}
