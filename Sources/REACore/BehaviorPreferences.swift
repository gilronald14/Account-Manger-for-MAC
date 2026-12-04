import Foundation

public enum RegionFormat: String, CaseIterable, Identifiable {
    case system = "System", unitedStates = "United States", unitedKingdom = "United Kingdom", philippines = "Philippines"
    public var id: Self { self }
    public var locale: Locale {
        switch self {
        case .system: return .current
        case .unitedStates: return Locale(identifier: "en_US")
        case .unitedKingdom: return Locale(identifier: "en_GB")
        case .philippines: return Locale(identifier: "en_PH")
        }
    }
    public func date(_ date: Date, timeZone: TimeZone = .current) -> String {
        date.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened, locale: locale, timeZone: timeZone))
    }
}

public enum LocalProfileAge {
    public static func days(lastHandoff: Date?, createdAt: Date?, now: Date = Date()) -> Int? {
        guard let reference = lastHandoff ?? createdAt,
              reference.timeIntervalSince1970.isFinite, now.timeIntervalSince1970.isFinite,
              reference <= now else { return nil }
        let days = now.timeIntervalSince(reference) / 86_400
        guard days < Double(Int.max) else { return nil }
        return Int(days)
    }
}
