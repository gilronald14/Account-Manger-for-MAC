# Subsystem ownership

The supervisor integrates from the shared tree and controls commits, pushes, and CI evidence. Native workers have disjoint writing scopes.

| Role | Subsystem | Scope in this integration |
| --- | --- | --- |
| A01 | Account management and metadata portability | Organizer, versioned backups, account model and tests |
| A02–A04 | Authentication, launch utilities, Multi Roblox | Official destination policy, browser flows, evidence and associated tests |
| A05 / S00 | GUI and settings | Main workspace, preferences and cross-subsystem integration |
| A06 | Process observation and Account Control | Read-only application observer, control view and accompanying tests |
| A07–A11 | Storage and security, performance, QA, requirements and delivery | Supervisor or independent specialists as slots become available |

The launch, process and account boundaries are intentional. A selected local profile does not establish an authenticated Player identity. Read-only observation reports OS-visible Player state. Browser navigation reports whether the system accepted an HTTPS link.
