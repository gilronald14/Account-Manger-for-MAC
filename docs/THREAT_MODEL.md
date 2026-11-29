# Threat model

Reviewed November 30, 2026. Applies to the native organizer and its proposed integrations. Review the source, tests and release workflow against these boundaries as each feature is implemented.

## Assets and boundaries

- **Local organizer data.** Profiles and preferences can disclose account associations even without credentials. The current preview stores its organizer document in the login Keychain. The release still needs tests for write failure, decode failure, restart, app replacement and Keychain access on the target Mac.
- **Roblox credentials and sessions.** The browser and official Player own their respective login sessions. REA passes a public URL to the system and lets the user authenticate on Roblox. It never needs browser cookies, passwords, challenge responses or recovery codes.
- **Network and launch boundary.** A user-provided URL or imported field is untrusted. Resolve approved Roblox destinations only, using exact hosts and HTTPS. The system browser and official Player remain responsible for navigation and launching.
- **Distribution boundary.** GitHub Actions builds the release artifact. An ad hoc signature confirms bundle integrity during CI, while developer identity and notarization require a separate release process.

| Threat | Control or acceptance check | Status |
| --- | --- | --- |
| Lookalike URL, local callback interception or alternate URL scheme | Current links are constants or assembled from a validated numeric place ID. Add adversarial input tests before accepting URLs, including user info, alternate hosts, encoded delimiters, unexpected ports and schemes. Validate a future OAuth callback against the exact registered destination, with random state, PKCE and replay rejection. | Numeric place ID unit tests passed in preview CI. URL intake and OAuth are future checks. |
| Credential exposure through import, clipboard, logs, API or telemetry | Keep credentials out of the local data model. Allow-list non-secret import and export fields. Do not copy Quick Login codes, access tokens, cookie values or invitation tokens to diagnostics. Verify logs and generated build artifacts with synthetic data. | Current preview only accepts profile metadata. Import and export are future checks. |
| Incorrect account or server attribution | Clearly label local profiles and link-open status. Identity and server claims require evidence from an approved interface. A running process on its own provides no identity evidence. | Preview UI asks the user to confirm the account in Roblox. |
| Store corruption, permission failure or missed updates | Fail visibly on load and preserve the stored document. Persist a successful mutation before updating UI state. Test concurrent writers before allowing multiple editor processes. Avoid silently resetting unreadable data. | Preview protects in-process writes. Multi-process recovery and physical hardware checks remain open. |
| Local account metadata visible to bystanders | Keep data local, provide privacy mode and require a deliberate export action once these features exist. Treat free-form text as user data and keep it out of diagnostics. | Local storage available. Privacy mode and export checks remain open. |
| Unauthorized client interference | Use official website and Player flows. Exclude process-memory access, injection, client patches, account or input automation and anti-cheat interference. Review any future process observation against supported macOS APIs. | No such controls in the preview. |
| Unverified app replacement or release tampering | Publish build provenance and checksums, verify code signing and require notarization for stable distribution. Recheck Keychain data access after replacing an installed build. | CI verifies the ad hoc signature. Stable distribution and upgrade testing remain open. |

If later OAuth work is approved, store only the necessary scoped tokens in Keychain, keep them separate from organizer metadata, and add tests for scope validation, expiry, revocation and partial refresh failure. This work depends on the registration and policy checks in the [compliance review](ROBLOX_COMPLIANCE.md).
