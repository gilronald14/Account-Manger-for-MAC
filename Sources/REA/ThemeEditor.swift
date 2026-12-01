import AppKit
import REACore
import SwiftUI

extension ThemeConfiguration {
    static func stored(_ text: String) -> Self? { try? decode(Data(text.utf8)) }

    func color(_ hex: String) -> Color {
        guard let rgb = Self.rgb(hex) else { return .primary }
        return Color(.sRGB, red: rgb.0, green: rgb.1, blue: rgb.2, opacity: 1)
    }
}

struct ThemeEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State var draft: ThemeConfiguration
    @State private var error: String?
    let save: (ThemeConfiguration) throws -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Custom Profile Theme").font(.headline)
            Text("Customize profile rows. Other controls keep native macOS colors.")
                .foregroundStyle(.secondary)
            Form {
                TextField("Theme name", text: $draft.name)
                    .accessibilityIdentifier("theme-name")
                colorPicker("Background", hex: $draft.background)
                colorPicker("Text", hex: $draft.foreground)
                colorPicker("Accent", hex: $draft.accent)
                colorPicker("Selection", hex: $draft.selection)
                colorPicker("Border", hex: $draft.border)
                Stepper("Text size: \(draft.textSize)", value: $draft.textSize, in: 11...20)
                Toggle("Compact profile rows", isOn: $draft.compact)
                Toggle("Show panel headings", isOn: $draft.showHeaders)
            }
            HStack {
                Text("Selected profile preview")
                    .foregroundStyle(draft.color(draft.foreground))
                    .padding(10)
                    .background(draft.color(draft.selection))
                Spacer()
            }
            .padding(8)
            .background(draft.color(draft.background))
            .border(draft.color(draft.border))
            if let error { Text(error).foregroundStyle(.red).accessibilityIdentifier("theme-error") }
            HStack {
                Button("Cancel", role: .cancel) { dismiss() }.keyboardShortcut(.cancelAction)
                Spacer()
                Button("Save Theme") {
                    do { try draft.validate(); try save(draft); dismiss() }
                    catch { self.error = error.localizedDescription }
                }
                .keyboardShortcut(.defaultAction)
                .accessibilityIdentifier("save-theme")
            }
        }
        .padding(20)
        .frame(width: 460)
    }

    private func colorPicker(_ title: String, hex: Binding<String>) -> some View {
        ColorPicker(title, selection: Binding(
            get: { draft.color(hex.wrappedValue) },
            set: { value in
                guard let color = NSColor(value).usingColorSpace(.sRGB) else { return }
                hex.wrappedValue = String(format: "#%02X%02X%02X",
                    Int((color.redComponent * 255).rounded()),
                    Int((color.greenComponent * 255).rounded()),
                    Int((color.blueComponent * 255).rounded()))
            }
        ), supportsOpacity: false)
    }
}
