import SwiftUI
import UniformTypeIdentifiers
import REACore

@main
struct REAApp: App {
    @AppStorage("appearance") private var appearance = AppAppearance.system
    @AppStorage("accent") private var accent = AppAccent.system

    var body: some Scene {
        Window("REA Account Manager", id: "organizer") {
            OrganizerView()
                .preferredColorScheme(appearance.colorScheme)
                .tint(accent.color)
        }
        .defaultSize(width: 850, height: 530)
        Settings { PreferencesView() }
    }
}

private struct OrganizerView: View {
    @Environment(\.openURL) private var openURL
    @AppStorage("recentLimit") private var recentLimit = 10
    @AppStorage("hideUsernames") private var hideUsernames = false
    @AppStorage("manualAccountOrder") private var manualAccountOrder = false
    @AppStorage("compactProfiles") private var compactProfiles = false
    @AppStorage("profileTextSize") private var profileTextSize = 13
    @AppStorage("showProfileNotes") private var showProfileNotes = true
    @State private var organizer: Organizer?
    @State private var selected = Set<UUID>()
    @State private var search = ""
    @State private var editor: Editor?
    @State private var confirmRemoval = false
    @State private var error: String?
    @State private var handoff = ""
    @State private var showImport = false
    @State private var showBackupImport = false
    @State private var showBackupExport = false
    @State private var confirmBackupExport = false
    @State private var backupDocument: BackupDocument?
    @State private var usernames = ""
    @State private var importError: String?
    @State private var showRecent = false
    @State private var groupToRemove: String?
    @State private var invitation = ""
    @State private var invalidInvitation = false
    @State private var showInvitation = false
    private let store = KeychainStore()

    var body: some View {
        Group {
            if let organizer {
                HSplitView {
                    accountPanel(organizer)
                        .frame(minWidth: 320, idealWidth: 420)
                    experiencePanel(organizer)
                        .frame(minWidth: 310, idealWidth: 390)
                }
            } else {
                Button("Retry Keychain") { load() }
            }
        }
        .frame(minWidth: 650, minHeight: 420)
        .task { if organizer == nil { load() } }
        .fileImporter(isPresented: $showBackupImport, allowedContentTypes: [.json]) { result in
            do {
                let data = try BackupDocument.read(result.get())
                try persist { try $0.mergeBackup(data) }
            } catch { self.error = error.localizedDescription }
        }
        .fileExporter(isPresented: $showBackupExport, document: backupDocument,
                      contentType: .json, defaultFilename: "REA Organizer Backup") { result in
            backupDocument = nil
            if case let .failure(error) = result { self.error = error.localizedDescription }
        }
        .alert("Export local data?", isPresented: $confirmBackupExport) {
            Button("Cancel", role: .cancel) {}
            Button("Export") { exportBackup() }
        } message: {
            Text("The JSON file contains profile names, notes, and favorites in readable text.")
        }
        .sheet(item: $editor) { entry in
            EntryForm(entry: entry) { editor in
                try persist { data in
                    switch editor.kind {
                    case .account:
                        try data.save(Account(id: editor.accountID ?? UUID(), username: editor.first,
                                              label: editor.second, notes: editor.notes, group: editor.group))
                    case .experience:
                        try data.add(Experience(placeID: editor.first, name: editor.second))
                    case .group:
                        try data.renameGroup(editor.group, to: editor.first)
                    }
                }
            }
        }
        .sheet(isPresented: $showImport, onDismiss: { usernames = ""; importError = nil }) {
            VStack(alignment: .leading, spacing: 14) {
                Text("Import Roblox Usernames").font(.headline)
                Text("Enter one username per line. Leave out passwords and other sign-in details.")
                TextEditor(text: $usernames)
                    .frame(height: 160)
                    .accessibilityLabel("Roblox usernames")
                if let importError { Text(importError).foregroundStyle(.red) }
                HStack {
                    Button("Cancel", role: .cancel) { showImport = false }
                    Spacer()
                    Button("Import") {
                        do {
                            try persist { data in _ = try data.importUsernames(usernames) }
                            showImport = false
                        } catch {
                            importError = error.localizedDescription
                        }
                    }
                    .keyboardShortcut(.defaultAction)
                    .disabled(usernames.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .padding(20)
            .frame(width: 430)
        }
        .sheet(isPresented: $showInvitation, onDismiss: {
            invitation = ""
            invalidInvitation = false
        }) {
            VStack(alignment: .leading, spacing: 14) {
                Text("Open Private Server Invitation").font(.headline)
                SecureField("Paste a Roblox invitation link", text: $invitation)
                    .onChange(of: invitation) { _ in invalidInvitation = false }
                if invalidInvitation {
                    Text("Enter an official Roblox private server invitation.")
                        .foregroundStyle(.red)
                }
                HStack {
                    Button("Cancel", role: .cancel) { showInvitation = false }
                    Spacer()
                    Button("Open on Roblox") { openInvitation() }
                        .keyboardShortcut(.defaultAction)
                        .disabled(invitation.isEmpty)
                }
            }
            .padding(20)
            .frame(width: 420)
        }
        .confirmationDialog("Remove group and keep its profiles?", isPresented: Binding(
            get: { groupToRemove != nil }, set: { if !$0 { groupToRemove = nil } }
        ), presenting: groupToRemove) { group in
            Button("Remove Group", role: .destructive) {
                change { try $0.removeGroup(group) }
            }
        }
        .confirmationDialog("Remove selected local profiles?", isPresented: $confirmRemoval) {
            Button("Remove Profiles", role: .destructive) {
                change { data in
                    for id in selected { data.removeAccount(id) }
                }
                if error == nil { selected.removeAll() }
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

    private func accountPanel(_ organizer: Organizer) -> some View {
        let accounts = organizer.accounts.filter { account in
            search.isEmpty || title(account).localizedCaseInsensitiveContains(search) ||
                (!hideUsernames && account.username.localizedCaseInsensitiveContains(search)) ||
                (account.group?.localizedCaseInsensitiveContains(search) ?? false)
        }
        let displayedAccounts = manualAccountOrder ? accounts : accounts.sorted {
            title($0).localizedStandardCompare(title($1)) == .orderedAscending
        }
        let groups = Dictionary(grouping: displayedAccounts) { $0.group ?? "" }
        let editing = accounts.first { selected.contains($0.id) }
        let moveID = manualAccountOrder && search.isEmpty && selected.count == 1 ? editing?.id : nil
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Accounts").font(.title2.bold())
                Spacer()
                Menu("Order") {
                    Toggle("Manual Profile Order", isOn: $manualAccountOrder)
                    Divider()
                    Button("Move Selected Profile Up") {
                        if let moveID { change { $0.moveAccount(moveID, .up) } }
                    }
                    .disabled(moveID.map { !organizer.canMoveAccount($0, .up) } ?? true)
                    Button("Move Selected Profile Down") {
                        if let moveID { change { $0.moveAccount(moveID, .down) } }
                    }
                    .disabled(moveID.map { !organizer.canMoveAccount($0, .down) } ?? true)
                }
                .fixedSize()
                Menu("Backup") {
                    Button("Import Organizer Backup") { showBackupImport = true }
                    Button("Export Organizer Backup") { confirmBackupExport = true }
                }
                .fixedSize()
            }
            TextField("Search profiles", text: $search)
                .textFieldStyle(.roundedBorder)
            List(selection: $selected) {
                ForEach(groups.keys.sorted { $0.localizedStandardCompare($1) == .orderedAscending }, id: \.self) { group in
                    Section {
                        ForEach(groups[group] ?? []) { account in
                            VStack(alignment: .leading) {
                                Text(title(account))
                                if !hideUsernames, !account.label.isEmpty {
                                    Text("@\(account.username)").foregroundStyle(.secondary)
                                }
                                if let notes = account.notes, showProfileNotes, !compactProfiles, !hideUsernames {
                                    Text(notes).foregroundStyle(.secondary).lineLimit(2)
                                }
                            }
                            .font(.system(size: CGFloat(min(max(profileTextSize, 11), 20))))
                            .padding(.vertical, compactProfiles ? 0 : 3)
                            .tag(account.id)
                        }
                    } header: {
                        Text(group.isEmpty ? "Ungrouped" : group)
                            .contextMenu {
                                if !group.isEmpty {
                                    Button("Rename Group") { editor = Editor(groupName: group) }
                                    Button("Remove Group", role: .destructive) { groupToRemove = group }
                                }
                            }
                    }
                }
            }
            .listStyle(.inset)
            .onChange(of: accounts.map(\.id)) { visibleIDs in
                selected.formIntersection(visibleIDs)
            }
            HStack {
                Menu("Add Profile") {
                    Button("Create Local Profile") { editor = Editor(.account) }
                    Button("Import Usernames") { showImport = true }
                    Link("Sign in on Roblox", destination: URL(string: "https://www.roblox.com/login")!)
                }
                .fixedSize()
                Button("Edit") { if let editing { editor = Editor(editing) } }
                    .disabled(selected.count != 1)
                Button("Remove") { confirmRemoval = true }
                    .disabled(selected.isEmpty)
                Spacer()
                Toggle("Hide Usernames", isOn: $hideUsernames)
            }
        }
        .padding(16)
    }

    private func experiencePanel(_ organizer: Organizer) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Experiences").font(.title2.bold())
            HStack {
                Link("Sign in on Roblox", destination: URL(string: "https://www.roblox.com/login")!)
                Link("Switch Account", destination: URL(string: "https://www.roblox.com/home")!)
                Menu("Account Help") {
                    Link("Roblox Settings", destination: URL(string: "https://www.roblox.com/my/account")!)
                    Link("Quick Login", destination: URL(string: "https://en.help.roblox.com/hc/en-us/articles/360056582012-Quick-Login")!)
                    Link("Keep Your Account Safe", destination: URL(string: "https://en.help.roblox.com/hc/en-us/articles/203313380-Keep-Your-Account-Safe")!)
                }
                .fixedSize()
            }
            Text("Use the gear menu on Roblox to switch accounts. Confirm the active account before selecting Play.")
                .foregroundStyle(.secondary)
            Toggle("Recently Opened", isOn: $showRecent)
            List(showRecent ? Array(organizer.recentExperiences.prefix(max(1, recentLimit))) : organizer.experiences) { experience in
                HStack {
                    Text(experience.name)
                    Spacer()
                    if let url = experience.url {
                        Button("Open on Roblox") {
                            openURL(url) { accepted in
                                handoff = accepted ? "Experience link handed to your browser." : "Could not open your browser."
                                if accepted { change { $0.recordHandoff(experience.id) } }
                            }
                        }
                    }
                    Button("Remove", role: .destructive) {
                        change { $0.removeExperience(experience.id) }
                    }
                }
                .buttonStyle(.borderless)
            }
            .listStyle(.inset)
            HStack {
                Button("Add Experience") { editor = Editor(.experience) }
                Button("Open Private Server Link") { showInvitation = true }
            }
            if !handoff.isEmpty { Text(handoff).foregroundStyle(.secondary) }
            LabeledContent("Multi Roblox", value: "Unavailable")
                .foregroundStyle(.secondary)
                .help("Concurrent signed-in Player windows require a validated Roblox launch method.")
        }
        .padding(16)
    }

    private func exportBackup() {
        do {
            guard let organizer else { return }
            backupDocument = BackupDocument(data: try organizer.backupData())
            showBackupExport = true
        } catch { self.error = error.localizedDescription }
    }

    private func openInvitation() {
        do {
            let destination = try PrivateServerInvitation(input: invitation)
            invitation = ""
            showInvitation = false
            openURL(destination.url) { accepted in
                handoff = accepted ? "Invitation handed to your browser." : "Could not open your browser."
            }
        } catch {
            invalidInvitation = true
        }
    }

    private func title(_ account: Account) -> String {
        if !account.label.isEmpty { return account.label }
        return hideUsernames ? "Profile" : account.username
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
    enum Kind { case account, experience, group }
    let id = UUID()
    let kind: Kind
    var accountID: UUID?
    var first = ""
    var second = ""
    var notes = ""
    var group = ""

    init(_ kind: Kind) { self.kind = kind }

    init(groupName: String) {
        kind = .group
        first = groupName
        group = groupName
    }

    init(_ account: Account) {
        kind = .account
        accountID = account.id
        first = account.username
        second = account.label
        notes = account.notes ?? ""
        group = account.group ?? ""
    }
}

private struct EntryForm: View {
    @Environment(\.dismiss) private var dismiss
    @State var entry: Editor
    @State private var error: String?
    let save: (Editor) throws -> Void

    init(entry: Editor, save: @escaping (Editor) throws -> Void) {
        _entry = State(initialValue: entry)
        self.save = save
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(entry.kind == .group ? "Rename Group" : entry.kind == .account ? "Profile" : "Experience").font(.headline)
            TextField(entry.kind == .group ? "Group name" : entry.kind == .account ? "Roblox username" : "Place ID or Roblox experience URL", text: $entry.first)
            if entry.kind != .group {
                TextField(entry.kind == .account ? "Alias (optional)" : "Experience name", text: $entry.second)
            }
            if entry.kind == .account {
                TextField("Group (optional)", text: $entry.group)
                TextField("Notes (optional)", text: $entry.notes, axis: .vertical)
            }
            if let error { Text(error).foregroundStyle(.red) }
            HStack {
                Spacer()
                Button("Cancel", role: .cancel) { dismiss() }.keyboardShortcut(.cancelAction)
                Button("Save") {
                    do {
                        try save(entry)
                        dismiss()
                    } catch {
                        self.error = error.localizedDescription
                    }
                }
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(24)
        .frame(width: 410)
    }
}
