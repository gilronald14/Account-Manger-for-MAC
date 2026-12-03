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
                if let id = selectedAccount.publicUserID,
                   let profile = try? PublicProfileDestination(input: id) {
                    item("Open Saved Public Profile", profile.url)
                }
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
        item(label, destination.url)
    }

    private func item(_ label: String, _ destination: URL) -> some View {
        Button(label) {
            openURL(destination) { accepted in
                reportHandoff(accepted
                    ? "Roblox link handed to your browser."
                    : "Could not open your browser.")
            }
        }
    }
}
