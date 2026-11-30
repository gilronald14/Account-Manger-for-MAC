# Release candidate gates

Physical Mac acceptance is tracked separately from hosted results. These gates are evaluated for the exact integrated revision. The internal build remains a development build until the required open gates are resolved.

| Gate | Current state | Evidence or missing work |
| --- | --- | --- |
| RC01 · Upstream inventory | Audited | UPSTREAM_AUDIT.md and FEATURE_PARITY_MATRIX.md |
| RC02 · Atomic requirements | Open | V2 functional, CI and quality records exist. Remaining V1 and V3 requirements need precise records. |
| RC03–RC10 · Supported product subsystems | Integration in progress | Account, browser, process, settings and storage changes are separately owned. Check the task queue and per-subsystem tests. |
| RC11 · Independent security | Open | Threat model and historical review exist. Current imports, persistence and network scope require review. |
| RC12 · Roblox regulation | Reviewed with limitation | ROBLOX_COMPLIANCE.md and MULTI_ROBLOX_FEASIBILITY.md. Concurrent production play remains unavailable. |
| RC13 · Integrated GUI | Open | Automated visual and accessibility interaction evidence remains incomplete. |
| RC14–RC18 · Unit, integration, regression, hosted macOS and ARM64 | Partial | The checkpoint records the exact last verified commit. GUI and live-play integration are distinct. |
| RC19 · Performance | Partial | Hosted 100-profile benchmark is added. Actual M1 memory, CPU and thermal measurements remain open. |
| RC20–RC21 · Package and checksums | CI gate | ARM64, ad hoc signature, mounted DMG payload and SHA-256 checks. |
| RC22 · User documentation | Open | Update documented workflows after integration. |
| RC23 · GitHub synchronization | CI checkpoint | Verify the exact source and commit before acceptance. |
| RC24 · Independent final audit | Open | Intended after current subsystem integration. |
| RC25 · No remaining known unblocked defects | Open | Review and triage against the integrated revision. |
