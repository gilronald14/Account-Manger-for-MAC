# Release candidate gates

Physical Mac acceptance is tracked separately from hosted results. These gates are evaluated for the exact integrated revision. The internal build remains a development build until the required open gates are resolved.

| Gate | Current state | Evidence or missing work |
| --- | --- | --- |
| RC01 · Upstream inventory | Audited | UPSTREAM_AUDIT.md and FEATURE_PARITY_MATRIX.md |
| RC02 · Atomic requirements | Partial | 416 records include the V3 RC gates and additional historical and V4 atomic entries for workspace, utilities, observation, settings, backup, networking and testing. Full historical atomic decomposition continues. |
| RC03–RC10 · Supported product subsystems | Integration in progress | Account workspace, official browser, public servers, read-only process observation, settings and hardened storage are integrated. Some original utilities and end-to-end checks remain open. |
| RC11 · Independent security | Partial | V3_SECURITY_REVIEW.md records source review and mitigations. Hosted isolated Keychain merge/reload and stale-save rejection pass in the 36-test suite; physical login Keychain and real Player checks remain open. |
| RC12 · Roblox regulation | Reviewed with limitation | ROBLOX_COMPLIANCE.md and MULTI_ROBLOX_FEASIBILITY.md. Concurrent production play remains unavailable. |
| RC13 · Integrated GUI | Partial | Run 46555578940 verified native profile selection, alias edit, confirmed removal, private invitation correction, favorite renaming and restart persistence. Native backup merge passed in isolated hosted run 46598337581; Settings masking survives restart. Description save/reopen passes in run 46603404704. Native account and group reordering and restart persistence pass within run 46653060843, whose overall result failed later at export path verification. Native backup export, removal and reimport pass in run 46655121841; exported JSON metadata and history exclusion were checked. Settings masking and confirmed reset across separate restarts, preserving organizer data, pass in run 46656152825 at f9533a3. Appearance and full keyboard coverage remain open. |
| RC14–RC18 · Unit, integration, regression, hosted macOS and ARM64 | Partial | Run 46656152755 passed 36 XCTest cases, three orchestration tests, packaged startup and workspace GUI flows at f9533a3d71107baa83f0e8e28a5580f0c7bf7720, including duplicate rejection and favorite validation. Live-play integration remains distinct. |
| RC19 · Performance | Partial | Hosted 100-profile model decode/search averaged about 0.001 seconds. Actual M1 memory, CPU and thermal measurements remain open. |
| RC20–RC21 · Package and checksums | CI gate | Run 46656152755 verified ARM64, ad hoc signature, mounted DMG payload and SHA-256. Artifact 15490908908 remains on GitHub; this session did not download it. |
| RC22 · User documentation | Partial | USER_GUIDE.md documents current supported workflows and FINAL_USER_ACCEPTANCE_TEST.md carries the physical acceptance steps. Final installation and troubleshooting polish happens at sign-off. |
| RC23 · GitHub synchronization | CI checkpoint | Verify the exact source and commit before acceptance. |
| RC24 · Independent final audit | Open | Independent interim audit exists. Final acceptance audit is pending. |
| RC25 · No remaining known unblocked defects | Open | Known open items are physical M1 validation, notarization credentials, Multi Roblox support and remaining full workflow verification. Triage is recorded in this table and orchestration/TASK_QUEUE.yaml. |
