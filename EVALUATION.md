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

## V4 workspace verification

Run 46550727122 at 5ccd2cd passed 35 Swift tests and three orchestration tests. The hosted GUI exercised duplicate rejection and favorite validation and creation with fictional input, in addition to the earlier workspace interactions. Tested artifact 15440703258 contains the verified ARM64 build. The downloaded DMG and ZIP matched both manifest hashes. An optional row-selection accessibility experiment failed a hosted GUI assertion in run 46550995952 and was reverted at 9052315. Application and test files then matched 5ccd2cd. Hosted row-driven editing and removal remain open. Worker usage limits prevented completion of an independent final audit and live orchestration probe.

## V7 hosted Settings and Hermes verification

Run 46557162682 at 1f37f7c passed 35 Swift tests, three orchestration tests, hosted workspace checks, and restart persistence of username masking. GitHub artifact 15444102522 contains the ARM64 package. No artifact was downloaded to Windows.

The existing Hermes CLI is v0.23.1. Its default custom NVIDIA NIM profile uses deprecated StarCoder2 15B and returned HTTP 404. A one-shot CLI override to NVIDIA's documented z-ai/glm-5.3-flash successfully returned the read-only REA-V7 checkpoint marker. The first implementation assignment returned no patch before its client was stopped. A shorter review returned two cautions. Independent inspection confirmed the JSON fixture already used a string place ID and existing v1 coverage. Hosted macOS UI automation was available, so no application injection or decoder widening was adopted. Hermes GitHub writes and unattended dispatch remain unverified.

The hosted backup file-picker experiment failed to expose a recovered profile on run 46557906279. Its retry was canceled after stalling in the hosted GUI step. The two test scripts were restored exactly to the passing revision; no app backup behavior was changed. Next task is to inspect the picker state and selected URL using an isolated hosted test before enabling the backup assertion in the release workflow.

[NVIDIA GLM model reference](https://build.nvidia.com/z-ai/glm-5-3-flash/apireference) · [Deprecated StarCoder2 endpoint](https://build.nvidia.com/bigcode/starcoder2-15b) · [Hermes CLI](https://hermes-agent.nousresearch.com/docs/reference/cli-commands)

## V8 backup recovery

The isolated debug-bundle job passed native backup recovery in run 46596558548. The initial failure was caused by the test leaving the Open sheet unfocused, so Go to Folder did not receive the path and Open remained disabled. Focusing the sheet before navigating selected the actual JSON file. No decoder change was needed.

Run 46598337581 at 0a36383 then confirmed a preserving merge: an original synthetic profile remained after importing a recovered profile and favorite through the native file picker. The full ARM64 run 46598337564 at that exact revision passed 36 Swift tests and three orchestration tests, packaging and existing workspace GUI/restart checks. Test artifact 15462807175 is available. KeychainRecoveryTests uses a uniquely named service, verifies backup recovery and reload, rejects a stale save, and deletes its own item. This is hosted Keychain evidence; normal-user M1 prompts and upgrades remain open.

The V8 Hermes diagnosis request used the verified GLM override but returned no deliverable within its bounded attempt. A shorter independent Hermes review returned a useful persistence check. The current suite already retains previous records across restart, and the combined experimental check also reasserted the imported favorite. The combined lengthy GUI experiment was canceled after stalling; the passing workspace suite was restored and recovery is covered by the isolated job. The follow-up description edit test remains queued in run 46599106260 with no assigned macOS runner.

Remaining independently executable checks include description persistence, account/group ordering, actual backup export/reimport, broader accessibility and final integrated audit. Release candidate approval remains open.
## V8/V9 description and ordering recovery

Run 46603404704 verified backup merge and a description edit that was saved and reopened. The disclosure issue was identified from actual AX values: assigning a parent identifier to DisclosureGroup propagated that identifier to its text fields. The experimental parent identifier was removed and the test uses the native disclosure action and original field identifiers.

Run 46603964631 then verified manual account reorder and persistence after restarting the app. Group ordering uncovered separate accessibility gaps. Empty/collapsed groups now retain a state row, and named headers have a native rename button with their existing context menu. The group interaction test now locates stable controls and resolves context-menu items through the process AX tree. Its last failure was an AppleScript coordinate coercion; the correction is queued as run 46650134239.

The last full ARM64 verification is run 46649059643 at f047ac7: 36 Swift tests, three orchestration tests, signature, mounted DMG, checksums, and prior workspace/restart flows passed. Artifact 15488963411 is available. The subsequent app changes are confined to the diagnostic workflow. Physical M1 checks and release-candidate approval remain open.

Hermes returned a short V9 diagnostic recommending a distinction between virtualization and header representation. The test showed both empty-group state rows on-screen, so the investigation moved to actual header controls and the accessibility menu tree. No Hermes configuration changes or native Codex workers were needed.

## V9 native export/reimport evidence — 2026-12-01

Run 46655121841 passed at exact revision 1e1d104ccab5dda50d79aecb106ffcdf78fea566. The hosted native GUI imported a backup preserving an existing profile, saved and reopened description metadata, reordered accounts and groups, verified both orders after restart, exported a backup through the macOS file exporter, removed a profile, and restored it from that exported file. A separate JSON assertion verified both usernames, saved description, version 2, and excluded handoff history.

The earlier export failures were test defects: native confirmation is Export, and the macOS file-check executable is /bin/test. No production exporter or decoder change was needed. New Settings toggle, restart and confirmed reset checks are pending in run 46656152825 at f9533a3d71107baa83f0e8e28a5580f0c7bf7720; full ARM64 run 46656152755 validates that same revision. Physical M1 and live Player checks remain NOT RUN. This is not release-candidate acceptance.

V9 integrated verification completed at f9533a3d71107baa83f0e8e28a5580f0c7bf7720: full ARM64 run 46656152755 and expanded recovery/Settings run 46656152825 both succeeded. The former passed 36 XCTest and 3 orchestration tests, package checks and packaged GUI flows, producing artifact 15490908908. The latter additionally verified Settings username masking updates the workspace, survives restart, resets after explicit confirmation, survives another restart and preserves accounts and experiences. Appearance controls and full keyboard coverage are not implied by this Settings result. Three stable control identifiers are the only app-code change after the preceding verified export revision. The release candidate remains OPEN.
## V10 engineering audit — December 1, 2026

Added original validated profile themes (background, text, accent, selection and border), theme JSON import/export, optional panel headings and persistent presentation settings. Native controls retain macOS colors. The editor validates opaque colors and contrast before applying settings; theme import reuses bounded off-main regular-file reading and accepts at most 16 KiB of JSON. The organizer Keychain is not part of theme export/reset.

A real keyboard defect surfaced: shortcuts attached to unopened SwiftUI menus were unavailable. Native menu commands now register Command-N/F/E; Enter in search focuses the profile list, Return saves, and Escape cancels. The keyboard create/save/cancel/search/selection/edit sequence passed within runs 46664536925 and 46664874962. These runs failed later at Appearance and are not overall passing results. A bounded wait fixed asynchronous popup state observations; Light, Dark and Teal then verified in run 46664874962. The next failure locating theme export is being addressed at 7110ffd with leaf identifiers and sufficient Settings height; full theme file round trip is pending run 46665560561.

Full ARM64 run 46664344941 passed at 5f3570570e96b884a699db391755d039646712c8: 38 XCTest and 3 orchestration tests, packaging, mounted DMG, checksums and packaged GUI flows. Artifact 15494804576 remains on GitHub and was not downloaded onto Windows. A short packaged-process sample was 77,520 KiB resident and 0.00% CPU over 5.06 seconds. This is hosted evidence, not M1, cold-start, peak or thermal evidence.

V9 requirements previously promoted to VERIFIED lacked required reference/test fields in several records; V10 repaired those fields without weakening validation or changing the 416-record count. Record counts do not establish completed feature counts. The release remains OPEN.

## V11 recovery and regression correction — December 3, 2026

The inherited Keychain failures were test-inspection errors: Apple does not support combining kSecReturnData and kSecMatchLimitAll for generic-password items. Tests now enumerate attributes, then read the specific archive with a single-item query, preserving all byte assertions. See [Apple's search documentation](https://developer.apple.com/documentation/security/searching-for-keychain-items). Three focused tests passed in 47012850450, then four including forced duplicate-archive failure passed in 47013970528.

The favorites failure was an automation target error. The helper previously accepted a duplicate fallback menu label before scanning all exact IDs, so it could rename Alpha while intending Beta. Exact IDs now take priority; the test verifies the editor's Place ID and disappearance of the previous name. Native input drives bindings rather than forcing AXValue. Favorite CRUD/search/order/restart passed in 47016514700.

At exact revision c2cfcab4a6259cadb7be9189a13a909bc12b4445, full ARM64 run 47016514662 passed 42 XCTest and 3 orchestration tests, packaging and packaged GUI. Artifact 15676941523 remains on GitHub. Appearance47017041146, normal recovery47017044673, favorites47016514700 and unreadable-store47016513083 all passed at that same revision.

The unreadable-store suite verified invalid backup and canceled confirmation leave original bytes and item count unchanged, followed by explicitly confirmed restore and restart. A command-line-created fixture triggered a real OS Keychain authorization dialog; no password was entered or requested. Fixtures are now created and audited inside the owning debug app under a validated hosted-only UUID service. Hooks compile out of release builds. Protected original preservation and stale-write checks are unchanged.

A focused independent source reviewer found no confirmed data-loss defect and rechecked archive failure, test scoping and app-owned fixture hooks. This is source review, not independently executed tests or physical Mac validation.

Integrated revision 482150b43788303e939c2be6f23b84a7abfae593 passed [full ARM64 run47022812398](https://github.com/gilronald14/Account-Manger-for-MAC/actions/runs/47022812398): 48 XCTest and 3 orchestration tests, packaged workspace/restart GUI, signature, mounted DMG, ZIP and SHA-256 checks. Artifact15680776782 remains remote. Favorites47022428834, normal recovery47022816003, Appearance47022819244 and unreadable recovery47022822693 also passed on ARM64 at this exact revision.

Four new transport tests cover canonical credential-free requests, HTTP429, a rejected redirect (observed nil decision with no destination request) and immediate cancellation of an oversized unfinished body. Each request now invalidates its private session on exit. Local profile creation and detail-save dates are preserved through editing, group changes, backup and restart; old profiles retain unknown dates. Browser handoff time is independent. Two new model tests cover legacy/invalid dates, atomic failed import and preservation. The editor labels these as local dates, not Roblox account age. Metadata uses a bounded native scroll view. A focused independent source review found no concrete defect in these additions; this was not independent test execution.

The hosted packaged-process sample was 78,912 KiB resident and 0.40% CPU over 5.02 seconds. This is not cold-start, peak-memory, thermal or physical M1 evidence. An earlier ARM job47019753060 executed no tests due GitHub runner-capacity constraints. Preliminary Intel run47022430308 passed48 tests; the later ARM result above is the required architecture evidence.

Revision26d6c62 only adds explicit date-label GUI assertions after checkpoint changes; runtime source is identical to482150b. Intel diagnostic47023754607 stopped because osascript lacked OS assistive access (-25211), before these assertions. Its automatically triggered favorites job was canceled without execution. ARM recovery retry47026187112 at26d6c62 subsequently passed, explicitly asserting both local-date labels and Unknown legacy dates as well as recovery, export/reimport, order and Settings restart. Do not weaken tests or change production behavior to mask this runner failure.

The release candidate remains OPEN: historical traceability, broader accessibility and supported-scope gaps still require reconciliation. Physical M1, normal-user Keychain authorization, live Player and notarization remain separate gates; Multi Roblox remains blocked.

A focused registry reconciliation linked14 previously planned GUI records to the executed assertions above (profile create/edit/removal/duplicate, account/group order, profile search, alias, favorites, invalid invitation correction, appearance and restart/persistence, diagnostic screenshots). Counts are now201 planned,109 implemented,71 verified,18 blocked,13 adapted and4 restricted, still416 overlapping records. This does not establish full-product parity or cover live authentication, all group operations, all fields or all accessibility modes.

Full ARM64 run47026373961 also passed at exact documentation revisione94dff61fe38eed618d909ab395a3c2483d4caaa: 416 registry records validated, orchestration resume/validation and3 Python tests passed,48 XCTest passed, packaged GUI/restart and DMG/ZIP/signature/checksum checks passed. Artifact15682695405 remains remote. There were no Swift compiler warnings in this job; Node deprecation notices came from the artifact action.

One independent reviewer checked the14 record promotions against actual passing run SHAs, logs and script assertions and found no unsupported promotion. Three test-wrapper references were added following that review. No independently executed test or final whole-product certification is implied. Subsequent requirements-only revision653c43e has run47026658930 queued without a runner at the last inspection. The app source remains identical to the fully verified runtime revision482150b. This checkpoint commit changes records only and intentionally skips a duplicate full build.

## V12 metadata, groups and persistent selection — December 3, 2026

Selection now persists inside the existing revision-checked Keychain organizer, using profile UUIDs. Decode discards malformed or missing selection without blocking startup; missing IDs and deleted profiles are removed. Visible-list changes clear hidden selections. Selection is excluded from metadata backups and implies no authenticated identity. A focused reviewer identified selection remaining stale after a failed write; subsequent successful saves now reconcile current UI selection into the draft before saving. Failed-write GUI behavior has not been injected or claimed verified.

The initial50-test run47028405486 failed an incorrect new test assumption that backup import preserves original UUIDs. Existing import intentionally regenerates IDs; the assertion now checks usernames, identity separation and selection exclusion. This is a test-contract correction, not an importer change.

V12 custom-field controls have stable accessibility identifiers and an always-visible caution. Editor validation rejects obvious credential field names and recognized Roblox cookie markers without echoing values; it does not classify all secrets or change legacy stored-data decoding. New focused tests cover this guard, invalid/duplicate/bounded fields, atomic failed edits, backup preservation and removal.

New hosted lifecycle suites exercise custom-field CRUD/restart/native backup recovery; empty group creation, rename, moving members, collapse/restart/expand and confirmed/canceled deletion preserving profiles; exact selection restoration, filtering and deletion/restart. First metadata47028872219 and groups47028875195 failed test-control lookup. Editor waits and verified menu lookup paths were reused, with failure screenshots added. No assertion was removed. At fce4fc8, full ARM64 run47029319622 and metadata47029318305, groups47029321557, selection47029324685 are pending. Superseded unexecuted7d jobs were canceled rather than consuming capacity.

The old records-only run47026658930 ended failure with a canceled job containing no steps; it supplies no new test evidence. Existing V11 build remains the verified baseline. Sixteen stale parity rows were reconciled against actual source and executed V11 evidence, retaining live/physical gaps and adapted official flows. No RC designation is made.

### V12.1 recovery

At exact fce4fc8, selection47029324685 and favorites47029319763 passed. Metadata47029318305 and groups47029321557 still failed control lookup. In-memory inspection of their remote screenshots confirmed the collapsed profile disclosure and the open Collapse Group context menu were actually present. New traversal now materializes System Events contents lists before iterating, matching the previously verified helper pattern; no application behavior or assertion was removed.

Full ARM64 run47029319622 stopped at credential scanning, before Swift tests. Inspection found the exact static cookie-warning detection marker in source, with no credential value attached. The marker is now built from two literal fragments; rejection of the constructed marker is explicitly tested. The repository scanner is unchanged, with no source exclusion. New run results remain pending.

The focused independent reviewer confirmed draft selection reconciliation addresses the subsequent-successful-save gap without resurrecting filtered/deleted IDs. Failed-write fault injection remains unexecuted. The reviewer then hit the account usage limit; no extra reviewer or Hermes invocation is attempted.

### V12.1 verified runtime and expanded native checks

Exact0afae89bab275885defdc36d49a2ea2db7f96f17 passed full ARM64 run47051664421:52 XCTest,3 orchestration tests,416-record validation, unchanged credential scan, ad hoc signature, mounted DMG/ZIP/SHA-256 and packaged workspace/restart GUI. Artifact15693104141 remains remote. The app bundle version is0.4.0; the0.4.2 label is the engineering milestone. Hosted sample77,776 KiB resident and0.40% CPU over5.04 seconds is not physical M1, cold-start, peak-memory or thermal evidence.

Metadata47051662479, groups47051665297 and selection47051668344 all passed on exact0afae89, followed by favorites47052132120, Appearance47052135343, normal recovery47052138360 and unreadable recovery47052142172. Snapshot AX-list traversal solved the earlier control lookups without dropping assertions. Five directly supported requirement records now carry these exact unit/native references (76 verified records, not76 unique features).

The additional diagnostic/layout suite at test-onlybda52d9 failed button lookup despite screenshot-visible Export Diagnostics. Name-based fallback at17693f5 also failed; the native listing contained only Settings toolbar buttons. A native accessibility label/identifier is now added to the export control, consistent with other app controls, and direct identifier lookup restored. Narrow-layout assertions executed before the failure, but no overall diagnostic pass is claimed. The subsequent source revision requires a fresh full ARM64 build and focused diagnostic run; the existing0afae89 baseline remains valid.

A bounded independent reviewer was requested after the usage reset to recheck the scanner correction and five evidence promotions. This does not represent whole-product independent acceptance. Remaining supported feature/accessibility gaps and physical/Player/notarization gates remain open; no RC designation or physical testing request is made.

### Public profile metadata and optional avatar implementation

Runtime3848bd0781ab064bb44dd4f632ba18676ebba4c6 is integrated on main without force, after isolated branch verification and focused independent source review. Main run47059768056 passed62 XCTest and3 orchestration tests, unchanged credential scan, registry validation, packaged GUI/restart and package/signature/mounted-DMG/checksum checks. Artifact15696698549 remains remote. The bundle is0.4.0 development;0.4.2 is the engineering milestone. Hosted idle sample78,192 KiB and0.20% CPU over5.04 seconds is not physical hardware or active-image peak measurement.

User-entered public IDs/strict official profile URLs preserve through metadata changes and backups. Model tests reject hostile URLs and invalid atomic imports; native metadata tests verified normalization, restart/recovery, canonical clipboard values and secure masked fields/absent identity menus. Simulated Ctrl-click did not open the context menu; actual screenshots confirmed no menu. Native AXShowMenu on the existing static-text action solved it. Snapshotting a proven-open menu retains all absence assertions without repeated slow global negative searches.

The manual avatar control sends no automatic requests. New provider tests cover fixed requests, matching target/state, narrow CDN URLs, credential-free two-phase reads, rejected hosts and rate limiting. Image tests enforce PNG, one frame, byte and pixel bounds. The existing bounded server transport was extracted without weakening its four original assertions; all passed. Independent review identified same-public-ID owner reuse; the view now keys by local UUID plus public ID, while cancellation/generation guards remain. No further concrete regression was found. This is source review and CI evidence, not independently executed tests, a real avatar read or actual in-flight GUI cancellation proof.

Metadata/privacy47058731255 passed at exact3848bd0. Main regressions favorites47059766210, Appearance47059769536, normal recovery47059772613, unreadable47059776717, groups47059780895 and diagnostics47059787900 passed; selection47059784731 remains queued at this inspection. Production sources are unchanged by subsequent diagnostic-only commits.

Two additional manually dispatched checks are prepared: window-size restoration after normal Command-Q and a single public-thumbnail read/decode for public fixture ID1 through the production client. The latter performs no sign-in, session verification, private account action or Player test and does not run in the default mock test suite. Results remain unclaimed until execution.

Remaining ordinary supported work and broader accessibility/whole-product audit remain open. Multi Roblox, physical M1, live Player and production signing/notarization remain distinct unavailable or unexecuted gates. No RC or complete parity claim is made.


## V13 staged integration — December 4, 2026

Verified runtime97f4b8cbf8e099bea0c6dd4eee1aa83a84ff3481 passed ARM64 run47081572888:66 XCTest and3 orchestration tests,unchanged credential scanning,record validation,ad hoc signature,mounted DMG,ZIP/SHA-256 and packaged startup/restart. Artifact15708465293 is0.4.2 build6. Hosted sample80,240 KiB resident and0.60% CPU over5.03s is not physical M1,cold-start,peak or thermal evidence.

Final metadata47088543970,columns47088547958 and diagnostics47088539617 passed at1aac2f0. Appearance47083828809,normal recovery47083833847,favorites47084532218,groups47084537984,selection47084542458 and unreadable recovery47084547316 also passed at identical application source. Later differences are tests/workflows/records only. PathTextField identification and bounded file-panel/input/enabled-confirmation/file-creation checks remain intact.

TaskV12-506 is narrowly hosted VERIFIED; broad REQ-ACC-006 remains PLANNED. Registry counts remain416 overlapping records:193 planned,109 implemented,79 verified,13 adapted,18 blocked,4 restricted. Source review resolved stale Job ID association before tests. No actual server availability,join or authenticated identity is established. Exact-main integration CI follows the guarded fast-forward; no result is claimed before it finishes. Release candidate remains OPEN. Physical M1 and live Player are NOT RUN; Multi Roblox is BLOCKED. A narrow-layout capture remains queued for bounds review,not certified visually complete.


## V13 manual update checking — December 4, 2026

Runtime1e37043 passed71 XCTest+3 orchestration and full ARM64 workflow47238511816; artifact15790176044 contains0.4.2 build7 app/DMG/ZIP/SHA-256. The explicitly enabled packaged live GUI check passed the actual no-stable-release state,with accessible status,manual action availability and separate development-build navigation. Screenshot15789921547 was inspected. Other release outcomes and hostile inputs are covered by focused source/model tests; no stable release was fabricated or published. Original transport assertions remained unchanged. Independent focused review found no blocker and executed no tests. Hosted sample79,792 KiB and0.20% CPU over5.08s is not physical M1,cold-start,peak or thermal evidence. No Swift-style compiler warning lines were found; GitHub action dependencies emitted Node deprecation notices.

Two narrow update-check records are VERIFIED; counts are416 overlapping records:191 planned,109 implemented,81 verified,13 adapted,18 blocked,4 restricted. Broad verified binary download/installation,notarization,physical M1/live Player and final whole-product audit are not completed. Narrow workspace bounds and public-server GUI remain next engineering tasks. RC stays OPEN.


## V13 narrow workspace correction — December 4, 2026

Runtime59fc962 passed71 XCTest+3 orchestration and full ARM6447245484857/artifact15794086764. Whole-control wrapping corrects measured Remove truncation and multiline privacy labels. Test-only85c5236 native diagnostics47246153564/artifact15795055169 passed650/700widths,actual650×452minimumouterwindow and pointer700; screenshots inspected readable. Native columns47246156973/artifact15794412571 passed preserved selection/edit/filter/keyboard/privacy/copy/restart/theme behavior and header resize155→185. Focused source review found no blocker and executed no tests. Details:docs/WORKSPACE_LAYOUT.md.

One narrow resizing record is VERIFIED. Registry416 overlapping records:190 planned,109 implemented,82 verified,13 adapted,18 blocked,4 restricted. Public-server GUI,broader accessibility and final independent whole-product review remain open. RC stays OPEN; physical M1/live Player NOT RUN and Multi Roblox BLOCKED/NOT DELIVERED.


## V13 integrated security and utilities checkpoint

Shared credential-field validation correction7de4faa passed75 XCTest+3 orchestration and full ARM6447250195673/artifact15800945396,plus native metadata47250194592 and unreadable47250198001. Independent source reviewer rechecked the fixed P2 finding;see docs/SECURITY_AUDIT_V13.md. Native public-server47248832680 passed actual varied sorting/filtering/copy/refresh/pagination at source-equivalentb9b5c45;artifact15799915003 visually inspected. Metadata JSON template tested through real model merge. Registry416 overlapping records:188planned,109implemented,84verified,13adapted,18blocked,4restricted.

Column reorder/recent sorting native extensions are still under investigation. Verified release download/integrity and remaining ordinary settings are real supported gaps;RC stays OPEN. Physical M1/live Player NOT RUN,Multi Roblox BLOCKED/NOT DELIVERED,package ad hoc/not notarized. Exact merged-main validation follows push; no passing result claimed in advance.


## V13 verified updater and ordering integration

Runtime17afb004/test-onlyc6b8123 passed82 XCTest+3 orchestration,ARM64/package integrity,workspace/restart and explicit live no-stable-release UI47255614305;artifact15804755288,capture15804165500 inspected. Bounded explicit asset download,SHA-256/quarantine/staged save and cancellation are tested synthetically;actual published-asset/CDN/native Save interaction remains unverified. Source review found no blocker and executed no tests. Native column reorder47252965029 and adapted browser-handoff sorting47253715757 passed. Registry416:186 planned,110 implemented,84 verified,14 adapted,18 blocked,4 restricted. Remaining ordinary settings and final audit keep RC OPEN. Physical M1/live Player NOTRUN;Multi Roblox BLOCKED/NOTDELIVERED.

## V14 supported integration — December4,2026

Source d28fd4b107067eeb87e23ac520731d8dfb3f1e63 (0.4.2 build14) passed [full ARM64 47284690775](https://github.com/gilronald14/Account-Manger-for-MAC/actions/runs/47284690775):87XCTest+3orchestration,records/resume,credential scan,ARM64/ad hoc app,mountedDMG/ZIP/SHA andpackagedworkspace/restart;[artifact15817716137](https://github.com/gilronald14/Account-Manger-for-MAC/actions/runs/47284690775/artifacts/15817716137). Hosted sample79,680KiB resident,.20%CPU/5.05s;notphysical/cold/peak/thermal evidence.

[Behavior47284709186](https://github.com/gilronald14/Account-Manger-for-MAC/actions/runs/47284709186) passed off-defaultoptins,privacy-preservingappearance-onlyreset,AccountControlglobalreset,opt-infixedlog/clear,date/image/inactivity/shuffle,persistence andreset acrossnormalrestarts. [Utilities47284705063](https://github.com/gilronald14/Account-Manger-for-MAC/actions/runs/47284705063) passed exactdescriptionappend,selected/groupnativeSave,host-parsedJSONscope andtworestarts;capture15816994134 inspected. [Diagnostics47284713019](https://github.com/gilronald14/Account-Manger-for-MAC/actions/runs/47284713019) passed650/700bounds,wholemenus/five-fieldJSONSave andexplicitpublicAPIrequest(success). Earlier NSAlert identifier-only testfailure was corrected using verifieddialog/focusedtextfield;exactfunctional assertions retained.

Independent source reviews covered research/security/metadata/layout/settings andfoundno remainingblocker aftercorrections;reviewerexecutednotests. [Behavior limits](docs/BEHAVIOR_PREFERENCES.md),[upstream API parity](docs/UPSTREAM_API_PARITY.md),[five-project feasibility](docs/MULTI_ROBLOX_FEASIBILITY.md) document precise scope. No third-party application installed/executed/copied;no Windowsproject/artifactfiles orconfigurationchanges.

Registry416 overlappingrecords:161planned,124implemented,85verified,23adapted,19blocked,4restricted. Historical broad/atomic reconciliation andwhole-productaccessibility remainopen. Exact integrated-main CI follows push;no passing result claimed in advance. **RC OPEN; Multi Roblox BLOCKED/NOT DELIVERED; physical M1/live Player NOT RUN; OSloginapproval/nextlogin andnotificationpermission/delivery NOT RUN; actualpublishedasset/CDN/nativeSave E2E unverified; ad hoc/notnotarized.** No stable release published orfullWindowsparity claimed.
