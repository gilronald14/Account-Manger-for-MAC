import SwiftUI
import REACore

@main
struct REAApp: App {
    var body: some Scene {
        Window("REA Account Manager", id: "organizer") {
            OrganizerView()
        }
        .defaultSize(width: 720, height: 500)
    }
}

private struct OrganizerView: View {
    @Environment(\.openURL) private var openURL
    @State private var organizer: Organizer?
    @State private var editor: Editor?
    @State private var error: String?
    private let store = KeychainStore()

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("REA Account Manager").font(.title.bold())
            Text("Switch or sign in on Roblox. Confirm the active account before selecting Play.")
                .foregroundStyle(.secondary)
            HStack {
                Link("Open Roblox", destination: URL(string: "https://www.roblox.com/")!)
                Link("Sign in on Roblox", destination: URL(string: "https://www.roblox.com/login")!)
                Link("Account Switcher Help", destination: URL(string:
                    "https://en.help.roblox.com/hc/en-us/articles/21037888001044-Account-Switching"
                )!)
            }
            if let organizer {
                List {
                    Section("Accounts") {
                        ForEach(organizer.accounts) { account in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(account.label.isEmpty ? account.username : account.label)
                                    if !account.label.isEmpty {
                                        Text("@\(account.username)").foregroundStyle(.secondary)
                                    }
                                }
                                Spacer()
                                Button("Edit") { editor = Editor(account) }
                                Button("Remove", role: .destructive) {
                                    change { $0.removeAccount(account.id) }
                                }
                            }
                            .buttonStyle(.borderless)
                        }
                        Button("Add Account") { editor = Editor(.account) }
                    }
                    Section("Experiences") {
                        ForEach(organizer.experiences) { experience in
                            HStack {
                                Text(experience.name)
                                Spacer()
                                if let url = experience.url {
                                    Button("Open on Roblox") { openURL(url) }
                                }
                                Button("Remove", role: .destructive) {
                                    change { $0.removeExperience(experience.id) }
                                }
                            }
                            .buttonStyle(.borderless)
                        }
                        Button("Add Experience") { editor = Editor(.experience) }
                    }
                }
                .listStyle(.inset)
            } else {
                Button("Retry Keychain") { load() }
                Spacer()
            }
        }
        .padding(24)
        .frame(minWidth: 580, minHeight: 360)
        .task { if organizer == nil { load() } }
        .sheet(item: $editor) { entry in
            EntryForm(entry: entry) { first, second in
                try persist { data in
                    switch entry.kind {
                    case .account:
                        try data.save(Account(id: entry.accountID ?? UUID(), username: first, label: second))
                    case .experience:
                        try data.add(Experience(placeID: first, name: second))
                    }
                }
            }
        }
        .alert("Organizer Error", isPresented: Binding(
            get: { error != nil }, set: { if !$0 { error = nil } }
        )) {
            Button("OK") { error = nil }
        } message: {
            Text(error ?? "")
        }
    }

    private func load() {
        do { organizer = try store.load() }
        catch { self.error = "Could not load the organizer from Keychain. \(error.localizedDescription)" }
    }

    private func change(_ update: (inout Organizer) throws -> Void) {
        do { try persist(update) }
        catch { self.error = error.localizedDescription }
    }

    private func persist(_ update: (inout Organizer) throws -> Void) throws {
        guard var draft = organizer else { throw CocoaError(.fileReadUnknown) }
        try update(&draft)
        try store.save(draft)
        organizer = draft
    }
}

private struct Editor: Identifiable {
    enum Kind { case account, experience }
    let id = UUID()
    let kind: Kind
    var accountID: UUID?
    var first = ""
    var second = ""

    init(_ kind: Kind) { self.kind = kind }

    init(_ account: Account) {
        kind = .account
        accountID = account.id
        first = account.username
        second = account.label
    }
}

private struct EntryForm: View {
    @Environment(\.dismiss) private var dismiss
    @State private var first: String
    @State private var second: String
    @State private var error: String?
    let entry: Editor
    let save: (String, String) throws -> Void

    init(entry: Editor, save: @escaping (String, String) throws -> Void) {
        self.entry = entry
        self.save = save
        _first = State(initialValue: entry.first)
        _second = State(initialValue: entry.second)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(entry.kind == .account ? "Account" : "Experience").font(.headline)
            TextField(entry.kind == .account ? "Roblox username" : "Place ID", text: $first)
            TextField(entry.kind == .account ? "Label (optional)" : "Experience name", text: $second)
            if let error { Text(error).foregroundStyle(.red) }
            HStack {
                Spacer()
                Button("Cancel", role: .cancel) { dismiss() }.keyboardShortcut(.cancelAction)
                Button("Save") {
                    do {
                        try save(first, second)
                        dismiss()
                    } catch {
                        self.error = error.localizedDescription
                    }
                }
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(24)
        .frame(width: 390)
    }
}
