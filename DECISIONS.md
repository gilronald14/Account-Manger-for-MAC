# Decisions

- Preserve the existing Swift package and login Keychain item. Add schema fields with backwards-compatible decoding.
- Keep a native two-column layout with separate profile actions and official website actions.
- Track a browser handoff as a browser action. Roblox owns the authenticated identity and the Play action.
- Record unsupported concurrent play as unavailable based on the current research. Reevaluate when there is official, documented evidence.
