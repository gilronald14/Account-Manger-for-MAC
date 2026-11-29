# Architecture

REA is a Swift Package with a Foundation-only REACore library and a SwiftUI executable. The UI persists a draft organizer through Security.framework before publishing changes on screen. Optional profile fields decode from the original payload without a migration write. UserDefaults stores the list masking preference. No direct networking or third-party runtime dependencies are bundled.

Experience links are parsed into official destinations. Public favorites are stored using only the numeric place ID. Private invitation links stay in temporary view state and are handed to the system browser. The return value of openURL acknowledges handoff, while game identity and Roblox Player state remain unknown.

The ARM64 workflow compiles the app, tests core models and destination inputs, assembles a native bundle, verifies its signature and architecture, builds a compressed DMG, and checks both archive hashes.
