# Security review

- Authentication is delegated to the system browser. Local profile import accepts username syntax and validates the entire batch before saving.
- Public links are restricted to HTTPS Roblox experience pages and canonicalized. Private invites are validated against documented Roblox formats and are held in transient UI state.
- Profile writes use a draft and publish UI changes only after Keychain success.
- Tests cover canonicalization, rejected URL shapes, legacy data decoding and atomic import. Normal user-session Keychain access and distribution signing require separate validation.
- The dependency audit found no external Swift package dependency in Package.swift. Stable-release gates and hardware acceptance remain open.
