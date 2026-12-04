# Release candidate gates

These 25 gates track supported-scope readiness separately from physical acceptance and original Windows parity. The release candidate remains OPEN. Counts in REQUIREMENTS.yaml are records, not completed features.

| Gate | State | Evidence and remaining work |
| --- | --- | --- |
| RC01 · Upstream inventory | Audited | UPSTREAM_AUDIT.md and FEATURE_PARITY_MATRIX.md retain the upstream inventory and scope decisions. |
| RC02 · Requirements traceability | Partial | 416 records: 191 planned, 109 implemented, 81 verified, 13 adapted, 18 blocked, 4 restricted. Several records overlap. V9 verified records now have required source/test references; full historical atomic reconciliation remains open. |
| RC03 · Account management | Partial | Profile CRUD, duplicate rejection, description reopen and account/group ordering have hosted evidence. Custom-field CRUD/restart/native backup recovery, empty group creation/rename/member move/collapse/expand/confirmed deletion and persistent selection passed at3848bd0. Public metadata, manual selected-profile avatar and resizable/hidden columns have later hosted proof; saved public Job ID metadata now has66-test/native proof; broad authorization and accessibility remain open. |
| RC04 · Authentication and switching | Adapted | Official browser sign-in and account-switcher routing only. Actual authentication and owner-registered OAuth remain separate. |
| RC05 · Game launching | Adapted | Official public experience and private invitation handoff; selected local metadata is not Player identity. Real Player joining and Multi Roblox remain unverified/blocked. |
| RC06 · Game utilities | Partial | Cookie-free public-server parsing, opaque pagination and bounded requests are integrated. Actual provider availability and transport failure GUI coverage remain separate. |
| RC07 · Process monitoring | Partial | Read-only signed-application observation and activation; model tests do not verify live Player lifecycle or identity. |
| RC08 · Account Control | Partial | Packaged GUI opens/dismisses the panel. Local selection, browser handoff and OS observation remain distinct; live Player interaction is not verified. |
| RC09 · Settings and themes | Hosted verified; broader variants open | Appearance, theme file round trip, rejected future theme and reset passed in47059769536 at3848bd0. Full picker/VoiceOver variants remain open. |
| RC10 · Storage and recovery | Hosted verified; physical open | Four real Keychain tests plus47059776717 verify original bytes, stale rejection, archive failure, invalid/cancel preservation, explicit restore and restart. Normal-user access/upgrades remain open. |
| RC11 · Independent security | Focused source reviewed; remaining scope open | One independent reviewer rechecked recovery and isolated DEBUG hooks without a confirmed data-loss defect. Physical authorization and final whole-product audit remain open; dates and transport additions were source reviewed. |
| RC12 · Roblox regulation | Reviewed with limitation | ROBLOX_COMPLIANCE.md, reviewed November 30, 2026. V10 changes local UI only. No new Player integration enabled; recheck applicable sources before stable release. |
| RC13 · Integrated GUI | Passing3848bd0 checkpoint; broader gaps open | Appearance47059769536, normal recovery47059772613, favorites47059766210, unreadable47059776717 and three lifecycle suites passed at3848bd0. Full accessibility and untested workflows remain separate. |
| RC14 · Unit tests | Passing checkpoint | 66 XCTest passed in47081572888 at97f4b8c, including selection and metadata validation cases. |
| RC15 · Integration tests | Hosted passing; physical open | Actual Keychain recovery and GUI suites passed. Physical Keychain and browser-to-Player checks remain open. |
| RC16 · Regression | Passing checkpoint | 62 XCTest,3 orchestration tests and packaged workspace/restart GUI passed at3848bd0; all seven native suites passed. |
| RC17 · Hosted macOS | Passing checkpoint | 47077882212 passed on hosted macOS ARM64 at3b70c07; not physical M1 evidence. |
| RC18 · ARM64 | Passing checkpoint | Native runner/executable architecture and packaged app verified by full ARM64 workflow. |
| RC19 · Performance | Hosted sample; physical open | Run47077882212 sampled packaged REA at79,360 KiB resident and0.20% CPU over5.05 seconds. This is not cold-start, peak-memory, thermal or M1 measurement. Prior 100-profile model benchmark remains in PERFORMANCE_REPORT.md. |
| RC20 · Package and DMG | Passing checkpoint | 47081572888 verified0.4.2 build6 ARM64 ad hoc app,mounted DMG and ZIP; artifact15708465293. Not notarized. |
| RC21 · Checksums | Passing checkpoint | SHA-256/package integrity passed at3848bd0 in hosted CI; no app artifacts downloaded onto Windows drives. |
| RC22 · Documentation | Updated; final handoff open | Recovery guide now describes preservation and explicit confirmation; exact final package references and remaining supported features still need finalization. |
| RC23 · GitHub synchronization | Checkpoint verified | Incremental non-force pushes preserve history. Verify final remote head and tested source/artifact revision before handoff. |
| RC24 · Independent final audit | Partial | Independent focused source review and fix recheck completed; full requirements/functional release audit is not complete. Hermes declined a later storage review due exhausted credits; no billing changes made. |
| RC25 · Ordinary unblocked defects | Open | The two V11 regressions are fixed. Transport and local date tests passed. Broader supported requirements and historical traceability keep release readiness open. |

Physical M1 testing, actual Roblox Player integration and sleep/wake/thermal behavior remain NOT RUN. Multi Roblox remains BLOCKED. Refer to BLOCKERS.md and the canonical task queue.

## V12.1 verified checkpoint

Runtime3848bd0781ab064bb44dd4f632ba18676ebba4c6 passed full ARM64 run47059768056 (62 XCTest and3 orchestration tests); artifact15696698549 contains the ZIP, DMG and SHA-256 manifest. Metadata47058731255, groups47059780895 and selection47059784731 passed, followed by all four V11 regressions listed above.

The credential scanner remains unchanged. Only a static detection marker representation changed, with explicit rejection tests. The focused source reviewer previously verified selection-save reconciliation; failed-write fault injection was not executed. Later test-only diagnostic/layout commits do not change the packaged application. Physical M1, live Roblox Player, notarization, broader accessibility and final whole-product audit remain open. Multi Roblox remains BLOCKED; this is not RC acceptance.

V12 public metadata and manual selected-profile avatar preview are integrated at3848bd0 with full62-test ARM64 proof. Native metadata/clipboard/masking/avatar-control47058731255 passed; all seven main integrated regressions passed, including selection47059784731. A focused reviewer checked the bounded network extraction, strict image destinations, decode bounds and owner/public-ID lifecycle key without another concrete regression. This is not whole-product certification or deterministic in-flight GUI cancellation proof. Normal-quit window restoration47062300866 and a read-only public thumbnail smoke47062304971 passed at test-only1890555 (same app source3848bd0). The latter decoded15250bytes at150x150 and proves no auth/Player behavior. RC02/RC13/RC24/RC25 remain open, including broader accessibility and remaining supported-scope gaps.

## Integrated native columns and public avatar

App source3b70c07 passed full ARM64 run47077882212 (63 XCTest +3 orchestration), artifact15703669694. Test-only6aa092b native columns47078630171 passed actual header drag155→185, exact restart width, saved visibility/mode, keyboard/edit/filter/masking/group-copy and Light/Dark custom theme screenshots. Avatar-ui47077884310 at3b70c07 passed explicit real public ID1 previews, labeled decoded image, same-ID local owner reset, loaded-image masking and no-auto-image restarts. A focused reviewer read exact source/assertions/logs and supported three narrow hosted VERIFIED records; root visually inspected captures. No tests were executed by the reviewer. Earlier failed runs remain documented in the task queue/checkpoint history; assertions were preserved while menu mark handling and native pointer input replaced invalid automation assumptions. Main integration regressions will run at the exact pushed revision. RC02/RC13/RC24/RC25 remain OPEN; no all-row avatar, deterministic GUI in-flight cancellation, column reorder dragging, whole VoiceOver, physical M1 or live Player proof is claimed.

## V13 current checkpoint

Runtime97f4b8c passed66 XCTest+3 orchestration and full ARM64 packaging47081572888/artifact15708465293. All eight native regression suites plus columns passed at identical app source; final metadata47088543970,columns47088547958 and diagnostics47088539617 passed at test-only1aac2f0. Integration records follow in CHECKPOINT.yaml. Stable release checking,recorded narrow-layout bounds review,broader public-server GUI/accessibility and independent final audit remain open; no RC designation or physical acceptance request is justified yet.

## Manual update-check checkpoint

1e37043 passed71 XCTest+3 orchestration and ARM6447238511816,artifact15790176044 (0.4.2 build7). Explicit packaged native checking correctly handled the live404/no-stable-release case; source/model tests cover version precedence,hostile destinations,other HTTP outcomes and old consumer mappings. Focused source review found no blocker. This closes two narrow checking records,not the broad download/integrity/install system. Narrow-layout bounds,broader server GUI/accessibility and final audit still keep RC02/RC13/RC24/RC25 open. Physical M1/live Player remain NOT RUN; Multi Roblox remains BLOCKED.


## V13 narrow workspace correction — December 4, 2026

Runtime59fc962 passed71 XCTest+3 orchestration and full ARM6447245484857/artifact15794086764. Whole-control wrapping corrects measured Remove truncation and multiline privacy labels. Test-only85c5236 native diagnostics47246153564/artifact15795055169 passed650/700widths,actual650×452minimumouterwindow and pointer700; screenshots inspected readable. Native columns47246156973/artifact15794412571 passed preserved selection/edit/filter/keyboard/privacy/copy/restart/theme behavior and header resize155→185. Focused source review found no blocker and executed no tests. Details:docs/WORKSPACE_LAYOUT.md.

One narrow resizing record is VERIFIED. Registry416 overlapping records:190 planned,109 implemented,82 verified,13 adapted,18 blocked,4 restricted. Public-server GUI,broader accessibility and final independent whole-product review remain open. RC stays OPEN; physical M1/live Player NOT RUN and Multi Roblox BLOCKED/NOT DELIVERED.


## V13 integrated security and utilities checkpoint

Shared credential-field validation correction7de4faa passed75 XCTest+3 orchestration and full ARM6447250195673/artifact15800945396,plus native metadata47250194592 and unreadable47250198001. Independent source reviewer rechecked the fixed P2 finding;see docs/SECURITY_AUDIT_V13.md. Native public-server47248832680 passed actual varied sorting/filtering/copy/refresh/pagination at source-equivalentb9b5c45;artifact15799915003 visually inspected. Metadata JSON template tested through real model merge. Registry416 overlapping records:188planned,109implemented,84verified,13adapted,18blocked,4restricted.

Column reorder/recent sorting native extensions are still under investigation. Verified release download/integrity and remaining ordinary settings are real supported gaps;RC stays OPEN. Physical M1/live Player NOT RUN,Multi Roblox BLOCKED/NOT DELIVERED,package ad hoc/not notarized. Exact merged-main validation follows push; no passing result claimed in advance.
