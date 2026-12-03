# Release candidate gates

These 25 gates track supported-scope readiness separately from physical acceptance and original Windows parity. The release candidate remains OPEN. Counts in REQUIREMENTS.yaml are records, not completed features.

| Gate | State | Evidence and remaining work |
| --- | --- | --- |
| RC01 · Upstream inventory | Audited | UPSTREAM_AUDIT.md and FEATURE_PARITY_MATRIX.md retain the upstream inventory and scope decisions. |
| RC02 · Requirements traceability | Partial | 416 records: 195 planned, 110 implemented, 76 verified, 13 adapted, 18 blocked, 4 restricted. Several records overlap. V9 verified records now have required source/test references; full historical atomic reconciliation remains open. |
| RC03 · Account management | Partial | Profile CRUD, duplicate rejection, description reopen and account/group ordering have hosted evidence. Custom-field CRUD/restart/native backup recovery, empty group creation/rename/member move/collapse/expand/confirmed deletion and persistent selection passed at3848bd0. Optional avatar/structured identity and broader accessibility remain open. |
| RC04 · Authentication and switching | Adapted | Official browser sign-in and account-switcher routing only. Actual authentication and owner-registered OAuth remain separate. |
| RC05 · Game launching | Adapted | Official public experience and private invitation handoff; selected local metadata is not Player identity. Real Player joining and Multi Roblox remain unverified/blocked. |
| RC06 · Game utilities | Partial | Cookie-free public-server parsing, opaque pagination and bounded requests are integrated. Actual provider availability and transport failure GUI coverage remain separate. |
| RC07 · Process monitoring | Partial | Read-only signed-application observation and activation; model tests do not verify live Player lifecycle or identity. |
| RC08 · Account Control | Partial | Packaged GUI opens/dismisses the panel. Local selection, browser handoff and OS observation remain distinct; live Player interaction is not verified. |
| RC09 · Settings and themes | Hosted verified; broader variants open | Appearance, theme file round trip, rejected future theme and reset passed in47052135343 at3848bd0. Full picker/VoiceOver variants remain open. |
| RC10 · Storage and recovery | Hosted verified; physical open | Four real Keychain tests plus47052142172 verify original bytes, stale rejection, archive failure, invalid/cancel preservation, explicit restore and restart. Normal-user access/upgrades remain open. |
| RC11 · Independent security | Focused source reviewed; remaining scope open | One independent reviewer rechecked recovery and isolated DEBUG hooks without a confirmed data-loss defect. Physical authorization and final whole-product audit remain open; dates and transport additions were source reviewed. |
| RC12 · Roblox regulation | Reviewed with limitation | ROBLOX_COMPLIANCE.md, reviewed November 30, 2026. V10 changes local UI only. No new Player integration enabled; recheck applicable sources before stable release. |
| RC13 · Integrated GUI | Passing 0afae89 checkpoint; broader gaps open | Appearance47052135343, normal recovery47052138360, favorites47052132120, unreadable47052142172 and three lifecycle suites passed at3848bd0. Full accessibility and untested workflows remain separate. |
| RC14 · Unit tests | Passing checkpoint | 62 XCTest passed in47059768056 at3848bd0, including selection and metadata validation cases. |
| RC15 · Integration tests | Hosted passing; physical open | Actual Keychain recovery and GUI suites passed. Physical Keychain and browser-to-Player checks remain open. |
| RC16 · Regression | Passing checkpoint | 62 XCTest,3 orchestration tests and packaged workspace/restart GUI passed at3848bd0; all seven native suites passed. |
| RC17 · Hosted macOS | Passing checkpoint | 47059768056 passed on hosted macOS ARM64 at3848bd0; not physical M1 evidence. |
| RC18 · ARM64 | Passing checkpoint | Native runner/executable architecture and packaged app verified by full ARM64 workflow. |
| RC19 · Performance | Hosted sample; physical open | Run47059768056 sampled packaged REA at78,192 KiB resident and0.20% CPU over5.04 seconds. This is not cold-start, peak-memory, thermal or M1 measurement. Prior 100-profile model benchmark remains in PERFORMANCE_REPORT.md. |
| RC20 · Package and DMG | Passing checkpoint | 47059768056 verified ARM64 ad hoc app, mounted DMG and ZIP; artifact15696698549. Not notarized. |
| RC21 · Checksums | Passing checkpoint | SHA-256/package integrity passed at3848bd0 in hosted CI; no app artifacts downloaded onto Windows drives. |
| RC22 · Documentation | Updated; final handoff open | Recovery guide now describes preservation and explicit confirmation; exact final package references and remaining supported features still need finalization. |
| RC23 · GitHub synchronization | Checkpoint verified | Incremental non-force pushes preserve history. Verify final remote head and tested source/artifact revision before handoff. |
| RC24 · Independent final audit | Partial | Independent focused source review and fix recheck completed; full requirements/functional release audit is not complete. Hermes declined a later storage review due exhausted credits; no billing changes made. |
| RC25 · Ordinary unblocked defects | Open | The two V11 regressions are fixed. Transport and local date tests passed. Broader supported requirements and historical traceability keep release readiness open. |

Physical M1 testing, actual Roblox Player integration and sleep/wake/thermal behavior remain NOT RUN. Multi Roblox remains BLOCKED. Refer to BLOCKERS.md and the canonical task queue.

## V12.1 verified checkpoint

Runtime0afae89bab275885defdc36d49a2ea2db7f96f17 passed full ARM64 run47059768056 (62 XCTest and3 orchestration tests); artifact15696698549 contains the ZIP, DMG and SHA-256 manifest. Metadata47051662479, groups47051665297 and selection47051668344 passed, followed by all four V11 regressions listed above.

The credential scanner remains unchanged. Only a static detection marker representation changed, with explicit rejection tests. The focused source reviewer previously verified selection-save reconciliation; failed-write fault injection was not executed. Later test-only diagnostic/layout commits do not change the packaged application. Physical M1, live Roblox Player, notarization, broader accessibility and final whole-product audit remain open. Multi Roblox remains BLOCKED; this is not RC acceptance.

V12 public metadata and manual selected-profile avatar preview are integrated at3848bd0 with full62-test ARM64 proof. Native metadata/clipboard/masking/avatar-control47058731255 passed; six main integrated regressions passed, selection47059784731 is queued at the last inspection. A focused reviewer checked the bounded network extraction, strict image destinations, decode bounds and owner/public-ID lifecycle key without another concrete regression. This is not whole-product certification or live/in-flight image proof. Window restoration and a read-only public thumbnail smoke remain under separate manual checks. RC02/RC13/RC24/RC25 remain open, including ordinary column/layout and broader accessibility gaps.
