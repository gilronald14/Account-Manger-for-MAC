# Evaluation

The hosted macOS run for commit f0f232fb6ccbe04ca7345a154e5bfe3b3daf633e passed 15 XCTest cases with no failures. ARM64 bundle checks, ad hoc signature verification, DMG verification and artifact upload passed. The hashes of the downloaded DMG and ZIP independently matched the distributed manifest. [CI run](https://github.com/gilronald14/Account-Manger-for-MAC/actions/runs/46324818164) · [Artifact](https://github.com/gilronald14/Account-Manger-for-MAC/actions/runs/46324818164/artifacts/15335099673)

The automated cases cover model CRUD, older profile decoding, group changes, atomic username import, backups, and public and private Roblox URL validation. Settings and file picker flows compiled. A normal user-session Keychain, GUI flows, browser-to-game handoff, and MacBook Air M1 runtime performance remain unverified.

The requirements registry includes section-level coverage and selected atomic records. It does not yet enumerate every atomic requirement. Its validation establishes structural completeness for section coverage and evidence fields, not functional parity.

Stable release approval remains open.

## 0.3.0 continuation

The first build passed at c1a2652. Run 46326036865 then exposed three recent-history assertions after stricter decoding. A stateful lazy filter was evaluated more than once. The single-pass correction passed all 19 Swift tests and 3 queue tests in run 46326112858 at c008143. ARM64, ad hoc signing, DMG and ZIP checks passed. The downloaded DMG and ZIP independently matched the manifest. Physical M1, normal user Keychain, actual Roblox handoff and GUI tests remain open.

## V3 internal integration

Run 46329741575 verified the exact app revision 3f35504. All 34 XCTest cases and three orchestration tests passed. The credential pattern scan passed. The packaged ARM64 process started, a native window was observed, and the hosted accessibility test opened and dismissed Account Control. The earlier name-based selector failed on run 46329605602 and was corrected with explicit identifiers. The DMG mounted and contained the exact build. The downloaded DMG and ZIP matched the SHA-256 manifest. These results leave broader GUI, actual login Keychain, live Player and physical M1 validation open. The artifact remains internal and ad hoc signed.

## Workspace GUI flow coverage

Run 46356859107 at d8b6f8f exercised the packaged app through hosted accessibility: profile creation with a persisted alias, group-assigned profile creation, search filtering with restore, username masking verified through search behavior, the backup export confirmation dialog dismissed through its cancel shortcut, the Settings window opened with Command-comma and closed, and the browser menu with its official items. The editor round-trip and profile removal require row selection, which the hosted runner cannot drive through accessibility; those interactions are recorded as NOT RUN and reserved for physical acceptance. A keychain write probe precedes the flows. ARM64, ad hoc signature, mounted DMG payload and downloaded ZIP and DMG hashes were verified again in the same run. [CI run](https://github.com/gilronald14/Account-Manger-for-MAC/actions/runs/46356859107) · [Artifact](https://github.com/gilronald14/Account-Manger-for-MAC/actions/runs/46356859107/artifacts/15348154727)
