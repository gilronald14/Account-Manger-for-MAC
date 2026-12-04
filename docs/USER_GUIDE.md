# Account workspace

Use **Add Profile** for a local profile or a username-only import. **Edit** opens aliases, descriptions, notes, custom fields, group, and preferred public experience. A profile remains local metadata. Optional public user IDs or HTTPS Roblox profile URLs are user-entered information, not proof of account ownership or sign-in. Saved public IDs support copy/profile-page actions when usernames are visible. Selection is saved in the same protected organizer and restored only for available rows. Filtering, collapsing or deleting a selected row clears its selection; clearing a filter does not select it again. Importing a backup creates new local IDs and does not restore selection. Expanded details show **Local profile created** and **Details last saved**; older imported profiles show **Unknown** until applicable details are saved. These dates describe this organizer, not the age of a Roblox account. Browser handoff history is recorded separately.

- Use **View → Account Columns** (or General settings) for a native table. Drag a header separator to resize; choose optional fields in **View → Visible Account Columns**. Widths and visibility persist. Scroll horizontally to reach fields beyond the pane. **Order → Manage Groups** keeps group actions available in this view. The original List remains the default.
- In **Order**, add a group or switch between alphabetical, recent handoff, and manual profile order. Use a group's context menu to rename, collapse, reorder, or remove it. Removing a group keeps its profiles.
- For manual ordering, clear search and either drag a profile onto a row above it in the same group or use the up and down commands.
- Hide Usernames masks the dedicated username field and removes username search and copy actions. Alias and group text remains visible.
- Expand **Profile details** to add, rename or remove custom non-sensitive fields. Names must be nonempty and unique, with at most ten fields. Obvious credential names and known cookie markers are rejected, but this is not complete secret detection. Keep all sign-in information in Roblox or your password manager.
- Group deletion requires confirmation and retains member profiles as ungrouped entries. Empty groups and collapse state persist across restart.
- **Backup** exports readable JSON of local metadata and public favorites. Keep it private. Import validates and merges backup versions 1 and 2. Existing entries take precedence.

Select a visible profile with a public ID to see **Load Public Avatar**. It performs one manual public image request; nothing loads automatically. The preview stays in memory and clears when switching profile/ID, masking identities or leaving the view. Images never enter metadata backups. Unavailable or rate-limited images are reported honestly.

# Roblox and experiences

Use **Open Roblox** to sign in, switch accounts, visit settings, or browse experiences in the system browser. Confirm the active account before selecting Play. Choose **Open Preferred** for the selected profile's saved public experience or open a favorite.

Search favorites by name or Place ID; clear search to restore the list. Favorite order is independent of recent browser handoffs and survives restart and backup recovery.

Use the experience actions menu to rename a favorite without changing its place ID or history, or open public server information for that place. Sorting and filtering apply to the displayed page. Copy a public Job ID for reference, or open the official experience page to choose a server on Roblox. **Open Private Server Link** hands a validated invitation to Roblox, where eligibility is checked.

**Account Control** shows the selected local profile, last browser action, and OS-visible verified Player processes separately. It can request activation of a verified Player window and displays thermal status and memory-pressure signals. Multi Roblox remains unavailable.

# Settings and diagnostics

Open Settings for profile masking, display density, text size, appearance, accent, recent history length and diagnostics. **Export Diagnostics** writes a local JSON file containing app version, system version, architecture, installed memory and thermal status.

Open **Settings → Appearance** for System, Light or Dark mode and native accent choices. **Customize Theme…** edits a named profile-row palette, font size, density and panel headings. Saving replaces the current custom palette. Colors must meet the editor's contrast checks before they can be applied. Controls and section headers keep native macOS colors.

**Export Theme…** saves only presentation fields. **Import Theme…** validates a version 1 theme before applying it; an unsupported or unreadable file leaves the current settings in place. **Use Native Colors** clears the custom palette while retaining other preferences. **General → Reset Preferences** requires confirmation and restores display defaults without deleting accounts or experiences.

Use **Command-N** to create a local profile, **Command-F** to focus profile search, and **Return** in search to move focus to the profile list. Select a profile with the arrow keys and use **Command-E** to edit it. **Return** saves a valid editor, **Escape** cancels, and **Command-comma** opens Settings. Workspace commands are disabled while a modal sheet is active.

Use **General → Check for Updates** to check published stable versions. No published release is a normal result. A newer version offers its GitHub release and notes page for your review. **Browse REA Builds** opens development builds separately. Checks do not download,install or rewrite organizer data. Keep backups before manually changing builds; package integrity and signing remain separate checks.


When the workspace is narrow,action controls wrap onto another row so their labels remain readable. Drag the window edge or pane divider to resize the workspace.


For metadata migration from another organizer,use [the JSON migration guide](METADATA_MIGRATION.md). REA imports public usernames,aliases,groups and favorites; it does not convert Windows login/session databases.


When a newer stable release provides a supported package and published digest,**General → Check for Updates → Download and Verify…** offers ZIP or DMG. Confirm the download,wait for verification,then choose where to save. A missing or unsuitable package leaves downloading unavailable. REA does not install or open it. Integrity verification against GitHub does not replace Apple signing/notarization checks;back up your organizer and review release notes before manually changing builds. With no published stable release,you will see the normal no-release message.

See [Account ordering](ACCOUNT_ORDERING.md) for manual order,local browser-handoff sorting and native column dragging.

## V14 native settings and metadata utilities

Open Settings with Command-comma. Behavior offers explicit launch-at-login and generic browser-handoff notification opt-ins, date region, optional local inactivity, global image disabling and page-local least-populated shuffle preference. Nothing signs in for you. Login items may require System Settings approval; unsupported installations show unavailable. Notification permission is requested only when you turn it on. Changing either choice is reversible.

Appearance → Reset Appearance restores palette/text/density/headings without changing privacy,startup or notifications. General → Reset Preferences also restores Account Control refresh/status settings,turns off login/notification/diagnostic choices and preserves profiles/favorites. macOS notification permission itself is unchanged. An unregister error leaves other preferences intact and explains the issue.

Diagnostics offers optional bounded local event logging, public-image clearing and an explicit public-server API status check. A successful status concerns one request,not all services or Player authentication. No request runs automatically. The log has fixed generic events only and stays in memory. About links official password-manager and graphics instructions.

Choose one profile,then Profile Utilities → Append Description… to add non-sensitive text without an automatic separator. Existing250-character validation applies; Cancel leaves it unchanged. Backup → Export Selected Profile Metadata… or a group's Export Group Metadata… saves portable version2 JSON for only those profiles/groups. Scoped exports exclude favorites and browser-handoff history. Files are unencrypted metadata: review the warning and store them privately. Import remains the existing organizer merge;existing aliases/data are preserved under its duplicate rules.

See [behavior settings and validation limits](BEHAVIOR_PREFERENCES.md),[upstream API comparison](UPSTREAM_API_PARITY.md) and[pinned Mac feasibility research](MULTI_ROBLOX_FEASIBILITY.md). Multi Roblox remains disabled and undelivered;these settings do not enable concurrent signed-in Players.
