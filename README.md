# REA Account Manager for Mac

A native SwiftUI organizer for Apple Silicon Macs running macOS 13 or newer. Organize local Roblox profiles with aliases, notes and groups. Find profiles by search, hide usernames in the list, and bookmark experiences with a place ID or public Roblox experience URL. The organizer stores these entries in your macOS login Keychain. It has no telemetry, account credentials, or Roblox session data.

## Use on your Mac

1. Open the [Mac ARM64 workflow](https://github.com/gilronald14/Account-Manger-for-MAC/actions/workflows/mac.yml) and choose a successful run.
2. Download and extract the ARM64 artifact. Open the DMG or extract the app ZIP. The artifact includes a SHA-256 checksum manifest. The build is ad hoc signed and is available as a development preview. macOS may require approval to open it.
3. Open Roblox from REA and sign in or switch accounts through Roblox in your browser. Check the active account, open the experience, and select **Play** to start the official Roblox client.

To compile locally on an Apple Silicon Mac with Xcode or its command-line tools, run:

```sh
swift test
bash scripts/package-mac.sh
open "dist/REA Account Manager.app"
```

Read the [Phase 0 audit](docs/phase-0.md) for upstream findings, Roblox policy sources, and implementation decisions. The [verification notes](docs/verification.md) cover the Mac checks.

Before testing on your Mac, read the [final user acceptance test](docs/FINAL_USER_ACCEPTANCE_TEST.md) — it is the complete physical acceptance guide.

Use **Open Private Server Link** with an invitation you are authorized to use. Roblox still checks access in the browser. Multi Roblox is unavailable. The preview supports sequential browser switching.

REA is an independent project and is unaffiliated with Roblox Corporation.
