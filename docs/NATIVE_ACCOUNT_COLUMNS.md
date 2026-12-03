# Native account columns

The optional Account Columns view uses a native NSTableView inside SwiftUI so resizable and optionally hidden fields work on the macOS13 deployment target. Apple's current TableColumnBuilder.buildIf documentation specifies macOS14.4; TableColumnCustomization specifies macOS14.0. The existing List View remains the default and retains drag ordering, while both modes share model selection, search, ordering, editor, metadata and group operations.

Public primary references:
- [TableColumnBuilder](https://developer.apple.com/documentation/swiftui/tablecolumnbuilder)
- [TableColumnCustomization](https://developer.apple.com/documentation/swiftui/tablecolumncustomization)
- [NSTableView](https://developer.apple.com/documentation/appkit/nstableview)

Native column identifiers are fixed. Profile remains visible; other fields are chosen in View → Visible Account Columns. Width/order persistence uses native table autosaving. Group actions remain available from Order → Manage Groups as well as existing list headers. Column visibility is a layout preference; Hide Usernames independently hides identity/description columns, sanitizes cell output and removes identity copy actions.

The bridge suppresses selection callbacks during reload/programmatic reconciliation, maps selection using existing UUIDs, and uses only currently visible records. Search Return requests native table focus; existing native scene keyboard commands remain. Custom row palettes/font/density apply to both modes, while headers retain native colors. It does not enable inline unvalidated editing, authentication, client control or network requests.

Full ARM64 run47077882212 at3b70c07 passed63 XCTest and3 orchestration tests, credential/record checks, ARM64 ad hoc package, mounted DMG, ZIP/SHA-256 and default-List workspace/restart checks. Native columns47078630171 at test-only6aa092b passed actual header pointer resize155→185, exact width restoration after normal quit/restart, saved visibility/mode changes, native selection/edit/filter/masking/keyboard and group-name copy. Light/Dark custom-palette captures were visually inspected. Physical M1, column reorder dragging and complete VoiceOver cases remain unverified.
