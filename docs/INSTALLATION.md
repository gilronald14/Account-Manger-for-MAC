# Installation

Download and extract a successful [Mac ARM64 artifact](https://github.com/gilronald14/Account-Manger-for-MAC/actions/workflows/mac.yml). Compare the extracted DMG and app ZIP against SHA256SUMS.txt with `shasum -a 256 -c SHA256SUMS.txt`. Mount the DMG or extract the app ZIP, then move the app into Applications.

These previews use an ad hoc signature. If macOS does not accept the download, build from the trusted source checkout using the README. Keep the macOS system security settings enabled.

To uninstall, quit REA, remove the app bundle, and eject its mounted image. Organizer data remains in the login Keychain under service com.gilronald14.rea and account organizer-v1. Delete that item only if you want to discard saved profiles and favorites.
