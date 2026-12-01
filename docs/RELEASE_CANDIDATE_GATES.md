# Release candidate gates

These 25 gates track supported-scope readiness separately from physical acceptance and original Windows parity. The release candidate remains OPEN. Counts in REQUIREMENTS.yaml are records, not completed features.

| Gate | State | Evidence and remaining work |
| --- | --- | --- |
| RC01 · Upstream inventory | Audited | UPSTREAM_AUDIT.md and FEATURE_PARITY_MATRIX.md retain the upstream inventory and scope decisions. |
| RC02 · Requirements traceability | Partial | 416 records: 218 planned, 109 implemented, 54 verified, 13 adapted, 18 blocked, 4 restricted. Several records overlap. V9 verified records now have required source/test references; full historical atomic reconciliation remains open. |
| RC03 · Account management | Partial | Profile CRUD, duplicate rejection, description reopen and account/group ordering have hosted evidence. Custom-field and full group lifecycle GUI coverage remain open. |
| RC04 · Authentication and switching | Adapted | Official browser sign-in and account-switcher routing only. Actual authentication and owner-registered OAuth remain separate. |
| RC05 · Game launching | Adapted | Official public experience and private invitation handoff; selected local metadata is not Player identity. Real Player joining and Multi Roblox remain unverified/blocked. |
| RC06 · Game utilities | Partial | Cookie-free public-server parsing, opaque pagination and bounded requests are integrated. Actual provider availability and transport failure GUI coverage remain separate. |
| RC07 · Process monitoring | Partial | Read-only signed-application observation and activation; model tests do not verify live Player lifecycle or identity. |
| RC08 · Account Control | Partial | Packaged GUI opens/dismisses the panel. Local selection, browser handoff and OS observation remain distinct; live Player interaction is not verified. |
| RC09 · Settings and themes | In progress | V9 masking/reset persistence passed. V10 profile palettes, native theme export/import and appearance restart/reset passed in 46666633093. Dark screenshot review led to a native section-header foreground fix. Error-confirmation and modal-command regression checks are pending. Native controls retain macOS colors. |
| RC10 · Storage and recovery | Hosted verified; physical open | Keychain recovery and stale-save tests, bounded file imports and native backup recovery passed. Normal login Keychain/app-update behavior on the physical Mac remains open. |
| RC11 · Independent security | Source review completed; runtime limits open | V10 independent read-only review covered storage, backup, theme, URLs and public networking. Two palette findings were corrected and source rechecked at 5f35705. No security certification or independent test execution is implied. Transport-level redirect/byte-limit tests and physical Keychain checks remain open. |
| RC12 · Roblox regulation | Reviewed with limitation | ROBLOX_COMPLIANCE.md, reviewed November 30, 2026. V10 changes local UI only. No new Player integration enabled; recheck applicable sources before stable release. |
| RC13 · Integrated GUI | Partial | V9 recovery/Settings run 46656152825. V10 native keyboard create/save/cancel/search/selection/edit passed within run 46664536925, which later failed an Appearance assertion. Appearance persistence and native theme file round trip remain pending. |
| RC14 · Unit tests | Passing checkpoint | 38 XCTest cases passed in full ARM64 run 46664344941 at 5f35705. Final integrated revision still needs verification. |
| RC15 · Integration tests | Partial | Hosted Keychain and native recovery tests pass; physical Keychain and browser-to-Player integration remain open. |
| RC16 · Regression | Passing checkpoint | 38 XCTest and 3 orchestration tests plus packaged workspace GUI passed at 5f35705. Final revision still needs verification. |
| RC17 · Hosted macOS | Passing checkpoint | Run 46664344941 at 5f35705 passed. Hosted execution is not physical M1 evidence. |
| RC18 · ARM64 | Passing checkpoint | Native runner/executable architecture and packaged app verified by full ARM64 workflow. |
| RC19 · Performance | Hosted sample; physical open | Run 46664344941 sampled packaged REA at 77,520 KiB resident and 0.00% CPU over 5.06 seconds. This is not cold-start, peak-memory, thermal or M1 measurement. Prior 100-profile model benchmark remains in PERFORMANCE_REPORT.md. |
| RC20 · Package and DMG | Passing checkpoint | Ad hoc signed app, mounted DMG payload and ZIP checks passed in run 46664344941. Final candidate package is pending; production notarization is not authorized/configured. |
| RC21 · Checksums | Passing checkpoint | SHA-256 generation and package checks passed in hosted CI; no V10 artifact downloaded onto Windows. |
| RC22 · Documentation | In progress | Acceptance guide checksum command and Gatekeeper guidance corrected. Theme/keyboard instructions and final exact artifact references remain to be finalized. |
| RC23 · GitHub synchronization | Checkpoint verified | Incremental non-force pushes preserve history. Verify final remote head and tested source/artifact revision before handoff. |
| RC24 · Independent final audit | Partial | Independent focused source review and fix recheck completed; full requirements/functional release audit is not complete. Hermes declined a later storage review due exhausted credits; no billing changes made. |
| RC25 · Ordinary unblocked defects | Open | Appearance test is unresolved. Broader supported requirements and GUI gaps above remain; do not request final acceptance or declare RC readiness yet. |

Physical M1 testing, actual Roblox Player integration and sleep/wake/thermal behavior remain NOT RUN. Multi Roblox remains BLOCKED. Refer to BLOCKERS.md and the canonical task queue.
