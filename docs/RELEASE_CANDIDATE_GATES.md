# Release candidate gates

These 25 gates track supported-scope readiness separately from physical acceptance and original Windows parity. The release candidate remains OPEN. Counts in REQUIREMENTS.yaml are records, not completed features.

| Gate | State | Evidence and remaining work |
| --- | --- | --- |
| RC01 · Upstream inventory | Audited | UPSTREAM_AUDIT.md and FEATURE_PARITY_MATRIX.md retain the upstream inventory and scope decisions. |
| RC02 · Requirements traceability | Partial | 416 records: 216 planned, 109 implemented, 56 verified, 13 adapted, 18 blocked, 4 restricted. Several records overlap. V9 verified records now have required source/test references; full historical atomic reconciliation remains open. |
| RC03 · Account management | Partial | Profile CRUD, duplicate rejection, description reopen and account/group ordering have hosted evidence. Custom-field and full group lifecycle GUI coverage remain open. |
| RC04 · Authentication and switching | Adapted | Official browser sign-in and account-switcher routing only. Actual authentication and owner-registered OAuth remain separate. |
| RC05 · Game launching | Adapted | Official public experience and private invitation handoff; selected local metadata is not Player identity. Real Player joining and Multi Roblox remain unverified/blocked. |
| RC06 · Game utilities | Partial | Cookie-free public-server parsing, opaque pagination and bounded requests are integrated. Actual provider availability and transport failure GUI coverage remain separate. |
| RC07 · Process monitoring | Partial | Read-only signed-application observation and activation; model tests do not verify live Player lifecycle or identity. |
| RC08 · Account Control | Partial | Packaged GUI opens/dismisses the panel. Local selection, browser handoff and OS observation remain distinct; live Player interaction is not verified. |
| RC09 · Settings and themes | Hosted verified; broader variants open | Appearance, theme file round trip, rejected future theme and reset passed in 47017041146 at c2cfcab4. Full picker/VoiceOver variants remain open. |
| RC10 · Storage and recovery | Hosted verified; physical open | Four real Keychain tests plus 47016513083 verify original bytes, stale rejection, archive failure, invalid/cancel preservation, explicit restore and restart. Normal-user access/upgrades remain open. |
| RC11 · Independent security | Focused source reviewed; remaining scope open | One independent reviewer rechecked recovery and isolated DEBUG hooks without a confirmed data-loss defect. Physical authorization and final whole-product audit remain open; transport expansion is under verification. |
| RC12 · Roblox regulation | Reviewed with limitation | ROBLOX_COMPLIANCE.md, reviewed November 30, 2026. V10 changes local UI only. No new Player integration enabled; recheck applicable sources before stable release. |
| RC13 · Integrated GUI | Passing c2 checkpoint; broader gaps open | Appearance47017041146, normal recovery47017044673, favorites47016514700 and unreadable recovery47016513083 all passed at c2cfcab4. Full accessibility and untested workflows remain separate. |
| RC14 · Unit tests | Passing checkpoint | 42 XCTest passed in 47016514662 at c2cfcab4. Four transport cases are being verified at 885d295. |
| RC15 · Integration tests | Hosted passing; physical open | Actual Keychain recovery and GUI suites passed. Physical Keychain and browser-to-Player checks remain open. |
| RC16 · Regression | Passing checkpoint | 42 XCTest, 3 orchestration tests and packaged workspace GUI passed at c2cfcab4. Final transport-expanded revision remains under verification. |
| RC17 · Hosted macOS | Passing checkpoint | 47016514662 passed on hosted macOS at c2cfcab4; not physical M1 evidence. |
| RC18 · ARM64 | Passing checkpoint | Native runner/executable architecture and packaged app verified by full ARM64 workflow. |
| RC19 · Performance | Hosted sample; physical open | Run 46664344941 sampled packaged REA at 77,520 KiB resident and 0.00% CPU over 5.06 seconds. This is not cold-start, peak-memory, thermal or M1 measurement. Prior 100-profile model benchmark remains in PERFORMANCE_REPORT.md. |
| RC20 · Package and DMG | Passing checkpoint | 47016514662 verified ARM64 ad hoc app, mounted DMG and ZIP; artifact15676941523. Final transport-expanded package is pending. Not notarized. |
| RC21 · Checksums | Passing checkpoint | SHA-256/package integrity passed at c2cfcab4 in hosted CI; no app artifacts downloaded onto Windows drives. |
| RC22 · Documentation | Updated; final handoff open | Recovery guide now describes preservation and explicit confirmation; exact final package references and remaining supported features still need finalization. |
| RC23 · GitHub synchronization | Checkpoint verified | Incremental non-force pushes preserve history. Verify final remote head and tested source/artifact revision before handoff. |
| RC24 · Independent final audit | Partial | Independent focused source review and fix recheck completed; full requirements/functional release audit is not complete. Hermes declined a later storage review due exhausted credits; no billing changes made. |
| RC25 · Ordinary unblocked defects | Open | The two V11 regressions are fixed. Redirect transport verification, local profile dates and remaining supported requirements keep release readiness open. |

Physical M1 testing, actual Roblox Player integration and sleep/wake/thermal behavior remain NOT RUN. Multi Roblox remains BLOCKED. Refer to BLOCKERS.md and the canonical task queue.

## V11 verified checkpoint

At c2cfcab4, full run47016514662 passed42 Swift and3 orchestration tests; artifact15676941523 contains the ARM64 app ZIP, DMG and manifest. Favorites47016514700, Appearance47017041146, normal recovery47017044673 and unreadable recovery47016513083 passed at this exact revision. These supersede earlier pending GUI notes above.

RC10/RC11 now have actual protected-byte, stale-recovery, archive-add failure and explicit GUI confirmation/cancel/invalid-input evidence. A separate source reviewer found no confirmed recovery defect. Normal-user Keychain authorization/upgrades and live Player remain physical gates. RC13 retains broader accessibility/interaction gaps. RC14–RC21 have a verified42-test checkpoint, while transport expansion at885d295 is pending. RC02/RC24/RC25 remain open: overlapping historical traceability and real supported gaps, including local profile timestamps, are unfinished. Do not label the build an RC.
