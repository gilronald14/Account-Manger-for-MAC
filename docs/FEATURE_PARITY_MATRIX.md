# Feature parity matrix

The reference is upstream Windows 3.7.2. Status applies to the REA implementation and its available evidence. A source name refers to the [upstream audit](UPSTREAM_AUDIT.md). The [Mac CI run](https://github.com/gilronald14/Account-Manger-for-MAC/actions/runs/46321445116) demonstrated build, packaging and unit tests for the baseline organizer. It did not exercise a real Roblox login, Keychain on the physical M1 or in-game behavior. The implementation references below point to baseline sources unless a feature is awaiting implementation.

| Upstream workflow | Upstream source | Status | REA implementation or reason | Acceptance test and evidence |
| --- | --- | --- | --- | --- |
| Add, edit, remove and detect duplicate local accounts | AccountManager, Account | VERIFIED | Organizer.swift and OrganizerTests.swift | Baseline account editing, validation and duplicate model test passed. GUI regression remains separate. |
| Account alias | AccountManager, Account | VERIFIED | Organizer.swift account label | Baseline model test passed. |
| Description and arbitrary non-secret fields | AccountFields, Field, AccountManager | HOSTED VERIFIED; physical open | Native description/custom field editor, bounded unique fields and narrow credential-entry guard. | Metadata47051662479 at0afae89 passed add/edit/remove, invalid/duplicate/credential-name rejection, restart and native backup recovery;52-test full run passed. Guard is not complete secret detection. |
| Account drag sorting | AccountManager | ADAPTED | Order menu moves one profile within its group and persists the result. Drag-and-drop remains open. | Hosted model tests cover boundaries and reload. Target Mac UI test is pending. |
| Account grouping and group sorting | AccountManager | HOSTED VERIFIED; broader variants open | Empty groups, rename, member moves, collapse state and confirmed removal preserving profiles; persisted manual ordering. | Groups47051665297 and recovery47052138360 at0afae89 passed lifecycle and restart/order assertions. Physical and full VoiceOver/keyboard variants remain open. |
| Sort by last used | AccountManager | PLANNED | Record user-initiated handoff | Sort and verify underlying times survive reload. |
| Profile grid, avatars and privacy masking | AccountRenderer, AvatarControl, AccountManager | ADAPTED | REAApp.swift native local profile list, username masking implemented and a manual selected-profile public avatar preview is implemented; all-row avatars remain unfinished | Check keyboard navigation, appropriate text masking and VoiceOver. |
| Concurrent Roblox windows and batch same-server launch | AccountManager, Account, RobloxWatcher | BLOCKED | A documented or explicitly approved production Player mechanism is required | Two distinct real accounts in separate windows on one desktop join one permitted server, with verified behavior on M1. Not run. |
| Account encryption | AccountManager, Cryptography | HOSTED VERIFIED; physical open | Revision-checked login Keychain stores organizer metadata and local selection; unreadable originals archived before replacement. | Full52 XCTest47051664421 and unreadable47052142172 at0afae89 passed. Normal-user Keychain authorization and upgrades remain physical gates. |
| Password-encrypted backups | Cryptography, AccountManager | PLANNED | Consider protected non-secret metadata export | Tampered or incorrect-password backup is rejected and current state survives. |
| Manual Login | AccountBrowser, AccountManager | ADAPTED | REAApp.swift opens official sign-in | Verify handoff with actual browser; sign-in and identity remain with Roblox. Not run on physical M1. |
| Save and copy passwords | AccountBrowser, Account | RESTRICTED | Browser or OS password manager handles login | Inspect implementation and package for credential capture or storage. |
| User:Pass and bulk importing | ImportForm, AccountBrowser | RESTRICTED | Planned username-only metadata import | Reject credential-shaped input and prohibit automated login. |
| Cookie import, copy, and refresh | ImportForm, Account, AccountBrowser | RESTRICTED | Official sign-in and account switching | Verify no secret extraction or session transfer. |
| Custom URL and JavaScript | AccountBrowser, AccountManager | ADAPTED | Official Roblox link navigation is the approved portion | Verify allowlisted game route and absence of script execution. |
| Open Browser with selected account | AccountBrowser, Account | ADAPTED | REAApp.swift opens Roblox in system browser session | Confirm browser opens and REA does not claim the selected profile is logged in. |
| Quick Login | Account and AccountManager | PLANNED | Official Quick Login guidance | Check link and exercise only user-entered login. |
| AI CAPTCHA assistance | AccountBrowser, SettingsForm | RESTRICTED | User completes any challenge on Roblox | Verify no automated challenge handling or external CAPTCHA service. |
| Account utilities for password, email and privacy | AccountUtils, Account | PLANNED | Browser handoff to official account settings | Verify navigating minimizes data exposure and preserves user control. |
| Join group for multiple accounts | AccountManager, Account | RESTRICTED | Manual user-initiated social action on Roblox | Verify absence of automated bulk social action. |
| Public Place ID and Join Server | AccountManager, Account | ADAPTED | Organizer.swift builds a public game URL. REAApp.swift opens it | Baseline URL validation passed. Real Player launch and server selection remain separate. |
| See game server list and ping | ServerList, Server | BLOCKED | Requires a documented permitted provider | Validate provider and stale or unauthorized response handling. |
| Load server region | ServerList | NOT APPLICABLE | Upstream 3.7.1 removed this integration | Verify UI makes no region availability claim. |
| Join small servers | ServerList, Account | BLOCKED | Needs documented authorized server selection | Verify permitted target selection and a real join. |
| Game discovery list | ServerList, GameClass | PLANNED | Official discovery links or a reviewed provider | Open discovery and render unavailable data honestly. |
| Favorite games | AccountManager, GameControl, GameClass | VERIFIED | Organizer.swift local experience bookmarks | Baseline add, duplicate, serialization and removal tests passed. |
| Recent games | RecentGamesForm, AccountManager | ADAPTED | Organizer records accepted browser handoffs for saved favorites. | Save history, limit length, and distinguish handoff from play. |
| Join VIP and private server links | ServerList, Account | PLANNED | Explicit user handoff of recognized official links, preserving access control | Validate known URL shapes and handle denied access without exposing private links. |
| Shuffle Job ID | ServerList, AccountManager | BLOCKED | Needs approved server listing and destination handoff | No selection from unauthorized or unverified instances. |
| Save Place ID and Job ID per account | AccountManager, Account | PLANNED | Local place presets and documented support for other identifiers | Preset survives reload; verify it cannot assert a matched client session. |
| Find players with follows disabled | ServerList, GamePlayer | RESTRICTED | Official public profile navigation only | Verify privacy restrictions cannot be circumvented. |
| Universe viewer | ServerList, ProductInfo | BLOCKED | Evaluate approved API or official experience pages | Verify data from an approved source and handle denied requests. |
| Outfit viewer and wear outfits | AccountManager, Account | BLOCKED | Evaluate official public viewing and user-controlled actions | Verify documented read behavior and prevent unauthorized account changes. |
| Themes | ThemeEditor, SettingsForm | IMPLEMENTED | PreferencesView.swift offers native System/Light/Dark appearance, accents and profile presentation controls. | Source implementation reviewed; visual variants, contrast and individual appearance persistence remain open. |
| Developer Mode | SettingsForm, AccountManager | PLANNED | Non-secret diagnostics and policy-reviewed features | Verify no hidden path enables restricted behavior. |
| Local web API | WebServer, RAMAccount.lua | RESTRICTED | No legacy credential or launch service | Verify no HTTP listener or account secret route. |
| Account Control and Nexus | AccountControl, Nexus.lua, ControlledAccount | RESTRICTED | In-game controls restricted. Informational UI planned independently | Verify no game execution or automated actions. |
| Roblox Watcher | RobloxWatcher, RobloxProcess | PLANNED | Passive observation through supported macOS APIs | Simulate process changes and display unknown identity when appropriate. |
| Close Roblox Beta | RobloxWatcher | RESTRICTED | User may close apps through normal OS controls | Verify REA never forces client shutdown. |
| Prevent duplicate client sessions by closing processes | Account, RobloxWatcher | RESTRICTED | Validate local profile duplicates without controlling Player | Verify REA does not terminate other Player processes. |
| FPS unlocker and per-account FPS changes | ClientSettingsPatcher, Account | RESTRICTED | User uses official client graphics controls | Verify no Roblox client settings writes. |
| Detect disconnect and close Player | RobloxWatcher, RobloxProcess | RESTRICTED | Passive observation can report only verified state | Check that no automated close or network inference is presented as verified. |
| Automated relaunch after idle kick or disconnect | AccountControl, Presence | RESTRICTED | Explicit user-initiated browser Play | Verify no relaunch loop, unattended gameplay or idle evasion. |
| Windows UWP launch | AccountManager, Account | NOT APPLICABLE | macOS uses official website and Player | Verify absence of Windows runtime dependencies. |
| Copy authenticated player link and developer launch ticket | AccountManager, Account | RESTRICTED | Public browser links contain no launch credentials | Verify no account credential is copied or exported. |
| Remember client window size and position | Account, RobloxWatcher | NOT APPLICABLE | REA arranges only its own native window | Verify REA restores its own window independently of Player. |
| Old join, direct launch and custom process arguments | Account, ArgumentsForm | RESTRICTED | Official website Play controls launch | Verify no private launch credential acquisition or unsupported argument execution. |
| App updates, recovery and missing assets | Updater, MissingAssets, MissingAssetControl | PLANNED | GitHub CI builds and versioned distribution | Verify artifact architecture, integrity and authentic download. |
| General and miscellaneous settings | SettingsForm, IniFile | IMPLEMENTED | Native persisted preferences and confirmed reset. | Run 46656152825 verifies Settings username toggle, restart, confirmed reset and another restart without losing accounts or experiences; other controls remain open. |

The table covers upstream functional workflows independently of implementation parity. Evidence in each row distinguishes model behavior from hosted native GUI checks. The complete end-to-end acceptance gate on physical M1 hardware remains open.

Runtime3848bd0 passed62 XCTest +3 orchestration and main ARM64 package run47059768056. Public metadata/clipboard/masking and optional avatar control passed native47058731255. Avatar transport/image tests are mocked; no live provider or in-flight GUI cancellation claim yet. See PUBLIC_PROFILE_SOURCES.md. This does not complete resizable columns or original Windows parity.
