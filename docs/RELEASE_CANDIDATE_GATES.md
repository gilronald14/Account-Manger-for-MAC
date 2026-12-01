# Release candidate gates

Physical Mac acceptance is tracked separately from hosted results. These gates are evaluated for the exact integrated revision. The internal build remains a development build until the required open gates are resolved.

| Gate | Current state | Evidence or missing work |
| --- | --- | --- |
| RC01 · Upstream inventory | Audited | UPSTREAM_AUDIT.md and FEATURE_PARITY_MATRIX.md |
| RC02 · Atomic requirements | Partial | 416 records include the V3 RC gates and additional historical and V4 atomic entries for workspace, utilities, observation, settings, backup, networking and testing. Full historical atomic decomposition continues. |
| RC03–RC10 · Supported product subsystems | Integration in progress | Account workspace, official browser, public servers, read-only process observation, settings and hardened storage are integrated. Some original utilities and end-to-end checks remain open. |
| RC11 · Independent security | Partial | V3_SECURITY_REVIEW.md records source review and mitigations. Exact login Keychain, stale-save and real Player checks remain open. |
| RC12 · Roblox regulation | Reviewed with limitation | ROBLOX_COMPLIANCE.md and MULTI_ROBLOX_FEASIBILITY.md. Concurrent production play remains unavailable. |
| RC13 · Integrated GUI | Partial | Run 46356859107 observed the main window, opened and dismissed Account Control and exercised profile creation with alias, group-assigned creation, search filtering, username masking, the backup export confirmation, the Settings window and the browser menu. Row-selection-gated editor and removal interactions are NOT RUN on the hosted runner and reserved for physical acceptance. |
| RC14–RC18 · Unit, integration, regression, hosted macOS and ARM64 | Partial | Run 46550727122 passed 35 XCTest cases, three orchestration tests, packaged startup and workspace GUI flows at 5ccd2cd, including duplicate rejection and favorite validation. Live-play integration remains distinct. |
| RC19 · Performance | Partial | Hosted 100-profile model decode/search averaged about 0.001 seconds. Actual M1 memory, CPU and thermal measurements remain open. |
| RC20–RC21 · Package and checksums | CI gate | Run 46550727122 verified ARM64, ad hoc signature, mounted DMG payload and SHA-256. Downloaded ZIP and DMG hashes matched. |
| RC22 · User documentation | Partial | USER_GUIDE.md documents current supported workflows and FINAL_USER_ACCEPTANCE_TEST.md carries the physical acceptance steps. Final installation and troubleshooting polish happens at sign-off. |
| RC23 · GitHub synchronization | CI checkpoint | Verify the exact source and commit before acceptance. |
| RC24 · Independent final audit | Open | Independent interim audit exists. Final acceptance audit is pending. |
| RC25 · No remaining known unblocked defects | Open | Known open items are physical M1 validation, notarization credentials, Multi Roblox support and row-selection GUI coverage. Triage is recorded in this table and orchestration/TASK_QUEUE.yaml. |
