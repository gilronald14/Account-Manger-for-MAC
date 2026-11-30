import Foundation

public enum RobloxBrowserDestination: Equatable {
    case signIn
    case accountSwitcher
    case accountSwitcherHelp
    case accountSettings
    case accountSecurityHelp
    case quickLoginHelp
    case experienceCharts
    case playerSearch(Account)

    public var url: URL {
        switch self {
        case .signIn:
            return URL(string: "https://www.roblox.com/login")!
        case .accountSwitcher:
            return URL(string: "https://www.roblox.com/home")!
        case .accountSwitcherHelp:
            return URL(string: "https://en.help.roblox.com/hc/en-us/articles/21037888001044-Account-Switching")!
        case .accountSettings:
            return URL(string: "https://www.roblox.com/my/account")!
        case .accountSecurityHelp:
            return URL(string: "https://en.help.roblox.com/hc/en-us/articles/203313380-Keep-Your-Account-Safe")!
        case .quickLoginHelp:
            return URL(string: "https://en.help.roblox.com/hc/en-us/articles/360056582012-Quick-Login")!
        case .experienceCharts:
            return URL(string: "https://www.roblox.com/charts")!
        case let .playerSearch(account):
            var page = URLComponents()
            page.scheme = "https"
            page.host = "www.roblox.com"
            page.path = "/search/users"
            page.queryItems = [URLQueryItem(name: "keyword", value: account.username)]
            return page.url!
        }
    }
}
