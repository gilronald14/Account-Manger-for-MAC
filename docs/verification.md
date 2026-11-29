# Verification checkpoint

The macOS workflow runs the organizer tests, compiles the SwiftUI application, confirms that the packaged executable contains only ARM64, validates the bundle metadata, verifies the ad hoc signature, and uploads a ZIP.

## MacBook Air M1 smoke test

1. Open the packaged app on macOS 13 or newer.
2. Add an account with a label. Edit it, then try adding the same username with different capitalization. The duplicate should be rejected.
3. Add an experience place ID, quit REA, and reopen. Check that the account and experience reappear. Remove both, then reopen and verify that the removal persists.
4. Use Sign in on Roblox and complete sign-in in the browser. If eligible, use Roblox's Account Switcher. Open a saved experience, confirm the active account, and use Play to launch the official client.
5. If testing an app update, open the replacement build and verify that it can read the existing Keychain data. macOS may prompt for access when the app signature changes.

The workflow covers build, packaging, and model tests. The manual sequence covers the GUI, login Keychain access, browser handoff, and physical M1 hardware.
