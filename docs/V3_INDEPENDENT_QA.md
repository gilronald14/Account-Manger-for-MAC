# V3 independent QA

Reviewed November 30, 2026 against integrated revision `bac46ddcfa3969d3807187fdd53d1e65731db7e9`. The revision matched remote `main` during review. Scope covers source, test assertions, integration boundaries and candidate gates under V3 §§15–16. The observed working tree also contained changes outside this review. Evidence for this revision applies to the committed source only.

## Integrated evidence

| Area | Source and coverage | Remaining evidence |
| --- | --- | --- |
| Profile workspace | Account CRUD, standalone groups, collapse, ordering, same-group drag, profile details, custom fields, per-profile handoff metadata and legacy decoding are represented in Organizer and its tests. Version 2 backups retain user-entered metadata and preserve version 1 import. | Restart persistence in a normal macOS login Keychain, visible drag behavior, selection and empty-group interactions. Confirm that privacy mode matches its documented scope. |
| Official browser and public servers | The browser actions use typed official HTTPS destinations. Public server code requests bounded anonymous data, rejects redirects and disables cookies, credentials and caches. Parser tests inspect request construction, public response fixtures and duplicate rejection. Selection and Job ID copy leave joining to Roblox. | Installed-app network/error handling, pagination, browser actions and private invitation handoff. Browser acceptance, launch, sign-in and server membership each need their own result. |
| Account Control | Source and tests cover candidate recognition and bounded event history. AppKit observation and the on-disk signature check are isolated from browser handoff. A visible process does not establish its account identity. | Match actual Player variants and runtime signature, activation, memory-pressure display and observe app appearance/disappearance under macOS. |
| Appearance and performance | Native configuration and diagnostics compile through the normal app target. The suite adds a hosted 100-profile model benchmark. | GUI settings persistence, window resize, keyboard/VoiceOver behavior and actual M1 8 GB workload measurements. |
| Release and distribution | The Mac workflow runs model tests and validates an ARM64 package. The packaging script validates the ad hoc signature and checksum manifest. | Exact candidate CI logs and artifacts belong in the checkpoint. Public signing and notarization, full user guide and final acceptance remain open. |

Local verification in this review passed the 245-record requirements validator, the eight-task orchestration validator and three orchestration tests on Windows. The supervisor monitors the exact hosted macOS run. This review did not execute a Mac GUI, Swift tests or Roblox accounts locally. Refer to [the release-candidate checklist](RELEASE_CANDIDATE_GATES.md) for the independent release decision.

## Findings for subsystem owners

| Finding | Owner | Expected correction or verification |
| --- | --- | --- |
| Account Control showed the global prior experience under the selected profile with the label Saved experience. Opening a destination with profile A and then selecting B can make A's last destination look like B's saved preference. The stored preferred place ID also has no launch entry point in this revision. | S00 / A05 | Display separately identified last browser handoff and per-profile saved destination. Verify A/B switching and explicit use of the selected profile's preferred destination. |
| Turning on Hide Usernames masks list rows and suppresses public username lookup, but the edit sheet still opens with the actual username visible. This distinction needs explicit UX and verification. | A01 / A05 | Document scope and prevent accidental disclosure where intended. Exercise list, edit, dialog, aliases and group labels under keyboard and VoiceOver interaction. |
| Account Control's notification callbacks start unstructured refresh tasks. A signature check begun during an active notification can finish after the sheet closes. The periodic task and observation-source cleanup do not cancel those callback tasks. | A06 | Tie notification refreshes to view or monitor lifetime. Verify closing while a signature request is in flight produces no post-close status publication or new work. |
| Case-by-case browser and GUI coverage is incomplete. SwiftUI accessibility identifiers exist for some controls, but the workflow has no GUI test step at this revision. | A09 / A11 | Add supported hosted GUI smoke tests and capture an evidence-backed screenshot if the runner permits. Exercise profile/group actions, handoff results, invalid link correction, settings and restart. |

## Release assessment

RC03–RC10 have implementation and model evidence for the integrated subset, with acceptance and remaining scope still open. RC02 needs a fully atomic registry. RC11 needs a final security review. RC12 documents current constraints and leaves Multi Roblox unavailable. RC13 and RC15 remain open for GUI and installed-app integration. RC14, RC16–RC18 and RC20–RC21 depend on the exact hosted run and artifact evidence. RC19 has a hosted model benchmark and no physical measurement. RC23 passed for the reviewed remote SHA. RC24 and RC25 require resolution or reclassification of open items on the final candidate.

Physical M1 checks remain NOT RUN. Simultaneous production Player windows, verified Player account identity and Job ID launch have no supported implementation in this revision. No release-candidate or physical acceptance request follows from this source review.
