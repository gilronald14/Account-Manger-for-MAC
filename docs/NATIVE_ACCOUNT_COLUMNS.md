# Native account columns

The optional Account Columns view uses a native NSTableView inside SwiftUI so resizable and optionally hidden fields work on the macOS13 deployment target. Apple's current TableColumnBuilder.buildIf documentation specifies macOS14.4; TableColumnCustomization specifies macOS14.0. The existing List View remains the default and retains drag ordering, while both modes share model selection, search, ordering, editor, metadata and group operations.

Public primary references:
- [TableColumnBuilder](https://developer.apple.com/documentation/swiftui/tablecolumnbuilder)
- [TableColumnCustomization](https://developer.apple.com/documentation/swiftui/tablecolumncustomization)
- [NSTableView](https://developer.apple.com/documentation/appkit/nstableview)

Native column identifiers are fixed. Profile remains visible; other fields are chosen in View → Visible Account Columns. Width/order persistence uses native table autosaving. Group actions remain available from Order → Manage Groups as well as existing list headers. Column visibility is a layout preference; Hide Usernames independently hides identity/description columns, sanitizes cell output and removes identity copy actions.

The bridge suppresses selection callbacks during reload/programmatic reconciliation, maps selection using existing UUIDs, and uses only currently visible records. Search Return requests native table focus; existing native scene keyboard commands remain. Custom row palettes/font/density apply to both modes, while headers retain native colors. It does not enable inline unvalidated editing, authentication, client control or network requests.

New privacy tests and a native columns suite must execute before this branch is integrated. Physical M1, actual header drag/width persistence and complete VoiceOver cases must not be claimed without evidence.
