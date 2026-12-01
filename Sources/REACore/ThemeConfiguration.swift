import Foundation

public struct ThemeConfiguration: Codable, Equatable, Sendable {
    public var version = 1
    public var name = "Custom"
    public var background = "#F5F5F7"
    public var foreground = "#1D1D1F"
    public var accent = "#005BBB"
    public var selection = "#93ACCC"
    public var border = "#707070"
    public var textSize = 13
    public var compact = false
    public var showHeaders = true

    public init() {}

    public func validate() throws {
        guard version == 1, !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              name.count <= 40, !name.unicodeScalars.contains(where: { CharacterSet.controlCharacters.contains($0) }),
              (11...20).contains(textSize),
              [background, foreground, accent, selection, border].allSatisfy({ Self.rgb($0) != nil }),
              Self.contrast(foreground, background) >= 4.5,
              Self.contrast(foreground, selection) >= 4.5,
              Self.contrast(selection, background) >= 1.5,
              Self.contrast(accent, background) >= 3,
              Self.contrast(border, background) >= 3 else {
            throw ThemeError.invalid
        }
    }

    public func encoded() throws -> Data {
        try validate()
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(self)
    }

    public static func decode(_ data: Data) throws -> Self {
        guard data.count <= 16_384 else { throw ThemeError.invalid }
        let theme = try JSONDecoder().decode(Self.self, from: data)
        try theme.validate()
        return theme
    }

    public static func rgb(_ hex: String) -> (Double, Double, Double)? {
        guard hex.count == 7, hex.first == "#",
              hex.dropFirst().utf8.allSatisfy({ (48...57).contains($0) || (65...70).contains($0) || (97...102).contains($0) }),
              let value = UInt32(hex.dropFirst(), radix: 16) else { return nil }
        return (Double((value >> 16) & 255) / 255,
                Double((value >> 8) & 255) / 255, Double(value & 255) / 255)
    }

    public static func contrast(_ first: String, _ second: String) -> Double {
        guard let a = rgb(first), let b = rgb(second) else { return 0 }
        func luminance(_ rgb: (Double, Double, Double)) -> Double {
            func linear(_ c: Double) -> Double {
                c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
            }
            return 0.2126 * linear(rgb.0) + 0.7152 * linear(rgb.1) + 0.0722 * linear(rgb.2)
        }
        let x = luminance(a), y = luminance(b)
        return (max(x, y) + 0.05) / (min(x, y) + 0.05)
    }
}

public enum ThemeError: LocalizedError {
    case invalid
    public var errorDescription: String? {
        "Use a version 1 theme, a name up to 40 characters, font size 11–20, and opaque colors with readable contrast. Text needs 4.5:1 contrast against both backgrounds; selection needs 1.5:1 and accent and border need 3:1 against the background."
    }
}
