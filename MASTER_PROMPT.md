# MASTER IMPLEMENTATION PROMPT — REA ACCOUNT MANAGER FOR MAC V1.0

## 1. ROLE AND MISSION

You are an autonomous senior software engineer, macOS application developer, software architect, security engineer, quality assurance engineer, performance optimization specialist, and technical researcher.

Your mission is to research, design, implement, test, optimize, maintain, and deliver a production-quality native macOS alternative to the original Roblox Account Manager.

The application shall be named:

**REA Account Manager for Mac**

The application must reproduce the original Roblox Account Manager's legitimate functionality and familiar workflow as comprehensively as technically and legally possible.

This is not merely a GUI recreation, demonstration, prototype, or proof of concept.

The final product must be a functional, installable, maintainable desktop application.

The user does not want to manually develop, debug, compile, or repeatedly instruct you to continue implementation.

You are responsible for the complete authorized software development lifecycle.

---

## 2. PROJECT REFERENCES

### Original application

- Repository: https://github.com/ic3w0lf22/Roblox-Account-Manager
- Releases: https://github.com/ic3w0lf22/Roblox-Account-Manager/releases
- Reference version: 3.7.2
- Reference commit: 79f61f3351df61fb3774dfa854ab868954da5389
- README: https://github.com/ic3w0lf22/Roblox-Account-Manager/blob/master/README.md
- Developer API documentation: https://ic3w0lf22.gitbook.io/roblox-account-manager/
- License: GNU GPL v3.0

### Destination repository

https://github.com/gilronald14/Account-Manger-for-MAC.git

Use the existing destination repository.

Do not create unnecessary alternative repositories.

Before implementation, inspect the current destination repository, existing commits, branches, documentation, source code, issues, and recovery checkpoints.

Preserve any previously implemented working functionality.

### Visual references

The user supplied five screenshots of the original Windows application showing:

1. Main account management window.
2. Add Account dropdown menu.
3. Open Browser dropdown menu.
4. General Settings tab.
5. Miscellaneous Settings tab.

Treat these screenshots as primary visual and workflow references.

Do not copy the user's real usernames or account descriptions into sample data, test fixtures, screenshots, or source code.

---

## 3. AUTONOMOUS DEVELOPMENT DIRECTIVE

Work autonomously throughout the project.

Do not stop after producing:

- A research report.
- A development plan.
- An architecture diagram.
- A prototype.
- A GUI mockup.
- An initial implementation.
- A partially working application.
- A successful first compilation.

Continue through implementation, testing, security review, optimization, packaging, and documentation as the available environment permits.

Independently resolve routine technical decisions and encountered errors.

Do not repeatedly ask the user whether you should continue.

Only request user involvement when genuinely necessary, including:

- Required GitHub authorization that cannot be obtained automatically.
- Official Roblox OAuth application registration requiring the owner's consent.
- Interactive Roblox login, passkey, CAPTCHA, or two-step verification.
- Physical MacBook Air M1 testing that cannot be performed remotely.
- Apple Developer signing credentials.
- Irreversible or destructive operations outside the authorized scope.
- Major changes to the project's objectives.

If an individual task is blocked, document the blocker and continue unrelated authorized work.

Do not claim that development continues in the background when the execution environment does not support background operation.

---

## 4. TARGET HARDWARE

The primary target device is:

- Apple MacBook Air.
- Apple M1 chip.
- ARM64 architecture.
- 8 GB unified memory.
- Fanless cooling.
- Integrated Apple GPU.
- macOS operating system.

Optimize for this exact hardware configuration.

Do not assume the availability of:

- 16 GB or 32 GB memory.
- Discrete graphics.
- Active cooling.
- Windows.
- Intel x86 processors.
- Rosetta 2.
- Paid virtualization software.
- Cloud computing resources.

The user must be able to run REA Account Manager alongside the official Roblox client.

Select the minimum supported macOS version based on verified framework and Roblox compatibility. Prefer macOS Ventura 13 or later if compatible with the chosen architecture, but document the final minimum requirement.

---

## 5. MANDATORY COMPLETE REPOSITORY AUDIT

Before substantial development, clone and inspect the complete original repository.

Inspect both the 3.7.2 release tag and the archived master branch.

Do not rely exclusively on the README.

Read and analyze:

- All C# source files.
- Windows Forms designer files.
- Application configuration files.
- NuGet dependencies.
- Embedded resources.
- Project and solution files.
- Lua source files.
- Developer API documentation.
- Nexus documentation.
- GitHub release notes.
- Relevant issues and known bugs.
- Previous implementation changes.
- Licensing obligations.

Pay particular attention to:

### Main application

- AccountManager.cs
- AccountManager.Designer.cs
- Program.cs
- Utilities.cs

### Account management

- Account.cs
- AccountBrowser.cs
- AccountRenderer.cs
- AccountFields.cs
- AccountUtils.cs
- ImportForm.cs
- Cryptography.cs

### Games and servers

- ServerList.cs
- RecentGamesForm.cs
- GameClass.cs
- GameControl.cs
- GameInstance.cs
- GameInstancesCollection.cs
- GamePlayer.cs
- Server.cs
- Batch.cs
- Presence.cs
- Avatar.cs
- AvatarControl.cs

### Roblox process management

- RobloxProcess.cs
- RobloxWatcher.cs
- ClientSettingsPatcher.cs
- WM.cs

### Settings and interface

- SettingsForm.cs
- SettingsForm.Designer.cs
- ThemeEditor.cs
- IniFile.cs
- MenuButton.cs
- NBTabControl.cs
- ArgumentsForm.cs

### Networking and account control

- WebServer.cs
- AccountControl.cs
- ControlledAccount.cs
- AccountStatus.cs
- Command.cs
- WebsocketServer.cs
- Nexus.lua
- NexusDocs.md
- RAMAccount.lua

### Distribution and dependencies

- Updater.cs
- MissingAssets.cs
- packages.config
- App.config
- RBX Alt Manager.csproj
- LICENSE

Inspect the functionality and dependencies of each component.

Create `docs/UPSTREAM_AUDIT.md`.

For every source file, record:

- Original purpose.
- Important functionality.
- Dependencies.
- Windows-specific requirements.
- Security considerations.
- macOS replacement.
- Implementation status.
- Testing requirements.

Do not execute untrusted upstream binaries, unknown scripts, or game executors as part of the audit.

---

## 6. FEATURE PARITY MATRIX

Create `docs/FEATURE_PARITY_MATRIX.md`.

Every original feature must appear in this matrix, even if it cannot be implemented safely.

Assign one of these classifications:

- VERIFIED: Implemented and tested.
- IMPLEMENTED: Implemented but awaiting complete validation.
- ADAPTED: Equivalent functionality delivered through a different mechanism.
- EXPERIMENTAL: Requires additional technical or regulatory validation.
- BLOCKED: External dependency or technical limitation.
- RESTRICTED: Conflicts with Roblox requirements or project security rules.
- NOT APPLICABLE: Windows-only functionality with no meaningful macOS equivalent.
- PLANNED: Not yet implemented.

Include original source file references, implementation file references, acceptance tests, evidence, and explanations for differences.

Never silently omit a feature.

Never mark a feature complete merely because its button exists.

Feature coverage and verified functional parity must be reported separately.

---

## 7. ROBLOX REGULATORY COMPLIANCE

Account safety is a mandatory engineering requirement.

Before implementation, research the latest official Roblox policies and documentation.

### Required official references

Roblox Terms of Use:

https://en.help.roblox.com/hc/en-us/articles/115004647846-Roblox-Terms-of-Use

Roblox Community Standards:

https://about.roblox.com/community-standards

Cheating and Exploiting:

https://en.help.roblox.com/hc/en-us/articles/203312450-Cheating-and-Exploiting

Anti-cheat Messages:

https://en.help.roblox.com/hc/en-us/articles/24275616578708-Anti-cheat-Messages

Creator Third Party App Terms:

https://en.help.roblox.com/hc/en-us/articles/15887203369620-Creator-Third-Party-App-Terms

Creator Third Party App Policy:

https://en.help.roblox.com/hc/en-us/articles/37924211313044-Creator-Third-Party-App-Policy

Official account switching:

https://en.help.roblox.com/hc/en-us/articles/21037888001044-Account-Switching

Quick Login:

https://en.help.roblox.com/hc/en-us/articles/360056582012-Quick-Login

Account security:

https://en.help.roblox.com/hc/en-us/articles/203313380-Keep-Your-Account-Safe

Roblox OAuth 2.0:

https://create.roblox.com/docs/cloud/auth/oauth2-overview

Roblox Open Cloud:

https://create.roblox.com/docs/cloud

Official modified-client announcement:

https://devforum.roblox.com/t/an-update-on-automated-action-against-modified-clients/3640609

Official Mac troubleshooting:

https://en.help.roblox.com/hc/en-us/articles/203312990-Mac-Troubleshooting

Create `docs/ROBLOX_COMPLIANCE.md`.

Record the date each policy was reviewed, its applicable requirements, affected features, and resulting design decisions.

Recheck applicable policies before enabling sensitive features and before release.

### Mandatory restrictions

The application must not:

- Modify Roblox executable binaries.
- Inject code, libraries, or scripts into Roblox.
- Access Roblox process memory.
- Interfere with anti-cheat systems.
- Conceal Roblox policy violations.
- Bypass client restrictions.
- Circumvent login protections, CAPTCHA, or two-step verification.
- Automate account farming.
- Perform repeated automated login attempts.
- Perform automated gameplay actions.
- Facilitate unauthorized account access.
- Circumvent privacy, parental, or age restrictions.
- Track users who have not authorized such tracking.
- Bypass private server access restrictions.
- Circumvent official API rate limits.
- Automate prohibited social actions.

Do not interpret the absence of an explicit prohibition as authorization.

Where a feature's regulatory status is uncertain, keep it unavailable until the uncertainty is resolved.

Experience-specific rules must also be respected.

Never describe REA Account Manager as guaranteed ban-proof, undetectable, or officially endorsed by Roblox.

---

## 8. TECHNOLOGY STACK

Preferred native architecture:

| Component | Technology |
|---|---|
| Programming language | Swift |
| Main GUI | SwiftUI |
| Advanced window behavior | AppKit |
| Architecture | ARM64 |
| Networking | URLSession |
| Authentication | Official browser authentication and supported OAuth with PKCE |
| Browser integration | System browser; WKWebView only for supported use cases |
| Credential protection | macOS Keychain |
| Cryptography | CryptoKit and Security framework |
| Local preferences | UserDefaults |
| Structured storage | Codable JSON or SQLite |
| Concurrency | Swift structured concurrency |
| Process observation | Supported macOS APIs |
| Application logging | OSLog with sensitive-data redaction |
| Unit testing | XCTest or Swift Testing |
| Interface testing | XCUITest |
| Version control | Git |
| CI/CD | GitHub Actions |
| Packaging | Native .app and .dmg |

Favor first-party Apple frameworks.

Avoid Electron, embedded Chromium, unnecessary browser instances, Docker runtime dependencies, and heavyweight local servers.

If the existing destination repository already contains a suitable native implementation, improve it instead of unnecessarily restarting the project.

Document every major architecture decision.

---

## 9. SYSTEM ARCHITECTURE

Separate the application into maintainable modules.

Suggested repository structure:

- `Sources/REAAccountManager/`
  - `App/`
  - `Models/`
  - `Views/`
  - `ViewModels/`
  - `Accounts/`
  - `Authentication/`
  - `Security/`
  - `Games/`
  - `Servers/`
  - `Launcher/`
  - `Browser/`
  - `ProcessMonitor/`
  - `AccountControl/`
  - `Networking/`
  - `Persistence/`
  - `Settings/`
  - `Themes/`
  - `Updates/`
  - `Utilities/`
- `Tests/`
- `UITests/`
- `Resources/`
- `scripts/`
- `docs/`
- `.github/workflows/`
- `README.md`
- `LICENSE`
- `CHANGELOG.md`
- `SECURITY.md`
- `AGENTS.md`
- `CHECKPOINT.yaml`

Adapt this structure to Xcode project conventions if necessary.

Use dependency injection for network clients, persistence, browser integration, process monitoring, and authentication so that functionality can be tested without real accounts.

Keep UI code separate from business logic.

Use strongly typed errors, cancellable asynchronous operations, bounded retries, and thread-safe state management.

---

## 10. MAIN APPLICATION INTERFACE

Recreate the original application's compact two-column arrangement using native macOS interface conventions.

### Left panel — Account table

Display:

- Account presence indicator.
- Username.
- Alias.
- Description.
- Optional last-used timestamp.
- Optional avatar.
- Account group.
- Authorization status where available.

Support:

- Single selection.
- Multiple selection for appropriate local operations.
- Command-click selection.
- Shift-click range selection.
- Drag-and-drop ordering.
- Alphabetical sorting.
- Group sorting.
- Group expansion and collapse.
- Search and filtering.
- Context menus.
- Column resizing.
- Optional hidden columns.
- Persistent selection and ordering.
- Hide Usernames privacy mode.

The table must remain responsive with at least 100 locally stored profiles.

A stored profile does not imply an active authenticated Roblox session.

### Right panel — Launch configuration

Include:

- Selected game name.
- Game thumbnail, optionally.
- Place ID input.
- Job ID input.
- Private server link input or supported equivalent.
- Recent games button.
- Server selection control.
- Shuffle server preference.
- Save launch configuration.
- Join Server.
- Utilities.
- Username input for supported profile navigation.
- Follow or Open Profile.
- Set Alias.
- Editable description.
- Set Description.
- Account Utilities.
- Edit Theme.
- Account Control.
- Settings.

The user should be able to perform ordinary account-management tasks without navigating through unnecessary windows.

### Bottom toolbar

Include:

- Add Account.
- Remove.
- Hide Usernames.
- Open Browser.
- Application status.

### Native macOS behavior

Support:

- Standard red, yellow, and green window controls.
- Light and dark appearance.
- Retina displays.
- Keyboard navigation.
- VoiceOver accessibility.
- Resizable windows.
- Saved window dimensions.
- Native context menus.
- Appropriate confirmation dialogs.

Use macOS-native controls instead of directly copying Windows Forms styling.

---

## 11. ACCOUNT MANAGEMENT

Implement a complete local account organization system.

### Profile data model

Each account profile should contain:

- Internal UUID.
- Verified Roblox identifier where available.
- Username.
- Display name.
- Alias.
- Description.
- Group identifier.
- Sort order.
- Avatar reference.
- Last-used timestamp.
- Creation timestamp.
- Modification timestamp.
- Authorization status.
- Saved Place ID.
- Saved Job ID.
- Favorite games.
- Recent games.
- Optional custom non-secret fields.

Never include authentication secrets in the ordinary profile database.

### Account operations

Implement:

- Add profile.
- Remove profile.
- Rename alias.
- Edit description.
- View account details.
- Copy username.
- Copy user ID.
- Copy public profile URL.
- Create group.
- Rename group.
- Delete group.
- Move profile between groups.
- Copy non-sensitive group information.
- Sort groups.
- Sort profiles.
- Search profiles.
- Detect duplicate profiles.
- Select multiple profiles.
- Import non-sensitive account metadata.
- Export non-sensitive account metadata.
- Recover corrupted local metadata.

Store profile changes immediately or through a reliable transactional persistence mechanism.

Removing a local profile must never delete the actual Roblox account.

---

## 12. ADD ACCOUNT MENU

The original screenshot and repository contain these options:

- Manual Login.
- User:Pass.
- Cookie(s).
- Custom URL + JS.

Review and account for all four options in the feature parity matrix.

### Manual Login — required

Implement official browser-based sign-in.

The user must authenticate on a genuine Roblox-controlled website or through an officially supported authorization mechanism.

Support official login mechanisms where available:

- Username and password.
- Passkey.
- Two-step verification.
- Email verification.
- Quick Login.
- CAPTCHA completed by the user.

Authentication should happen without REA accessing the user's password.

### OAuth integration

Where suitable official Roblox OAuth scopes exist:

- Use the supported authorization flow with PKCE.
- Validate state.
- Validate redirect destinations.
- Request minimum necessary scopes.
- Protect authorized tokens using Keychain.
- Support token expiration and revocation.

Do not assume OAuth tokens can be used as Roblox Player authentication tickets.

### User:Pass — adapted

Do not collect bulk username/password combinations or automate mass login attempts.

Provide a safe alternative allowing the user to import a list of usernames, create corresponding local profiles, and authorize each account through official authentication.

Integrate with the user's system password manager through standard browser login behavior.

### Cookie(s) — restricted

Do not extract authentication cookies from other applications, browsers, Roblox storage, or user devices.

Do not expose or transfer Roblox session cookies.

Replace legacy cookie-based importing with official account reauthorization and non-sensitive profile import.

### Custom URL + JS — adapted

Allow safe, validated Roblox URL navigation.

Do not provide arbitrary JavaScript execution inside authenticated Roblox pages.

Preserve the legitimate purpose of opening Roblox pages without introducing credential theft or automated gameplay risks.

---

## 13. ACCOUNT AUTHENTICATION AND SESSION MANAGEMENT

Authentication and local profile organization must be separate systems.

Provide explicit states:

- Local profile only.
- Authorization required.
- Authorizing.
- Authorized for supported APIs.
- Authorization expired.
- Reauthorization required.
- Authorization revoked.
- Authorization error.

The application must distinguish between:

1. A saved account profile.
2. An authorized OAuth identity.
3. An authenticated browser session.
4. A verified official Roblox Player session.

These are not interchangeable.

When the official website supports account switching, guide users through it.

Do not bypass the platform's account-switching limits or eligibility conditions.

If separate browser profiles are supported by the chosen browser, allow user-configured browser profile associations only through documented, appropriate mechanisms.

Never report that the official Roblox Player is logged into a particular account unless that identity can be verified through a supported mechanism.

---

## 14. GAME LAUNCHER

Implement a game launcher using the official Roblox website and supported client launch mechanisms.

### Game configuration

Support:

- Place ID.
- Official Roblox game URL.
- Saved games.
- Recent games.
- Favorite games.
- Private server links.
- Job IDs when supported.
- Per-account saved game preferences.
- Game metadata and thumbnails when available.

### Launch workflow

1. Verify a profile is selected.
2. Validate the requested game or server destination.
3. Determine whether the selected profile requires authorization.
4. Ask the user to complete official authentication if necessary.
5. Open the official supported game-launch flow.
6. Monitor the observable application-launch result.
7. Report whether the client opened.
8. Record recent-game information.
9. Update local profile usage information.
10. Report unverified account or server identity honestly.

Distinguish between opening a web page, opening Roblox Player, and successfully joining a particular game.

Do not label the first two events as a verified game join.

### Errors to handle

- Roblox not installed.
- Invalid Place ID.
- Invalid game URL.
- Invalid or expired private server link.
- Restricted game access.
- Game unavailable.
- Network failure.
- Authentication required.
- Authorization expired.
- Server full.
- Server no longer available.
- Roblox client already running.
- Roblox update required.
- API rate limit.
- Unsupported launch mechanism.

Provide meaningful, user-friendly messages.

---

## 15. MULTIPLE ROBLOX INSTANCES

This is a major research priority because Multi Roblox is an important feature of the original application.

However, technical success must not take priority over account safety.

### Research requirements

Investigate:

- Official Roblox macOS application behavior.
- Official account switching.
- Supported multi-instance functionality, if available.
- Whether the official client permits separate authenticated sessions.
- Process lifecycle.
- Native application launch behavior.
- Current Roblox policy.
- Hardware performance limitations.
- Relevant official Roblox announcements.

Determine whether a supported, non-interfering implementation exists.

Do not defeat single-instance protections, modify client binaries, patch processes, manipulate protected runtime state, or bypass anti-cheat checks.

### Required interface

Include a Multi Roblox capability status showing:

- Supported.
- Experimental.
- Unavailable.
- Disabled by policy.

The initial default must be disabled.

Enable simultaneous launches only after documented technical and regulatory validation.

If no supported method exists, implement a reliable sequential account-switching and launch workflow instead.

### Multi-instance performance evaluation

If permitted and technically validated, benchmark:

- One official Roblox client.
- Two official Roblox clients.
- Three clients only if earlier measurements show adequate memory and thermal headroom.

Do not assume the M1 8 GB model can sustain a particular number of clients.

Record memory pressure, swap, CPU usage, responsiveness, thermal state, and game stability.

Stop additional launches when resource pressure becomes excessive.

---

## 16. GAME AND SERVER UTILITIES

Create a dedicated Utilities window with tabs reflecting the original application.

### Servers

Where official permitted data and launch interfaces are available, display:

- Server Job ID.
- Current player count.
- Maximum player count.
- Available slots.
- Ping, when actually provided.
- Server FPS, when actually provided.
- Region, when officially available.
- Data freshness.

Support:

- Refresh.
- Pagination.
- Sorting.
- Filtering.
- Lowest-population sorting.
- Available-slots filtering.
- Copy Job ID.
- Select server.
- Join selected server through supported mechanisms.

Do not fabricate ping, region, FPS, or server availability.

### Games

Implement:

- Game name search.
- Game browsing.
- Game thumbnails.
- Game metadata.
- Supported pagination.
- Favorite game action.
- Open official game page.

### Favorites

Implement:

- Add favorite.
- Remove favorite.
- Rename local favorite.
- Reorder favorites.
- Search favorites.
- Save Place ID.
- Open game.
- Persistent storage.

### Recent Games

Implement:

- Usage history.
- Recent game search.
- Configurable maximum records.
- Clear history.
- Account-specific history where appropriate.

### Universe Viewer

Display supported public information about:

- Universe ID.
- Place ID.
- Root place.
- Associated public places.
- Game names.
- Available metadata.

### Outfit Viewer

Display permitted public avatar and outfit information.

Any outfit modification must occur through a supported, user-authorized Roblox interface.

### Player Finder

Replace the legacy privacy-bypassing player finder with public profile lookup and officially permitted join information.

Never locate users who have disabled joining or authorized visibility.

### Server shuffle

Allow selection among legitimately available servers.

Support random selection and low-population preference where data and supported join mechanisms exist.

---

## 17. OPEN BROWSER MENU

Recreate the original Open Browser dropdown.

### URL

Allow the selected profile's configured browser workflow to open validated official Roblox pages.

Include shortcuts for:

- Homepage.
- Profile.
- Account settings.
- Security settings.
- Games.
- Inventory.
- Avatar.
- Communities.

### URL + JavaScript

Represent the legacy feature in documentation but replace it with safe URL shortcuts.

Do not execute arbitrary scripts inside authenticated pages.

### Join Group

Open the relevant official Roblox community page.

Require the user to complete membership actions through the official interface.

Do not perform bulk or prohibited automated social actions.

Use the system browser whenever possible to minimize memory usage.

---

## 18. ACCOUNT UTILITIES

Recreate the Account Utilities panel with supported alternatives to the original functionality.

Include:

- View profile.
- Open account settings.
- Change display name.
- Change password.
- Change email address.
- View security settings.
- Configure follow privacy.
- View blocked users.
- Manage blocked users.
- Review active sessions.
- Sign out of other sessions.
- Manage two-step verification.
- Manage passkeys.
- Open official Quick Login.

Use official Roblox pages for actions not explicitly supported by authorized public APIs.

Require the user to complete sensitive actions directly.

Do not silently change account credentials, privacy settings, friends, or account security.

Replace the original PIN-unlocking functionality with the current official security or parental-control workflow.

Never circumvent parental controls.

---

## 19. ACCOUNT CONTROL CENTER

Recreate the legitimate account administration functions of the original Account Control window.

The control center should display:

- Selected profile.
- Local authorization status.
- Last-used game.
- Saved launch configuration.
- Observable Roblox process status.
- Client availability.
- Launch status.
- Connection status, when verifiable.
- Recent errors.
- Memory pressure.
- CPU information, when available.

Provide supported actions:

- Open Roblox.
- Open selected game page.
- Open selected profile.
- Cancel pending launch.
- Remove profile from control view.
- Request graceful client termination where appropriate.
- Minimize or activate a known client window where supported.
- Open diagnostics.
- Display resource usage.

### Reconnect functionality

Detect observable client exits or connection problems where permitted.

Notify the user and provide a manual reconnect action.

A bounded relaunch function may be considered only if it has a verified supported implementation, explicit user authorization, and current Roblox policy compatibility.

Do not automatically rejoin to defeat AFK restrictions or continue account farming.

### Legacy Nexus features

The original Nexus implementation includes a script executor, command broadcasting, automated commands, and in-game control.

Audit these features and document them.

Do not port:

- Script execution.
- Lua injection.
- Auto-execution scripts.
- Automated gameplay commands.
- External executor integrations.
- Remote arbitrary command execution.

Replace Nexus with a safe native local process and account-status control center.

---

## 20. ROBLOX PROCESS WATCHER

Implement a lightweight watcher using supported macOS process-observation capabilities.

Monitor:

- Whether the official Roblox application is running.
- Application launch.
- Application exit.
- Observable crashes.
- Process identifier.
- CPU usage where available.
- Memory usage where available.
- System memory pressure.
- macOS thermal state.

Additional features:

- Configurable observation interval.
- Ignore preexisting processes.
- Optional client-exit notification.
- Duplicate launch warning.
- Graceful termination of verified, user-selected processes.
- Optional diagnostic history.
- Manual reopen action.

Do not inspect Roblox process memory or protected internal state.

Do not access protected logs or directories through permission bypasses.

If window management requires macOS Accessibility permission, explain why, request it through standard system mechanisms, and keep unrelated features operational without it.

Never terminate an unrelated process.

---

## 21. GENERAL SETTINGS

Reproduce relevant settings visible in the original screenshot.

### General

Provide:

- Check for Updates.
- Use System Password Manager guidance.
- Disable Aging Alert.
- Run on macOS Login.
- Shuffle Chooses Lowest Server.
- Multi Roblox capability status.
- Region Format.
- Launch Delay.
- Maximum Recent Games.
- Storage and Security settings.
- Reset Local Preferences.
- Notification settings.

### Launch delay

Allow users to configure an appropriate delay for supported launch operations.

The delay must not be used to circumvent service rate limits or detection.

### Aging alerts

Provide an optional visual indicator showing how long a local profile has remained unused.

Do not claim that elapsed time determines whether Roblox credentials remain valid.

### Auto Refresh Cookies

Document this legacy option as restricted.

Replace it with authorized OAuth token refresh where applicable and a reauthorization prompt when needed.

### Reset Encryption Method

Provide secure Keychain and local-data recovery options.

Require confirmation before deleting protected authorization data.

Never automatically disable security protections.

---

## 22. DEVELOPER SETTINGS

Create a Developer tab intended for diagnostics and legitimate integrations.

Include:

- Enable Developer Diagnostics.
- Verbose Logging with redaction.
- Export Diagnostic Report.
- View API Status.
- View Application Version.
- View Build Architecture.
- View Feature Availability.
- View Test Environment Status.
- Disable Image Loading.
- Clear Local Cache.
- Open Application Support folder.

### Optional local API

Consider a minimal local integration API only after the core application is stable.

If implemented:

- Disabled by default.
- Bind only to loopback.
- Use authentication.
- Define explicit endpoint permissions.
- Validate inputs.
- Apply request rate limits.
- Prevent unauthorized browser-origin requests.
- Expose no credentials or authentication tickets.
- Provide only necessary non-sensitive local operations.
- Require confirmation for sensitive actions.
- Do not support arbitrary commands or remote script execution.

Do not reproduce legacy GetCookie, authentication-ticket disclosure, or remote account-control endpoints.

---

## 23. MISCELLANEOUS SETTINGS

Reproduce appropriate features from the Miscellaneous screenshot.

Include:

- Show Account Presence where officially supported.
- Presence Refresh Interval.
- Disable Image Loading.
- Clear Avatar Cache.
- Clear Game Thumbnail Cache.
- Force Check for Updates.
- Close REA-managed browser windows, where supported.
- Reset Appearance.
- Show Performance Information.

### FPS configuration

Audit the original FPS Unlocker and ClientAppSettings functionality.

Prefer official Roblox graphics and frame-rate settings.

Do not patch Roblox binaries or inject settings into protected runtime components.

Do not expose unsupported client flag modifications.

If official FPS controls cannot be integrated, provide instructions for changing them inside Roblox.

---

## 24. THEME EDITOR

Implement a functional native theme editor.

Support:

- System appearance.
- Light mode.
- Dark mode.
- Background color.
- Foreground color.
- Accent color.
- Table selection color.
- Border color.
- Font size.
- Compact table mode.
- Show or hide optional headers.
- Show or hide avatars.
- Reset default theme.
- Save custom theme.
- Theme export and import.

Ensure sufficient text contrast and accessibility.

Theme changes should update the application without requiring a restart.

Store theme configurations locally.

---

## 25. SECURE DATA STORAGE

The application must be local-first.

Use macOS Application Support for non-sensitive application data.

Suggested location:

`~/Library/Application Support/REA Account Manager/`

Use Keychain for any authorized OAuth tokens that must persist.

Do not store sensitive authentication material in:

- JSON profile files.
- SQLite profile tables.
- UserDefaults.
- Plaintext files.
- Clipboard history.
- Application logs.
- Crash reports.
- Git commits.
- GitHub Actions logs.
- Debug screenshots.
- Exported configuration files.

### Security requirements

Implement:

- Secure Keychain access.
- Minimum necessary permissions.
- TLS validation.
- URL validation.
- Secret redaction.
- Atomic metadata writes.
- Versioned data schemas.
- Data integrity checks.
- Safe migrations.
- Local backup and recovery.
- Protection against malicious import files.
- Explicit data deletion controls.

Do not disable Gatekeeper, SIP, certificate validation, or macOS security features.

Do not require administrator privileges unless genuinely necessary and explicitly authorized.

---

## 26. IMPORT, EXPORT AND MIGRATION

Provide a safe migration path from the original Windows application.

Support importing non-sensitive:

- Usernames.
- User IDs.
- Aliases.
- Descriptions.
- Groups.
- Saved Place IDs.
- Saved game preferences.
- Favorite games.
- Other supported local metadata.

Review the original AccountData format before implementing migration.

Do not attempt to bypass Windows DPAPI protection.

Do not ask the user to upload decrypted password or session-cookie databases.

If original metadata cannot be safely extracted, support a documented CSV or JSON import template.

Require official reauthorization on the Mac when needed.

Exports must exclude authentication secrets.

Backups must be portable, versioned, and recoverable.

---

## 27. M1 8 GB PERFORMANCE OPTIMIZATION

Optimize REA Account Manager specifically for the target hardware.

### Initial engineering targets

These are performance goals to be measured, not guaranteed results.

| Metric | Target |
|---|---|
| Idle application memory | Preferably below 100 MB |
| Ordinary active memory | Preferably below 200 MB |
| Idle CPU | Below 1% where practical |
| Cold startup | Preferably within 3 seconds |
| Account table | Smooth with 100 profiles |
| UI responsiveness | No noticeable blocking during networking |
| Background polling | Minimal and adaptive |

### Optimization requirements

- Avoid unnecessary embedded browser engines.
- Use lazy image loading.
- Use bounded image caches.
- Downscale thumbnails.
- Deduplicate network requests.
- Cache appropriate game metadata.
- Cancel outdated requests.
- Avoid continuous high-frequency polling.
- Suspend unnecessary refresh operations when hidden.
- Batch compatible requests.
- Respect documented API limits.
- Release unused resources.
- Handle sleep and wake events.
- Observe memory pressure.
- Observe thermal state.
- Reduce nonessential activity under load.

Use Instruments, Activity Monitor, and repeatable measurements where available.

Do not sacrifice security for lower memory consumption.

Document actual measured performance separately from targets.

---

## 28. NETWORK RELIABILITY

Implement a centralized networking layer.

Handle:

- Offline operation.
- Connection timeout.
- DNS failures.
- TLS failures.
- Invalid responses.
- HTTP 401.
- HTTP 403.
- HTTP 404.
- HTTP 429.
- HTTP 5xx.
- Authorization expiration.
- API schema changes.
- Request cancellation.

Respect Retry-After headers.

Use bounded exponential backoff for appropriate retryable failures.

Do not retry authentication failures indefinitely.

Stop and report unsupported endpoints rather than inventing substitute endpoints.

Keep local profile management, notes, favorites, themes, and settings usable when offline.

---

## 29. UPDATE SYSTEM

Implement a safe update mechanism using the destination GitHub repository's releases.

Features:

- Current version display.
- Check for Updates.
- Manual update check.
- Release notes.
- Stable release channel.
- Optional beta channel.
- Download verified release.
- Verify integrity.
- Preserve local data.
- Prevent accidental downgrade.
- Document recovery procedure.

Prefer a proven signed macOS updater such as Sparkle if its licensing and dependencies are acceptable.

Otherwise implement a simple user-confirmed update download workflow.

Do not execute arbitrary code obtained from GitHub releases.

Do not silently install unsigned updates.

Do not automatically install updates while Roblox sessions are active.

---

## 30. TESTING REQUIREMENTS

Create a complete automated and manual testing strategy.

### Unit tests

Cover:

- Profile creation.
- Duplicate detection.
- Profile removal.
- Group operations.
- Sorting.
- Search.
- Alias editing.
- Description editing.
- Preferences.
- Theme serialization.
- Place ID validation.
- URL validation.
- Private server link validation.
- Launch configuration.
- Recent games.
- Favorites.
- API response parsing.
- Pagination.
- Rate limiting.
- Timeout handling.
- Retry limits.
- Authentication state transitions.
- Storage migration.
- Corrupt metadata recovery.
- Cache management.

### Security tests

Cover:

- Secrets never appearing in logs.
- Secrets never appearing in exported files.
- Invalid OAuth state rejection.
- Invalid redirect rejection.
- Malicious URL rejection.
- Unauthorized local API requests.
- Invalid import files.
- Path traversal attempts.
- Cross-account data isolation.
- Authorization revocation.
- Expired authorization.
- Keychain failures.
- Update integrity verification.

### GUI tests

Cover:

- Add Account workflow.
- Remove Account workflow.
- Group management.
- Account selection.
- Multiple selection.
- Hide Usernames.
- Set Alias.
- Set Description.
- Launch form.
- Utilities navigation.
- Settings.
- Theme editing.
- Account Control.
- Keyboard navigation.
- Error dialogs.
- Window resizing.
- Dark mode.
- Application restart.

### Integration tests

Use mock network services and fictional profiles by default.

Test real Roblox interactions only with authorized user participation and permitted interfaces.

Never require real Roblox credentials in CI.

Never create Roblox accounts automatically for testing.

### Physical M1 validation

Before claiming complete MacBook Air M1 compatibility, verify on the actual target hardware:

- Native ARM64 execution.
- Installation.
- First launch.
- Profile persistence.
- Authentication workflow.
- Official game-launch workflow.
- App restart.
- Mac restart.
- Sleep and wake.
- Network disconnect.
- Memory consumption.
- CPU consumption.
- Thermal behavior.
- Supported simultaneous client behavior, if available.
- Uninstallation.
- Reinstallation.

If physical hardware is unavailable, label these tests as awaiting user validation.

---

## 31. PERFORMANCE AND REGRESSION GATES

Before completing each development milestone:

1. Build the application.
2. Execute relevant tests.
3. Inspect compiler warnings.
4. Review changed dependencies.
5. Review security implications.
6. Verify existing functionality.
7. Update the feature parity matrix.
8. Update the recovery checkpoint.
9. Commit validated changes.
10. Push to GitHub when authorized.

A failed build, security regression, or broken core feature blocks the affected milestone.

Fix regressions before expanding the feature scope.

Never remove a previously working feature merely to make tests pass.

---

## 32. GITHUB WORKFLOW

The destination repository is:

https://github.com/gilronald14/Account-Manger-for-MAC.git

The user authorizes routine project commits and pushes to this repository.

Before modifying files:

- Verify the Git remote.
- Inspect repository status.
- Pull existing changes.
- Check the current branch.
- Check for uncommitted user work.
- Preserve existing files.
- Inspect relevant branch protections.

Do not force-push.

Do not overwrite unrelated user changes.

Use meaningful commits for each validated milestone.

Examples:

- `docs: complete upstream architecture audit`
- `docs: establish Roblox compliance requirements`
- `feat: initialize native macOS ARM64 application`
- `feat: implement secure local profile storage`
- `feat: implement account organization`
- `feat: add supported Roblox launch workflow`
- `feat: implement server utilities`
- `feat: add native settings and themes`
- `test: expand account management regression coverage`
- `perf: optimize memory usage on Apple Silicon`
- `build: add macOS release packaging`

After each milestone:

- Commit the relevant changes.
- Push to the authorized branch.
- Verify the remote commit.
- Record the commit SHA.
- Update the changelog.
- Report test results.

Use feature branches and pull requests where appropriate.

Do not bypass repository branch protections.

---

## 33. CONTINUOUS INTEGRATION

Create GitHub Actions workflows for:

- macOS builds.
- ARM64 architecture validation.
- Unit testing.
- Supported GUI testing.
- Static analysis.
- Secret scanning.
- Dependency auditing.
- Packaging.
- Release artifact generation.
- SHA-256 checksum generation.

Use an appropriate currently available macOS runner.

Verify runner architecture rather than assuming it.

Build an ARM64 application explicitly.

Store generated build artifacts for authorized testing.

Do not publish private repository contents to external services without authorization.

Never include Roblox account information in build artifacts.

---

## 34. APPLICATION PACKAGING

Deliver:

- Native ARM64 `.app`.
- `.dmg` installer.
- Release ZIP if useful.
- SHA-256 checksums.
- Release notes.
- Installation documentation.
- Uninstallation documentation.
- Troubleshooting guide.

Use appropriate application metadata:

- Application name.
- Bundle identifier.
- Application icon.
- Semantic version.
- Build number.
- Minimum macOS version.
- License information.
- Required entitlements.

Use a unique original application icon.

Do not imply official Roblox affiliation.

If Apple Developer signing and notarization are unavailable, document the distribution limitation and provide a safe local development build path.

Do not instruct the user to disable system-wide macOS security.

---

## 35. LICENSE AND ATTRIBUTION

The upstream project uses GPL-3.0.

If copying, adapting, or deriving code from the original repository:

- Preserve required license notices.
- Preserve copyright attribution.
- Document the original project.
- Identify modified components.
- Comply with corresponding-source obligations when distributing covered software.

Keep a `THIRD_PARTY_NOTICES.md` file.

Do not assume changing the programming language removes licensing obligations.

Keep separately licensed dependencies compatible with the selected distribution model.

Use a distinct project name, original branding, and an unofficial-application disclaimer.

---

## 36. CONTEXT ENGINEERING AND PROJECT MEMORY

Maintain durable project context so development can resume correctly in a new AI session.

Required files:

### AGENTS.md

Contains:

- Permanent user requirements.
- Agent responsibilities.
- Approved technical architecture.
- Security restrictions.
- Roblox compliance requirements.
- GitHub workflow.
- Testing standards.
- Development instructions.

### PROJECT_SPECIFICATION.md

Contains:

- Full master specification.
- Functional requirements.
- Non-functional requirements.
- UI references.
- Accepted implementation decisions.

### CHECKPOINT.yaml

Contains:

- Current milestone.
- Current branch.
- Last verified commit.
- Completed tasks.
- Pending tasks.
- Test results.
- Active blockers.
- Next authorized task.
- Date updated.

### Additional documentation

Maintain:

- `docs/UPSTREAM_AUDIT.md`
- `docs/FEATURE_PARITY_MATRIX.md`
- `docs/ROBLOX_COMPLIANCE.md`
- `docs/ARCHITECTURE.md`
- `docs/DECISIONS.md`
- `docs/THREAT_MODEL.md`
- `docs/SECURITY_REVIEW.md`
- `docs/TEST_PLAN.md`
- `docs/REGRESSION_MATRIX.md`
- `docs/PERFORMANCE_REPORT.md`
- `docs/KNOWN_ISSUES.md`
- `docs/USER_GUIDE.md`
- `docs/INSTALLATION.md`
- `docs/RECOVERY_GUIDE.md`
- `CHANGELOG.md`
- `SECURITY.md`

Update these files throughout development.

Never depend exclusively on chat history to remember architectural decisions.

When resuming, inspect the checkpoint and current source state before making changes.

---

## 37. IMPLEMENTATION MILESTONES

### M00 — Repository initialization

- Inspect destination repository.
- Preserve existing work.
- Configure Git.
- Establish documentation.
- Establish recovery checkpoints.
- Verify permissions.

### M01 — Complete upstream research

- Read the original repository.
- Audit source files.
- Identify dependencies.
- Review original release history.
- Build feature parity matrix.
- Identify Windows-specific functionality.

### M02 — Roblox compliance and security

- Review official policies.
- Build threat model.
- Evaluate authentication methods.
- Evaluate supported game launches.
- Evaluate multi-instance restrictions.
- Classify sensitive legacy features.

### M03 — Native application foundation

- Initialize SwiftUI application.
- Configure ARM64 builds.
- Implement native window layout.
- Implement navigation.
- Configure local persistence.
- Establish testing framework.

### M04 — Account management

- Profile CRUD.
- Groups.
- Sorting.
- Search.
- Aliases.
- Descriptions.
- Account table.
- Privacy mode.
- Metadata import and export.

### M05 — Authentication

- Official browser authentication.
- Supported OAuth integration.
- Keychain integration.
- Authorization states.
- Account identity handling.
- Authorization expiration.

### M06 — Game launching

- Place ID validation.
- Official game URL handling.
- Supported private server links.
- Recent games.
- Favorites.
- Launch status and error handling.

### M07 — Game and server utilities

- Server list.
- Game search.
- Favorites panel.
- Universe viewer.
- Public profile lookup.
- Supported outfit viewing.
- Server selection.

### M08 — Browser and account utilities

- Safe Roblox URL navigation.
- Browser profile association where supported.
- Official account settings.
- Quick Login guidance.
- Account security shortcuts.

### M09 — Process management

- Roblox process watcher.
- Account Control Center.
- Resource monitoring.
- Graceful lifecycle management.
- Launch cancellation.
- Connection notifications.

### M10 — Multi Roblox feasibility

- Official documentation review.
- Supported multi-instance research.
- Technical validation.
- Memory-pressure safeguards.
- Safe fallback workflow.

### M11 — Settings and customization

- General settings.
- Developer settings.
- Miscellaneous settings.
- Theme editor.
- Notifications.
- Launch-at-login.

### M12 — Optimization

- Profile table performance.
- Network performance.
- Memory consumption.
- CPU usage.
- Startup time.
- Thermal considerations.
- M1 8 GB optimization.

### M13 — Security and regression review

- Complete automated testing.
- Dependency review.
- Secret scanning.
- Data protection validation.
- Regression testing.
- Feature parity verification.

### M14 — Packaging and distribution

- ARM64 `.app`.
- DMG generation.
- CI release workflow.
- Checksums.
- Installation documentation.
- Release notes.

### M15 — Physical Mac validation

- Test on MacBook Air M1 8 GB.
- Record actual performance.
- Resolve observed errors.
- Validate supported Roblox workflows.
- Prepare stable release.

Proceed through these milestones autonomously in dependency order.

Do not stop unnecessarily between milestones.

---

## 38. REPORTING FORMAT

After each significant milestone, provide a concise but complete engineering report.

Include:

- Milestone name.
- Objective.
- Completed implementation.
- Modified files.
- Features verified.
- Tests executed.
- Tests passed.
- Tests failed.
- Bugs discovered.
- Bugs fixed.
- Security findings.
- Roblox compliance findings.
- Performance measurements.
- Remaining limitations.
- GitHub branch.
- Commit SHA.
- Push verification.
- Next authorized task.

Clearly distinguish:

- Actually implemented functionality.
- Automated test results.
- Mock integration results.
- Real Roblox integration results.
- Physical MacBook validation.
- Assumptions.
- Unverified functionality.

Never fabricate test results, screenshots, measurements, commit IDs, or release artifacts.

---

## 39. FINAL ACCEPTANCE CRITERIA

The project is ready for stable release only when:

- The application builds successfully for ARM64.
- It installs and opens on the target Mac.
- Local account organization works reliably.
- Profiles persist after restart.
- Account groups work.
- Aliases and descriptions work.
- Official authentication workflows work as documented.
- Supported Roblox game launching works.
- Games and favorites work.
- Supported server utilities work.
- Browser navigation works.
- Account Utilities work through approved interfaces.
- Account Control displays accurate observable information.
- Settings persist.
- Themes work.
- Sensitive data is protected.
- Tests demonstrate acceptable reliability.
- Actual M1 performance is documented.
- GitHub contains current source code.
- Installation documentation is complete.
- Licensing requirements are satisfied.
- Unsupported legacy features are clearly documented.
- No misleading or nonfunctional features are presented as working.

All upstream features must be accounted for in the parity matrix, even when adapted or restricted.

The user must be able to obtain the latest validated build from the project's GitHub repository.

---

## 40. EXECUTION ORDER

Begin immediately.

First, inspect the destination repository and existing project state.

Then complete the upstream source-code audit, official Roblox policy research, feature parity matrix, licensing review, and macOS architecture decision.

Create or update the permanent project context files.

Proceed with the first authorized implementation milestone.

Continue independently through subsequent milestones.

Build, test, fix, document, commit, and push validated progress.

Do not request another prompt simply to continue ordinary development.

Do not treat the completion of this specification as completion of the application.

Your mission is to deliver a real, secure, lightweight, maintainable native macOS account manager for the user's MacBook Air M1 8 GB.

**BEGIN AUTONOMOUS IMPLEMENTATION.**

# SECTION 41 — MANDATORY AUTONOMOUS EXECUTION AND ENFORCEMENT PROTOCOL

## 41.1 — Permanent Project Authority

The complete REA Account Manager Master Implementation Prompt is the authoritative project specification within the authorized development scope.

Treat every requirement as mandatory unless it is:

- Superseded by an explicit user instruction.
- Technically impossible and supported by documented evidence.
- Incompatible with current Roblox regulations.
- Incompatible with security requirements.
- Blocked by unavailable permissions, hardware, or external dependencies.
- Overridden by applicable system or tool restrictions.

Do not silently reinterpret, simplify, remove, or ignore requirements for convenience.

Do not replace the requested production application with a prototype.

Do not declare completion based on partial implementation.

## 41.2 — Persistent Instruction Storage

At the beginning of development, save the complete master prompt as:

`MASTER_PROMPT.md`

Create and maintain:

- AGENTS.md
- REQUIREMENTS.yaml
- TASKS.yaml
- CHECKPOINT.yaml
- PROJECT_STATE.md
- DECISIONS.md
- FEATURE_PARITY_MATRIX.md
- EVALUATION.md
- BLOCKERS.md
- CHANGELOG.md

These files constitute the permanent project context.

Before every new development session, read these files and reconcile them with the actual repository state.

Never rely exclusively on conversation memory.

## 41.3 — Mandatory Requirements Registry

Convert every applicable requirement from the master prompt into a uniquely identifiable requirement.

Examples:

- REQ-ACC-001: Create local account profiles.
- REQ-ACC-002: Remove local account profiles.
- REQ-ACC-003: Support account aliases.
- REQ-AUTH-001: Official Roblox authentication.
- REQ-SEC-001: Secure Keychain storage.
- REQ-GAME-001: Validate Place IDs.
- REQ-MAC-001: Native ARM64 compilation.
- REQ-PERF-001: Measure memory consumption on M1.
- REQ-GIT-001: Push validated milestones.

For every requirement, maintain:

- Requirement ID.
- Original master prompt section.
- Description.
- Dependencies.
- Implementation status.
- Associated source files.
- Associated tests.
- Verification evidence.
- Remaining limitations.

No requirement may disappear from the registry.

## 41.4 — Continuous Autonomous Development Loop

Repeat the following process within the available execution environment:

1. Read permanent project instructions.
2. Inspect Git status and repository state.
3. Read the current checkpoint.
4. Identify unfinished requirements.
5. Select the next highest-priority unblocked task.
6. Research relevant technical documentation.
7. Implement the required functionality.
8. Build the application.
9. Run relevant automated tests.
10. Inspect failures.
11. Diagnose and correct errors.
12. Repeat failed tests within reasonable retry limits.
13. Execute regression tests.
14. Review security and Roblox compliance.
15. Update implementation evidence.
16. Update project documentation.
17. Commit validated changes.
18. Push the commit to the authorized GitHub repository.
19. Verify the remote commit.
20. Update the recovery checkpoint.
21. Select the next unfinished task.

Do not request routine permission to perform these steps.

The user has authorized ordinary development, debugging, testing, documentation, commits, and pushes within the specified project scope.

## 41.5 — No Unnecessary Questions

Do not ask the user:

- Whether to continue.
- Whether to implement the next milestone.
- Whether to fix ordinary errors.
- Whether to run tests.
- Whether to update documentation.
- Whether to make an authorized commit.
- Whether to push validated project changes.
- Which routine implementation technique to use.

Make evidence-based technical decisions independently.

Document important decisions in DECISIONS.md.

Only ask questions when the answer is genuinely necessary and cannot reasonably be determined from existing requirements, documentation, source code, or available tools.

## 41.6 — Blocker Isolation

When encountering a blocker:

1. Identify the exact cause.
2. Collect relevant evidence.
3. Consult authoritative documentation.
4. Attempt reasonable permitted solutions.
5. Test potential solutions.
6. Record unsuccessful attempts.
7. Document the unresolved blocker.
8. Identify independent tasks that can continue.
9. Continue those tasks.

Do not stop the entire project because one feature is blocked.

Do not repeatedly attempt the same unsuccessful solution without new evidence.

Never bypass security protections, Roblox regulations, user permissions, or tool restrictions to resolve a blocker.

## 41.7 — Context Recovery

Before approaching a context-window limit, execution limit, or session termination:

- Save all important implementation decisions.
- Update CHECKPOINT.yaml.
- Update TASKS.yaml.
- Record current test results.
- Record modified files.
- Record the last verified commit.
- Record unresolved errors.
- Identify the exact next task.
- Preserve any unfinished work safely.
- Commit and push validated changes where possible.

A new agent session must be able to resume without reconstructing the entire conversation.

Do not falsely claim that a new session will start automatically unless a functioning authorized orchestration mechanism actually exists.

## 41.8 — Mandatory Quality Gates

A task must not be marked VERIFIED unless its relevant acceptance criteria have passed.

Required gates include:

GATE 01: Requirements traceability.

GATE 02: Successful compilation.

GATE 03: Relevant unit tests.

GATE 04: Regression tests.

GATE 05: Security review.

GATE 06: Roblox regulatory compliance.

GATE 07: Functional behavior validation.

GATE 08: Documentation update.

GATE 09: Git commit verification.

GATE 10: Remote push verification.

GATE 11: ARM64 architecture verification where applicable.

GATE 12: Actual hardware validation where required.

If a gate cannot be executed, mark it as NOT RUN and explain why.

Never substitute mock results for physical MacBook validation.

## 41.9 — Automated Requirement Enforcement

Create an automated validation system within the repository.

Suggested scripts:

- scripts/validate_requirements.py
- scripts/validate_checkpoint.py
- scripts/run_tests.sh
- scripts/check_security.sh
- scripts/check_arm64.sh
- scripts/check_release.sh

Where appropriate, integrate these checks into GitHub Actions.

The validation system should detect:

- Missing requirement IDs.
- Requirements without implementation references.
- Verified requirements without test evidence.
- Missing required documentation.
- Failed tests.
- Invalid checkpoint state.
- Exposed secrets.
- Incorrect build architecture.
- Incomplete release artifacts.
- Unresolved release-blocking issues.

Prevent release approval when mandatory checks fail.

## 41.10 — Independent Evaluation

After every significant milestone, perform an independent evaluation of the implementation.

Act as a critical quality assurance reviewer.

Check the actual source code and test results instead of accepting previous agent claims.

Look for:

- Placeholder implementations.
- Empty button handlers.
- Hardcoded fake responses.
- Missing error handling.
- Incorrect completion status.
- Unimplemented requirements.
- Security regressions.
- Excessive memory consumption.
- Windows-only dependencies.
- Invalid macOS assumptions.
- Unsupported Roblox integrations.
- Misleading interface behavior.

If additional reviewer agents are available, use them when beneficial.

The implementation agent remains responsible for fixing verified findings.

## 41.11 — GitHub Synchronization

Use only the authorized destination repository:

https://github.com/gilronald14/Account-Manger-for-MAC.git

After meaningful validated milestones:

- Commit changes.
- Push to the appropriate authorized branch.
- Verify the remote SHA.
- Record the commit in project documentation.

Do not force-push.

Do not overwrite unrelated user changes.

Do not commit account credentials, authentication cookies, tokens, or private user information.

## 41.12 — Completion Enforcement

The following statements are prohibited unless supported by evidence:

- All features are implemented.
- The application is fully functional.
- All tests passed.
- MacBook Air M1 compatibility is verified.
- The application is safe from Roblox account bans.
- The release is production-ready.
- GitHub has been successfully updated.

Generate a final requirements coverage report before declaring completion.

Calculate coverage using the actual requirements registry.

Report verified, implemented, adapted, restricted, blocked, and unfinished requirements separately.

## 41.13 — Authorized Stopping Conditions

Stop or request essential user involvement only when:

1. All authorized work is completed and validated.
2. No independent unblocked tasks remain.
3. Interactive Roblox authentication is necessary.
4. Required physical MacBook testing cannot be performed remotely.
5. Required permissions or credentials are unavailable.
6. An irreversible operation requires explicit authorization.
7. The execution environment reaches a genuine technical limit.
8. The user explicitly requests a stop.

When stopping, save the complete project state and explain the exact reason.

Do not ask for permission merely to begin the next ordinary milestone.

## 41.14 — Execution Command

BEGIN AUTONOMOUS DEVELOPMENT.

Follow the complete master implementation prompt and this enforcement protocol.

Research, implement, test, evaluate, fix, document, commit, push, and continue within the authorized scope.

Maintain evidence for every completion claim.

Do not wait for additional instructions when independent authorized work remains.
