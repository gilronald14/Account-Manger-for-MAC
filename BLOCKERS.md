# Blockers

- **Concurrent signed-in production Players on one desktop.** Official sources reviewed to date document account switching and Studio simulation. Neither provides the required production launch mechanism. The master specification prohibits defeating client controls and requires documented validation before enabling the capability.
- **Physical M1 results.** Current development runs on Windows and uses hosted macOS CI. Hardware, Keychain access in the user's session, GUI behavior, game handoff, and thermal and memory measurements require a physical MacBook Air M1.
- **Public distribution.** CI packages ad hoc signed development artifacts. A notarized release requires Apple Developer signing and notarization authorization.
- **Visual references.** The master specification describes five screenshots. The attached files contain text only.

- **Historical Section 42.** The committed V1 master ends at Section 41. V2 explicitly supplies multi-agent operating requirements. The exact prior Section 42 text was not present in the provided files or Git history.
