# Local account workspace

Groups are saved independently of their profiles. Older Keychain records derive groups from their existing memberships on load and gain stable group IDs at the next successful save. Group renaming retains identity and order. Deleting a group moves its profiles to the ungrouped section without removing their details.

Profile descriptions and custom fields are local metadata. Keep credentials and private invitation links out of these fields. A preferred game is a public Roblox destination. A recorded profile handoff identifies the local REA profile selected when the browser accepted a link. Confirm the actual signed-in account on Roblox before selecting Play.

Backup format 2 includes group names, order, and collapse settings, along with local profile metadata and favorites. Import accepts format 1 and reconstructs groups from named profiles. Both versions merge into existing data without replacing profiles or groups with matching names. Profile handoff history and timestamps are excluded from backups.

## Verification

AccountWorkspaceTests covers groups, legacy backup import, metadata preservation, and in-group ordering. On the target Mac, create and reorder an empty group, collapse it, and restart REA. Move and rename a profile with notes and custom fields, export and import a backup, and verify that the group and profile data survive. Use an authorized Roblox account only when exercising the separate browser sign-in flow.
