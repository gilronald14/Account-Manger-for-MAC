import AppKit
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
        .commands { OrganizerCommands() }
        Settings { PreferencesView() }
    }
}


private struct RecoveryPlan {
    let organizer: Organizer
    let unreadable: KeychainStore.UnreadableSnapshot
}

private struct OrganizerActions {
    let add: () -> Void
    let find: () -> Void
    let edit: () -> Void
    let canEdit: Bool
}

private struct OrganizerActionsKey: FocusedValueKey {
    typealias Value = OrganizerActions
}

private extension FocusedValues {
    var organizerActions: OrganizerActions? {
        get { self[OrganizerActionsKey.self] }
        set { self[OrganizerActionsKey.self] = newValue }
    }
}

private struct OrganizerCommands: Commands {
    @AppStorage("hideUsernames") private var hideUsernames = false
    @AppStorage("showAccountColumns") private var showAccountColumns = false
    @AppStorage("columnUsername") private var columnUsername = true
    @AppStorage("columnGroup") private var columnGroup = true
    @AppStorage("columnDescription") private var columnDescription = false
    @AppStorage("columnHandoff") private var columnHandoff = false
    @AppStorage("columnPublicID") private var columnPublicID = false
    @FocusedValue(\.organizerActions) private var actions
    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button("New Local Profile") { actions?.add() }
                .keyboardShortcut("n", modifiers: .command)
                .disabled(actions == nil)
        }
        CommandGroup(after: .sidebar) {
            Toggle("Account Columns", isOn: $showAccountColumns)
                .disabled(actions == nil)
            Menu("Visible Account Columns") {
                Toggle("Username", isOn: $columnUsername).disabled(hideUsernames)
                Toggle("Group", isOn: $columnGroup)
                Toggle("Description", isOn: $columnDescription).disabled(hideUsernames)
                Toggle("Last Browser Handoff", isOn: $columnHandoff)
                Toggle("Public User ID", isOn: $columnPublicID).disabled(hideUsernames)
            }
            .disabled(actions == nil || !showAccountColumns)
        }
        CommandGroup(after: .textEditing) {
            Button("Find Profiles") { actions?.find() }
                .keyboardShortcut("f", modifiers: .command)
                .disabled(actions == nil)
            Button("Edit Profile") { actions?.edit() }
                .keyboardShortcut("e", modifiers: .command)
                .disabled(actions?.canEdit != true)
        }
    }
}

private struct OrganizerView: View {
    @AppStorage("showAccountColumns") private var showAccountColumns = false
    @AppStorage("columnUsername") private var columnUsername = true
    @AppStorage("columnGroup") private var columnGroup = true
    @AppStorage("columnDescription") private var columnDescription = false
    @AppStorage("columnHandoff") private var columnHandoff = false
    @AppStorage("columnPublicID") private var columnPublicID = false
    @State private var tableFocusRequest = 0
    @Environment(\.openURL) private var openURL
    @AppStorage("recentLimit") private var recentLimit = 10
    @AppStorage("hideUsernames") private var hideUsernames = false
    @AppStorage("manualAccountOrder") private var manualAccountOrder = false
    @AppStorage("sortByRecentHandoff") private var sortByRecentHandoff = false
    @AppStorage("compactProfiles") private var compactProfiles = false
    @AppStorage("profileTextSize") private var profileTextSize = 13
    @AppStorage("showProfileNotes") private var showProfileNotes = true
    @AppStorage("themeJSON") private var themeJSON = ""
    @AppStorage("accent") private var accent = AppAccent.system
    @AppStorage("showPanelHeaders") private var showPanelHeaders = true
    @FocusState private var searchFocused: Bool
    @FocusState private var accountsFocused: Bool
    private var customTheme: ThemeConfiguration? { ThemeConfiguration.stored(themeJSON) }
    @State private var organizer: Organizer?
    @State private var storeRevision: KeychainStore.Revision?
    @State private var requiresReload = false
    @State private var selected = Set<UUID>()
    @State private var search = ""
    @State private var editor: Editor?
    @State private var confirmRemoval = false
    @State private var error: String?
    @State private var handoff = ""
    @State private var publicDestinationLabel: String?
    @State private var showAccountControl = false
    @State private var serverExperience: Experience?
    @State private var showImport = false
    @State private var showBackupImport = false
    @State private var readingBackup = false
    @State private var unreadableSnapshot: KeychainStore.UnreadableSnapshot?
    @State private var recoveryPlan: RecoveryPlan?
    @State private var showBackupExport = false
    @State private var confirmBackupExport = false
    @State private var exportAccountIDs: Set<UUID>?
    @State private var showAppendDescription = false
    @State private var appendText = ""
    @State private var backupDocument: BackupDocument?
    @State private var usernames = ""
    @State private var importError: String?
    @State private var showRecent = false
    @State private var experienceSearch = ""
    @State private var groupToRemove: String?
    @State private var invitation = ""
    @State private var invalidInvitation = false
    @State private var showInvitation = false
    private let store = KeychainStore()

    private var workspaceCommandsAvailable: Bool {
        organizer != nil && !requiresReload && editor == nil && error == nil &&
        !showImport && !showInvitation && !showAccountControl && serverExperience == nil &&
        !showBackupImport && !showBackupExport && !readingBackup &&
        !confirmRemoval && !confirmBackupExport && !showAppendDescription && groupToRemove == nil
    }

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
                VStack(spacing: 12) {
                    Text("Organizer unavailable").font(.headline)
                    Button("Retry Keychain") { load() }
                    if unreadableSnapshot != nil {
                        Text("Restore a backup while preserving the unreadable data in Keychain.")
                        Button("Restore Organizer Backup…") { showBackupImport = true }
                            .disabled(readingBackup)
                            .accessibilityIdentifier("restore-unreadable-organizer")
                    }
                }
                .padding(20)
            }
        }
        .frame(minWidth: 650, minHeight: 420)
        .focusedSceneValue(\.organizerActions, workspaceCommandsAvailable
            ? OrganizerActions(
                add: { editor = Editor(.account) },
                find: { searchFocused = true },
                edit: { if let account = singleSelectedAccount { editor = Editor(account) } },
                canEdit: singleSelectedAccount != nil
            ) : nil)
        .task { if organizer == nil { load() } }
        .onChange(of: selected) { ids in
            guard let organizer, !requiresReload, organizer.selectedAccountIDs != ids else { return }
            change { $0.selectAccounts(ids) }
        }
        .sheet(item: $serverExperience) { experience in
            PublicServerBrowserView(placeID: experience.placeID)
        }
        .sheet(isPresented: $showAccountControl) {
            AccountControlView(
                profileLabel: singleSelectedAccount.map { hideUsernames ? "Selected profile" : title($0) },
                destinationLabel: publicDestinationLabel,
                handoffStatus: handoff.isEmpty ? nil : handoff
            )
        }
        .fileImporter(isPresented: $showBackupImport, allowedContentTypes: [.json]) { result in
            readBackup(result)
        }
        .fileExporter(isPresented: $showBackupExport, document: backupDocument,
                      contentType: .json, defaultFilename: "REA Organizer Backup") { result in
            backupDocument = nil
            if case let .failure(error) = result { self.error = error.localizedDescription }
        }
        .alert("Append to description?", isPresented: $showAppendDescription) {
            TextField("Text to append", text: $appendText)
                .accessibilityIdentifier("append-description-text")
            Button("Append") {
                guard let account = singleSelectedAccount else { return }
                change { try $0.appendDescription(id: account.id, text: appendText) }
                appendText = ""
            }
            .disabled(appendText.isEmpty)
            .accessibilityIdentifier("confirm-append-description")
            Button("Cancel", role: .cancel) { appendText = "" }
        } message: {
            Text("Appends without adding a separator, up to the existing 250-character limit. Use non-sensitive metadata only.")
        }
        .alert("Export local data?", isPresented: $confirmBackupExport) {
            Button("Cancel", role: .cancel) {}
            Button("Export") { exportBackup() }
        } message: {
            Text(exportAccountIDs == nil
                ? "This unencrypted JSON includes usernames, groups, notes, custom fields, public profile IDs, local profile dates, and saved experiences."
                : "This unencrypted JSON includes only the selected profiles and their groups, including usernames, notes, custom fields, public profile IDs and local profile dates. It excludes favorites and browser-handoff history.")
        }
        .sheet(item: $editor) { entry in
            EntryForm(entry: entry, maskUsername: hideUsernames) { editor in
                try persist { data in
                    switch editor.kind {
                    case .account:
                        let fields = try editor.metadata.validatedFields()
                        let placeID = editor.metadata.preferredPlaceID
                        if let id = editor.accountID {
                            try data.editAccount(id: id, username: editor.first, label: editor.second,
                                                 notes: editor.notes, group: editor.group,
                                                 description: editor.metadata.description, customFields: fields,
                                                 preferredPlaceID: placeID, publicUserID: editor.metadata.publicUserID,
                                                 preferredJobID: editor.metadata.preferredJobID)
                        } else {
                            try data.save(Account(username: editor.first, label: editor.second,
                                                  notes: editor.notes, group: editor.group,
                                                  description: editor.metadata.description, customFields: fields,
                                                  preferredPlaceID: placeID.isEmpty ? nil : placeID,
                                                  createdAt: Date(), modifiedAt: Date(),
                                                  publicUserID: editor.metadata.publicUserID,
                                                  preferredJobID: editor.metadata.preferredJobID))
                        }
                    case .experience:
                        let experience = try Experience(placeID: editor.first, name: editor.second)
                        if let savedID = editor.experienceID {
                            try data.renameExperience(savedID, to: experience.name)
                        } else {
                            try data.add(experience)
                        }
                    case .group:
                        if editor.group.isEmpty { try data.createGroup(editor.first) }
                        else { try data.renameGroup(editor.group, to: editor.first) }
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
                    .accessibilityIdentifier("import-usernames-field")
                if let importError { Text(importError).foregroundStyle(.red) }
                HStack {
                    Button("Cancel", role: .cancel) { showImport = false }.keyboardShortcut(.cancelAction)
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
                    .accessibilityIdentifier("import-submit-button")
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
                    .accessibilityIdentifier("private-invitation")
                    .onChange(of: invitation) { _ in invalidInvitation = false }
                if invalidInvitation {
                    Text("Enter an official Roblox private server invitation.")
                        .accessibilityIdentifier("invalid-private-invitation")
                        .foregroundStyle(.red)
                }
                HStack {
                    Button("Cancel", role: .cancel) { showInvitation = false }
                        .accessibilityIdentifier("cancel-private-invitation")
                        .keyboardShortcut(.cancelAction)
                    Spacer()
                    Button("Open on Roblox") { openInvitation() }
                        .accessibilityIdentifier("submit-private-invitation")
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
            .accessibilityIdentifier("confirm-remove-group")
        }
        .confirmationDialog("Restore this organizer backup?", isPresented: Binding(
            get: { recoveryPlan != nil }, set: { if !$0 { cancelRecovery() } }
        ), presenting: recoveryPlan) { plan in
            Button("Preserve and Restore", role: .destructive) { recover(plan) }
                .accessibilityIdentifier("confirm-organizer-recovery")
            Button("Cancel", role: .cancel) { cancelRecovery() }
        } message: { plan in
            Text("Restore \(plan.organizer.accounts.count) profiles and \(plan.organizer.experiences.count) experiences. A protected copy of the unreadable data will remain in your login Keychain.")
        }
        .alert("Organizer Error", isPresented: Binding(
            get: { error != nil }, set: { if !$0 { error = nil } }
        )) {
            Button("OK") { error = nil }
                .keyboardShortcut(.defaultAction)
                .accessibilityIdentifier("organizer-error-ok")
        } message: {
            Text(error ?? "")
        }
    }

    private func accountPanel(_ organizer: Organizer) -> some View {
        let palette = customTheme
        let accounts = organizer.accounts.filter { account in
            search.isEmpty || title(account).localizedCaseInsensitiveContains(search) ||
                (!hideUsernames && account.username.localizedCaseInsensitiveContains(search)) ||
                (account.group?.localizedCaseInsensitiveContains(search) ?? false)
        }
        let displayedAccounts = manualAccountOrder ? accounts : accounts.sorted { first, second in
            if sortByRecentHandoff, first.lastUsed != second.lastUsed {
                return (first.lastUsed ?? .distantPast) > (second.lastUsed ?? .distantPast)
            }
            return title(first).localizedStandardCompare(title(second)) == .orderedAscending
        }
        let groups = Dictionary(grouping: displayedAccounts) { $0.group ?? "" }
        let namedGroups = organizer.groups.filter {
            search.isEmpty || groups[$0.name] != nil || $0.name.localizedCaseInsensitiveContains(search)
        }
        let groupStates = Dictionary(uniqueKeysWithValues: namedGroups.map { ($0.name, $0) })
        let groupNames = (groups[""] == nil ? [] : [""]) + namedGroups.map(\.name)
        let visibleIDs = accounts.filter { account in
            guard search.isEmpty, let group = account.group else { return true }
            return groupStates[group]?.isCollapsed != true
        }.map(\.id)
        let editing = accounts.first { selected.contains($0.id) && visibleIDs.contains($0.id) }
        let moveID = manualAccountOrder && search.isEmpty && selected.count == 1 ? editing?.id : nil
        return VStack(alignment: .leading, spacing: 12) {
            if showPanelHeaders { Text("Accounts").font(.title2.bold()) }
            ActionFlowLayout {
                Menu("Order") {
                    Toggle("Manual Profile Order", isOn: $manualAccountOrder)
                    Toggle("Sort by Last Browser Handoff", isOn: $sortByRecentHandoff)
                        .disabled(manualAccountOrder)
                    Button("Add Group") { editor = Editor(.group) }
                        .accessibilityIdentifier("add-group")
                    Menu("Manage Groups") {
                        ForEach(organizer.groups) { group in
                            Menu(group.name) {
                                groupActions(group.name, collapsed: group.isCollapsed, organizer: organizer)
                            }
                        }
                    }
                    .disabled(organizer.groups.isEmpty)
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
                .accessibilityIdentifier("order-menu")
                Menu("Profile Utilities") {
                    Button("Append Description…") { appendText = ""; showAppendDescription = true }
                        .disabled(singleSelectedAccount == nil || hideUsernames)
                        .accessibilityIdentifier("append-description")
                }
                .fixedSize()
                .accessibilityIdentifier("profile-utilities-menu")
                Menu("Backup") {
                    Button("Import Organizer Backup") { showBackupImport = true }
                        .disabled(readingBackup)
                    Button("Export Organizer Backup") { exportAccountIDs = nil; confirmBackupExport = true }
                    Button("Export Selected Profile Metadata…") {
                        exportAccountIDs = selected
                        confirmBackupExport = true
                    }
                    .disabled(selected.isEmpty)
                    .accessibilityIdentifier("export-selected-metadata")
                }
                .fixedSize()
                .accessibilityIdentifier("backup-menu")
            }
            HStack {
                TextField("Search profiles", text: $search)
                    .focused($searchFocused)
                    .onSubmit {
                        if showAccountColumns { tableFocusRequest += 1 }
                        else { accountsFocused = true }
                    }
                    .accessibilityIdentifier("profile-search")
                    .textFieldStyle(.roundedBorder)
                Button("Find") { searchFocused = true }
                    .help("Focus profile search (Command-F).")
            }
            Group {
                if showAccountColumns {
                    ProfileColumnTable(
                        accounts: groupNames.flatMap { groups[$0] ?? [] }.filter { visibleIDs.contains($0.id) },
                        selected: $selected, visibleColumns: visibleAccountColumns,
                        hideUsernames: hideUsernames, textSize: profileTextSize,
                        compact: compactProfiles, focusRequest: tableFocusRequest, palette: customTheme,
                        onEdit: { editor = Editor($0) }, onCopy: copyPublicValue
                    )
                } else {
                    List(selection: $selected) {
                        ForEach(groupNames, id: \.self) { group in
                            Section {
                                if search.isEmpty && groupStates[group]?.isCollapsed == true {
                                    Text("Group collapsed").foregroundStyle(palette.map { $0.color($0.foreground) } ?? .secondary)
                                        .listRowBackground(palette.map { $0.color($0.background) })
                                } else if (groups[group] ?? []).isEmpty {
                                    Text("No profiles").foregroundStyle(palette.map { $0.color($0.foreground) } ?? .secondary)
                                        .listRowBackground(palette.map { $0.color($0.background) })
                                }
                                ForEach(search.isEmpty && groupStates[group]?.isCollapsed == true ? [] : (groups[group] ?? [])) { account in
                                    VStack(alignment: .leading) {
                                        Text(title(account)).foregroundStyle(palette.map { $0.color($0.foreground) } ?? .primary)
                                        if !hideUsernames, !account.label.isEmpty {
                                            Text("@\(account.username)").foregroundStyle(palette.map { $0.color($0.foreground) } ?? .secondary)
                                        }
                                        if let notes = account.description ?? account.notes, showProfileNotes, !compactProfiles, !hideUsernames {
                                            Text(notes).foregroundStyle(palette.map { $0.color($0.foreground) } ?? .secondary).lineLimit(2)
                                        }
                                    }
                                    .font(.system(size: CGFloat(min(max(profileTextSize, 11), 20))))
                                    .padding(.vertical, compactProfiles ? 0 : 3)
                                    .draggable(account.id.uuidString)
                                    .dropDestination(for: String.self) { items, _ in
                                        guard manualAccountOrder, search.isEmpty, items.count == 1,
                                              let value = items.first, let source = UUID(uuidString: value),
                                              source != account.id,
                                              organizer.accounts.contains(where: { $0.id == source && $0.group == account.group })
                                        else { return false }
                                        change { $0.moveAccount(source, before: account.id) }
                                        return true
                                    }
                                    .contextMenu {
                                        Button("Edit Profile") { editor = Editor(account) }
                                        if !hideUsernames {
                                            Button("Copy Username") { copyPublicValue(account.username) }
                                            if let jobID = account.preferredJobID {
                                                Button("Copy Saved Public Job ID") { copyPublicValue(jobID) }
                                            }
                                            if let id = account.publicUserID,
                                               let profile = try? PublicProfileDestination(input: id) {
                                                Button("Copy Public User ID") { copyPublicValue(profile.userID) }
                                                Button("Copy Public Profile URL") { copyPublicValue(profile.url.absoluteString) }
                                            }
                                        }
                                    }
                                    .listRowBackground(palette.map { theme in
                                        theme.color(selected.contains(account.id) ? theme.selection : theme.background)
                                    })
                                    .tag(account.id)
                                }
                            } header: {
                                if group.isEmpty {
                                    Text("Ungrouped")
                                        .foregroundStyle(.secondary)
                                } else {
                                Button(group) {
                                    editor = Editor(groupName: group)
                                }
                                    .buttonStyle(.plain)
                                    .foregroundStyle(.secondary)
                                    .accessibilityIdentifier("group-header-\(group)")
                                    .contextMenu {
                                        groupActions(group, collapsed: groupStates[group]?.isCollapsed == true, organizer: organizer)
                                    }
                                }
                            }
                        }
                    }
                    .focused($accountsFocused)
                    .listStyle(.inset)
                    .scrollContentBackground(palette == nil ? .visible : .hidden)
                    .background(palette.map { $0.color($0.background) } ?? Color.clear)
                    .overlay(Rectangle().stroke(palette.map { $0.color($0.border) } ?? .clear)
                        .allowsHitTesting(false).accessibilityHidden(true))
                    .tint(palette.map { $0.color($0.accent) } ?? accent.color)
                    .accessibilityIdentifier("profile-list")
                }
            }
            .onAppear { selected.formIntersection(visibleIDs) }
            .onChange(of: visibleIDs) { visibleIDs in
                selected.formIntersection(visibleIDs)
            }
            if !hideUsernames, selected.count == 1, let account = editing, let publicID = account.publicUserID {
                PublicAvatarView(userID: publicID).id(account.id.uuidString + ":" + publicID)
            }
            ActionFlowLayout {
                Menu("Add Profile") {
                    Button("Create Local Profile") { editor = Editor(.account) }
                        .accessibilityIdentifier("create-local-profile")
                    Button("Import Usernames") { showImport = true }
                    Link("Sign in on Roblox", destination: URL(string: "https://www.roblox.com/login")!)
                }
                .fixedSize()
                .accessibilityIdentifier("add-profile-menu")
                Button("Edit") { if let editing { editor = Editor(editing) } }
                    .disabled(selected.count != 1)
                    .accessibilityIdentifier("profile-edit-button")
                Button("Remove") { confirmRemoval = true }
                    .disabled(selected.isEmpty)
                    .accessibilityIdentifier("profile-remove-button")
                    .confirmationDialog("Remove selected local profiles?", isPresented: $confirmRemoval) {
                        Button("Remove Profiles", role: .destructive) {
                            change { data in
                                for id in selected { data.removeAccount(id) }
                            }
                            if error == nil { selected.removeAll() }
                        }
                        .accessibilityIdentifier("confirm-remove-profiles")
                    }
                Toggle("Hide Usernames", isOn: $hideUsernames)
                    .fixedSize(horizontal: true, vertical: false)
                    .help("Masks dedicated username fields. Custom aliases and group labels remain visible.")
                    .accessibilityIdentifier("hide-usernames")
            }
        }
        .padding(16)
    }

    private func experiencePanel(_ organizer: Organizer) -> some View {
        let query = experienceSearch.trimmingCharacters(in: .whitespacesAndNewlines)
        let candidates = showRecent ? Array(organizer.recentExperiences.prefix(max(1, recentLimit))) : organizer.experiences
        let displayed = candidates.filter {
            query.isEmpty || $0.name.localizedCaseInsensitiveContains(query) || $0.placeID.contains(query)
        }
        return VStack(alignment: .leading, spacing: 12) {
            if showPanelHeaders { Text("Experiences").font(.title2.bold()) }
            ActionFlowLayout {
                RobloxBrowserMenu(
                    selectedAccount: hideUsernames ? nil : singleSelectedAccount,
                    reportHandoff: { message in
                        publicDestinationLabel = nil
                        handoff = message
                    }
                )
                .accessibilityIdentifier("roblox-browser-menu")
                Button("Account Control") { showAccountControl = true }
                    .accessibilityIdentifier("account-control")
                if let placeID = singleSelectedAccount?.preferredPlaceID,
                   let experience = try? Experience(placeID: placeID, name: "Preferred experience"),
                   let url = experience.url {
                    Button("Open Preferred") { openExperience(url, experience: experience) }
                        .help("Open the preferred experience for this local profile in the browser.")
                        .accessibilityIdentifier("open-preferred-experience")
                }
            }
            Text("Use the gear menu on Roblox to switch accounts. Confirm the active account before selecting Play.")
                .foregroundStyle(.secondary)
            Toggle("Recently Opened", isOn: $showRecent)
            TextField("Search experiences by name or place ID", text: $experienceSearch)
                .textFieldStyle(.roundedBorder)
                .accessibilityIdentifier("experience-search")
            List(displayed) { experience in
                HStack {
                    Text(experience.name)
                    Spacer()
                    if let url = experience.url {
                        Button("Open on Roblox") { openExperience(url, experience: experience) }
                    }
                    Menu {
                        Button("Browse Public Servers") { serverExperience = experience }
                        Button("Rename Favorite") { editor = Editor(experience) }
                        if !showRecent {
                            Button("Move Favorite Up") { change { $0.moveExperience(experience.id, .up) } }
                                .disabled(!query.isEmpty || !organizer.canMoveExperience(experience.id, .up))
                            Button("Move Favorite Down") { change { $0.moveExperience(experience.id, .down) } }
                                .disabled(!query.isEmpty || !organizer.canMoveExperience(experience.id, .down))
                        }
                        Button("Remove Favorite", role: .destructive) {
                            change { $0.removeExperience(experience.id) }
                        }
                    } label: {
                        Label("Experience Actions", systemImage: "ellipsis.circle").labelStyle(.iconOnly)
                    }
                    .menuStyle(.borderlessButton)
                    .accessibilityIdentifier("experience-actions-\(experience.id)")
                }
                .buttonStyle(.borderless)
            }
            .listStyle(.inset)
            ActionFlowLayout {
                Button("Add Experience") { editor = Editor(.experience) }
                    .accessibilityIdentifier("add-experience-button")
                Button("Open Private Server Link") { showInvitation = true }
                    .accessibilityIdentifier("open-private-invitation")
            }
            if !handoff.isEmpty { Text(handoff).foregroundStyle(.secondary) }
            if requiresReload { Button("Reload Organizer") { load() } }
            LabeledContent("Multi Roblox", value: "Unavailable")
                .foregroundStyle(.secondary)
                .help("Concurrent signed-in Player windows require a validated Roblox launch method.")
        }
        .padding(16)
    }

    private var singleSelectedAccount: Account? {
        guard selected.count == 1 else { return nil }
        return organizer?.accounts.first { selected.contains($0.id) }
    }

    private func openExperience(_ url: URL, experience: Experience) {
        let profileID = singleSelectedAccount?.id
        openURL(url) { accepted in
            DeveloperDiagnostics.shared.record(accepted ? .browserAccepted : .browserRejected)
            handoff = accepted ? "Experience link handed to your browser." : "Could not open your browser."
            publicDestinationLabel = accepted ? experience.name : nil
            guard accepted else { return }
            HandoffNotifications.postIfEnabled()
            change { data in
                data.recordHandoff(experience.id)
                if let profileID, data.accounts.contains(where: { $0.id == profileID }) {
                    try data.recordProfileHandoff(profileID, placeID: experience.id)
                }
            }
        }
    }

    private func readBackup(_ result: Result<URL, Error>) {
        if case let .failure(failure) = result {
            let error = failure as NSError
            if error.domain == NSCocoaErrorDomain && error.code == NSUserCancelledError { return }
        }
        let unreadable = unreadableSnapshot
        readingBackup = true
        Task { @MainActor in
            defer { readingBackup = false }
            do {
                let url = try result.get()
                let data = try await Task.detached(priority: .userInitiated) { try BackupDocument.read(url) }.value
                if let unreadable {
                    var restored = Organizer()
                    try restored.mergeBackup(data)
                    recoveryPlan = RecoveryPlan(organizer: restored, unreadable: unreadable)
                } else {
                    try persist { try $0.mergeBackup(data) }
                }
            } catch {
                #if DEBUG
                if let unreadable { store.verifyHostedGUIUnchanged(unreadable) }
                #endif
                self.error = error.localizedDescription
            }
        }
    }

    private func cancelRecovery() {
        #if DEBUG
        if let plan = recoveryPlan { store.verifyHostedGUIUnchanged(plan.unreadable) }
        #endif
        recoveryPlan = nil
    }

    private func recover(_ plan: RecoveryPlan) {
        do {
            let revision = try store.recover(plan.organizer, replacing: plan.unreadable)
            organizer = plan.organizer
            storeRevision = revision
            unreadableSnapshot = nil
            recoveryPlan = nil
            requiresReload = false
        } catch {
            recoveryPlan = nil
            self.error = error.localizedDescription
        }
    }

    private func exportBackup() {
        do {
            guard let organizer else { return }
            backupDocument = BackupDocument(data: try organizer.backupData(accountIDs: exportAccountIDs))
            showBackupExport = true
        } catch { self.error = error.localizedDescription }
    }

    private func openInvitation() {
        do {
            let destination = try PrivateServerInvitation(input: invitation)
            publicDestinationLabel = nil
            invitation = ""
            showInvitation = false
            openURL(destination.url) { accepted in
                handoff = accepted ? "Invitation handed to your browser." : "Could not open your browser."
            }
        } catch {
            invalidInvitation = true
        }
    }

    private var visibleAccountColumns: Set<String> {
        var columns: Set<String> = ["alias"]
        if columnUsername { columns.insert("username") }
        if columnGroup { columns.insert("group") }
        if columnDescription { columns.insert("description") }
        if columnHandoff { columns.insert("handoff") }
        if columnPublicID { columns.insert("publicID") }
        return columns
    }

    @ViewBuilder
    private func groupActions(_ group: String, collapsed: Bool, organizer: Organizer) -> some View {
        Button(collapsed ? "Expand Group" : "Collapse Group") {
            change { try $0.setGroupCollapsed(group, to: !collapsed) }
        }
        Button("Move Group Up") { change { $0.moveGroup(group, .up) } }
            .disabled(!organizer.canMoveGroup(group, .up))
        Button("Move Group Down") { change { $0.moveGroup(group, .down) } }
            .disabled(!organizer.canMoveGroup(group, .down))
        Button("Rename Group") { editor = Editor(groupName: group) }
        Button("Copy Group Name") { copyPublicValue(group) }
        Button("Export Group Metadata…") {
            exportAccountIDs = Set(organizer.accounts.filter { $0.group == group }.map(\.id))
            confirmBackupExport = true
        }
        .disabled(!organizer.accounts.contains { $0.group == group })
        Button("Remove Group", role: .destructive) { groupToRemove = group }
    }

    private func copyPublicValue(_ value: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(value, forType: .string)
    }

    private func title(_ account: Account) -> String {
        profileColumnText(account, column: "alias", hideUsernames: hideUsernames)
    }

    private func load() {
        unreadableSnapshot = nil
        recoveryPlan = nil
        do {
            let snapshot = try store.loadSnapshot()
            organizer = snapshot.organizer
            selected = snapshot.organizer.selectedAccountIDs
            storeRevision = snapshot.revision
            requiresReload = false
        }
        catch let unreadable as KeychainStore.UnreadableSnapshot {
            unreadableSnapshot = unreadable
            self.error = unreadable.localizedDescription
        }
        catch { self.error = "Could not load the organizer from Keychain. \(error.localizedDescription)" }
    }

    private func change(_ update: (inout Organizer) throws -> Void) {
        do { try persist(update) }
        catch { self.error = error.localizedDescription }
    }

    private func persist(_ update: (inout Organizer) throws -> Void) throws {
        guard var draft = organizer, let storeRevision else { throw CocoaError(.fileReadUnknown) }
        try update(&draft)
        draft.selectAccounts(selected)
        do {
            self.storeRevision = try store.save(draft, replacing: storeRevision)
        } catch KeychainStore.WriteError.changed {
            requiresReload = true
            throw KeychainStore.WriteError.changed
        }
        organizer = draft
        DeveloperDiagnostics.shared.record(.metadataSaved)
    }
}

private struct Editor: Identifiable {
    enum Kind { case account, experience, group }
    let id = UUID()
    let kind: Kind
    var accountID: UUID?
    var experienceID: String?
    var first = ""
    var second = ""
    var notes = ""
    var group = ""
    var metadata = ProfileMetadataDraft()

    init(_ kind: Kind) { self.kind = kind }

    init(groupName: String) {
        kind = .group
        first = groupName
        group = groupName
    }

    init(_ experience: Experience) {
        kind = .experience
        experienceID = experience.id
        first = experience.placeID
        second = experience.name
    }

    init(_ account: Account) {
        kind = .account
        accountID = account.id
        first = account.username
        second = account.label
        notes = account.notes ?? ""
        group = account.group ?? ""
        metadata = ProfileMetadataDraft(account: account)
    }
}

private struct EntryForm: View {
    @Environment(\.dismiss) private var dismiss
    @State var entry: Editor
    @State private var error: String?
    let maskUsername: Bool
    let save: (Editor) throws -> Void

    init(entry: Editor, maskUsername: Bool, save: @escaping (Editor) throws -> Void) {
        _entry = State(initialValue: entry)
        self.maskUsername = maskUsername
        self.save = save
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(entry.kind == .group ? (entry.group.isEmpty ? "Add Group" : "Rename Group") : entry.kind == .account ? "Profile" : "Experience").font(.headline)
            if entry.kind == .account && maskUsername {
                SecureField("Roblox username", text: $entry.first)
                    .accessibilityIdentifier("entry-first-field")
            } else {
                TextField(entry.kind == .group ? "Group name" : entry.kind == .account ? "Roblox username" : "Place ID or Roblox experience URL", text: $entry.first)
                    .accessibilityIdentifier("entry-first-field")
                    .disabled(entry.experienceID != nil)
            }
            if entry.kind != .group {
                TextField(entry.kind == .account ? "Alias (optional)" : "Experience name", text: $entry.second)
                    .accessibilityIdentifier("entry-second-field")
            }
            if entry.kind == .account {
                TextField("Group (optional)", text: $entry.group)
                    .accessibilityIdentifier("entry-group-field")
                TextField("Notes (optional)", text: $entry.notes, axis: .vertical)
                    .accessibilityIdentifier("entry-notes-field")
                ProfileMetadataFields(draft: $entry.metadata, maskIdentity: maskUsername)
            }
            if let error { Text(error).foregroundStyle(.red).accessibilityIdentifier("editor-error") }
            HStack {
                Spacer()
                Button("Cancel", role: .cancel) { dismiss() }.keyboardShortcut(.cancelAction)
                    .accessibilityIdentifier("entry-cancel-button")
                Button("Save") {
                    do {
                        try save(entry)
                        dismiss()
                    } catch {
                        self.error = error.localizedDescription
                    }
                }
                .keyboardShortcut(.defaultAction)
                .accessibilityIdentifier("entry-save-button")
            }
        }
        .padding(24)
        .frame(width: 410)
    }
}
