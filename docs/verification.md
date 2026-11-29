# Verification checkpoint

The macOS workflow runs the organizer tests, compiles the SwiftUI application, confirms that the packaged executable contains only ARM64, validates the bundle metadata, verifies the ad hoc signature, and uploads ZIP and DMG packages with checksums.

## MacBook Air M1 smoke test

1. Open the packaged app on macOS 13 or newer.
2. Add an account with a label. Edit it, then try adding the same username with different capitalization. The duplicate should be rejected.
3. Add an experience place ID, quit REA, and reopen. Check that the account and experience reappear. Remove both, then reopen and verify that the removal persists.
4. Use Sign in on Roblox and complete sign-in in the browser. If eligible, use Roblox's Account Switcher. Open a saved experience, confirm the active account, and use Play to launch the official client.
5. If testing an app update, open the replacement build and verify that it can read the existing Keychain data. macOS may prompt for access when the app signature changes.

6. Create two local profiles in one group. Enable Manual Profile Order, move one row, and restart REA. Verify that the order persists and other groups retain their order.
7. Paste an invalid private invitation and confirm the sheet remains open for correction. Cancel and reopen it to verify the field is cleared.
8. Open Settings > Diagnostics. Record macOS, architecture, installed memory and thermal state. Record CPU, memory pressure and swap separately using Activity Monitor.

The workflow covers build, packaging, and model tests. The manual sequence covers the GUI, login Keychain access, browser handoff, and physical M1 hardware.
