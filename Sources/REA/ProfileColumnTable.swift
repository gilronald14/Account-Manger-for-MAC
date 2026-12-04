import AppKit
import SwiftUI
import REACore

func profileColumnText(_ account: Account, column: String, hideUsernames: Bool, regionFormat: RegionFormat = .system) -> String {
    switch column {
    case "alias": return account.label.isEmpty ? (hideUsernames ? "Profile" : account.username) : account.label
    case "username": return hideUsernames ? "" : account.username
    case "group": return account.group ?? "Ungrouped"
    case "description": return hideUsernames ? "" : account.description ?? account.notes ?? ""
    case "handoff": return account.lastUsed.map { regionFormat.date($0) } ?? "None"
    case "publicID": return hideUsernames ? "" : account.publicUserID ?? ""
    default: return ""
    }
}

@MainActor
struct ProfileColumnTable: NSViewRepresentable {
    @AppStorage("regionFormat") private var regionFormat = RegionFormat.system
    @Environment(\.isEnabled) private var isEnabled
    let accounts: [Account]
    @Binding var selected: Set<UUID>
    let visibleColumns: Set<String>
    let hideUsernames: Bool
    let textSize: Int
    let compact: Bool
    let focusRequest: Int
    let palette: ThemeConfiguration?
    let onEdit: (Account) -> Void
    let onCopy: (String) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeNSView(context: Context) -> NSScrollView {
        let table = NSTableView()
        table.setAccessibilityIdentifier("profile-list")
        table.allowsMultipleSelection = true
        table.allowsEmptySelection = true
        table.allowsColumnReordering = true
        table.columnAutoresizingStyle = .noColumnAutoresizing
        for (id, title, width) in [
            ("alias", "Profile", 140.0), ("username", "Username", 120.0),
            ("group", "Group", 100.0), ("description", "Description", 180.0),
            ("handoff", "Last Browser Handoff", 180.0), ("publicID", "Public User ID", 120.0)
        ] {
            let column = NSTableColumn(identifier: .init(id))
            column.title = title
            column.minWidth = 70
            column.maxWidth = 1000
            column.width = width
            column.resizingMask = .userResizingMask
            table.addTableColumn(column)
        }
        table.autosaveName = "REAAccountColumns"
        table.autosaveTableColumns = true
        table.delegate = context.coordinator
        table.dataSource = context.coordinator
        let menu = NSMenu()
        menu.delegate = context.coordinator
        table.menu = menu
        table.target = context.coordinator
        table.doubleAction = #selector(Coordinator.editClickedRow)
        context.coordinator.table = table
        let scroll = ProfileColumnScrollView()
        scroll.documentView = table
        scroll.hasVerticalScroller = true
        scroll.hasHorizontalScroller = true
        scroll.autohidesScrollers = true
        return scroll
    }

    func updateNSView(_ scroll: NSScrollView, context: Context) {
        guard let table = scroll.documentView as? NSTableView else { return }
        let coordinator = context.coordinator
        table.isEnabled = isEnabled
        let previous = coordinator.parent
        coordinator.parent = self
        coordinator.updating = true
        defer { coordinator.updating = false }
        if hideUsernames && !previous.hideUsernames {
            for row in 0..<min(table.numberOfRows, previous.accounts.count) {
                for (index, column) in table.tableColumns.enumerated() {
                    if let cell = table.view(atColumn: index, row: row, makeIfNecessary: false) as? NSTableCellView {
                        cell.textField?.stringValue = profileColumnText(previous.accounts[row],
                            column: column.identifier.rawValue, hideUsernames: true)
                    }
                }
            }
        }
        for column in table.tableColumns {
            let id = column.identifier.rawValue
            column.isHidden = id != "alias" && (!visibleColumns.contains(id) ||
                (hideUsernames && ["username", "publicID", "description"].contains(id)))
        }
        table.rowHeight = CGFloat(max(min(max(textSize, 11), 20) + (compact ? 6 : 12), 20))
        if coordinator.cachedAccounts != accounts || previous.hideUsernames != hideUsernames ||
            previous.textSize != textSize || previous.compact != compact ||
            previous.visibleColumns != visibleColumns || previous.palette != palette ||
            coordinator.cachedRegion != regionFormat {
            coordinator.cachedAccounts = accounts
            coordinator.cachedRegion = regionFormat
            table.reloadData()
        }
        table.backgroundColor = palette.map { NSColor($0.color($0.background)) } ?? .controlBackgroundColor
        scroll.backgroundColor = table.backgroundColor
        scroll.wantsLayer = true
        scroll.layer?.borderWidth = palette == nil ? 0 : 1
        scroll.layer?.borderColor = palette.map { NSColor($0.color($0.border)).cgColor }
        for row in 0..<table.numberOfRows {
            if let rowView = table.rowView(atRow: row, makeIfNecessary: false) as? ProfileColumnRowView {
                rowView.palette = palette
            }
        }
        scroll.needsLayout = true
        let indexes = IndexSet(accounts.indices.filter { selected.contains(accounts[$0].id) })
        if table.selectedRowIndexes != indexes { table.selectRowIndexes(indexes, byExtendingSelection: false) }
        if coordinator.lastFocusRequest != focusRequest {
            coordinator.lastFocusRequest = focusRequest
            table.window?.makeFirstResponder(table)
        }
    }

    static func dismantleNSView(_ scroll: NSScrollView, coordinator: Coordinator) {
        guard let table = scroll.documentView as? NSTableView else { return }
        table.delegate = nil
        table.dataSource = nil
        table.menu?.delegate = nil
        table.menu?.removeAllItems()
        table.target = nil
        table.doubleAction = nil
        coordinator.table = nil
    }

    @MainActor
    final class Coordinator: NSObject, NSTableViewDataSource, NSTableViewDelegate, NSMenuDelegate {
        var parent: ProfileColumnTable
        var cachedAccounts: [Account] = []
        var cachedRegion: RegionFormat?
        var updating = false
        var lastFocusRequest: Int
        weak var table: NSTableView?

        init(_ parent: ProfileColumnTable) {
            self.parent = parent
            lastFocusRequest = parent.focusRequest
        }

        func numberOfRows(in tableView: NSTableView) -> Int { parent.accounts.count }

        func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
            guard parent.accounts.indices.contains(row), let column = tableColumn else { return nil }
            let identifier = column.identifier
            let cell: ProfileColumnCellView
            if let existing = tableView.makeView(withIdentifier: identifier, owner: self) as? ProfileColumnCellView {
                cell = existing
            } else {
                cell = ProfileColumnCellView()
                cell.identifier = identifier
                let text = NSTextField(labelWithString: "")
                text.translatesAutoresizingMaskIntoConstraints = false
                text.lineBreakMode = .byTruncatingTail
                cell.addSubview(text)
                cell.textField = text
                NSLayoutConstraint.activate([
                    text.leadingAnchor.constraint(equalTo: cell.leadingAnchor, constant: 5),
                    text.trailingAnchor.constraint(equalTo: cell.trailingAnchor, constant: -5),
                    text.centerYAnchor.constraint(equalTo: cell.centerYAnchor)
                ])
            }
            cell.textField?.stringValue = profileColumnText(parent.accounts[row], column: identifier.rawValue,
                                                            hideUsernames: parent.hideUsernames, regionFormat: parent.regionFormat)
            cell.textField?.font = .systemFont(ofSize: CGFloat(min(max(parent.textSize, 11), 20)))
            cell.forcedColor = parent.palette.map { NSColor($0.color($0.foreground)) }
            return cell
        }

        func tableView(_ tableView: NSTableView, rowViewForRow row: Int) -> NSTableRowView? {
            let view = ProfileColumnRowView()
            view.palette = parent.palette
            return view
        }

        func tableViewColumnDidResize(_ notification: Notification) {
            table?.enclosingScrollView?.needsLayout = true
        }

        func tableViewSelectionDidChange(_ notification: Notification) {
            guard !updating, parent.isEnabled, let table else { return }
            let ids = Set(table.selectedRowIndexes.compactMap { row in
                parent.accounts.indices.contains(row) ? parent.accounts[row].id : nil
            })
            if parent.selected != ids { parent.selected = ids }
        }

        @objc func editClickedRow() {
            guard parent.isEnabled, let table, parent.accounts.indices.contains(table.clickedRow) else { return }
            parent.onEdit(parent.accounts[table.clickedRow])
        }

        func menuNeedsUpdate(_ menu: NSMenu) {
            menu.removeAllItems()
            guard parent.isEnabled, let table else { return }
            let row = table.clickedRow >= 0 ? table.clickedRow : table.selectedRow
            guard parent.accounts.indices.contains(row) else { return }
            let account = parent.accounts[row]
            add("Edit Profile", tag: 0, account: account, to: menu)
            if !parent.hideUsernames {
                add("Copy Username", tag: 1, account: account, to: menu)
                if account.preferredJobID != nil {
                    add("Copy Saved Public Job ID", tag: 4, account: account, to: menu)
                }
                if account.publicUserID != nil {
                    add("Copy Public User ID", tag: 2, account: account, to: menu)
                    add("Copy Public Profile URL", tag: 3, account: account, to: menu)
                }
            }
        }

        private func add(_ title: String, tag: Int, account: Account, to menu: NSMenu) {
            let item = NSMenuItem(title: title, action: #selector(menuAction(_:)), keyEquivalent: "")
            item.target = self
            item.tag = tag
            item.representedObject = account.id.uuidString
            menu.addItem(item)
        }

        @objc private func menuAction(_ item: NSMenuItem) {
            guard parent.isEnabled, let rawID = item.representedObject as? String, let id = UUID(uuidString: rawID),
                  let account = parent.accounts.first(where: { $0.id == id }) else { return }
            if item.tag == 0 { parent.onEdit(account); return }
            guard !parent.hideUsernames else { return }
            switch item.tag {
            case 1: parent.onCopy(account.username)
            case 4: if let jobID = account.preferredJobID { parent.onCopy(jobID) }
            case 2: if let id = account.publicUserID { parent.onCopy(id) }
            case 3:
                if let id = account.publicUserID, let profile = try? PublicProfileDestination(input: id) {
                    parent.onCopy(profile.url.absoluteString)
                }
            default: break
            }
        }
    }
}

@MainActor
private final class ProfileColumnCellView: NSTableCellView {
    var forcedColor: NSColor? { didSet { updateColor() } }
    override var backgroundStyle: NSView.BackgroundStyle { didSet { updateColor() } }

    private func updateColor() {
        textField?.textColor = forcedColor ?? (backgroundStyle == .emphasized
            ? .alternateSelectedControlTextColor : .controlTextColor)
    }
}

@MainActor
private final class ProfileColumnRowView: NSTableRowView {
    var palette: ThemeConfiguration? { didSet { needsDisplay = true } }

    override func drawBackground(in dirtyRect: NSRect) {
        guard let palette else { super.drawBackground(in: dirtyRect); return }
        NSColor(palette.color(palette.background)).setFill()
        NSBezierPath(rect: dirtyRect).fill()
    }

    override func drawSelection(in dirtyRect: NSRect) {
        guard let palette else { super.drawSelection(in: dirtyRect); return }
        guard selectionHighlightStyle != .none else { return }
        NSColor(palette.color(palette.selection)).setFill()
        NSBezierPath(rect: bounds).fill()
    }
}

@MainActor
private final class ProfileColumnScrollView: NSScrollView {
    override func layout() {
        super.layout()
        guard let table = documentView as? NSTableView else { return }
        let columns = table.tableColumns.filter { !$0.isHidden }
        let required = columns.reduce(CGFloat.zero) { $0 + $1.width + table.intercellSpacing.width }
        let width = max(contentSize.width, required).rounded(.up)
        if abs(table.frame.width - width) > 0.5 {
            table.setFrameSize(NSSize(width: width, height: table.frame.height))
        }
    }
}
