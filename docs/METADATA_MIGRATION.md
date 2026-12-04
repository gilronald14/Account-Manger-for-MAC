# Move public metadata into REA

REA imports local profile metadata, not Windows sign-in sessions. You must sign in on the official Roblox website separately. A local username, public user ID or saved Job ID does not prove account ownership.

For a short username list, use **Add Profile → Import Usernames** and paste one username per line. Do not include passwords or cookies.

For aliases, groups, descriptions or favorites, start with [the JSON example](examples/metadata-import.json). The names and identifiers in that file are synthetic examples, not accounts provided by REA. Replace the public usernames, labels, groups and experience Place IDs you want to organize. Remove unused entries. Keep `version: 2`, valid UUID `id` fields and the JSON structure. Profile IDs are reassigned during merge; they are local record identifiers, not Roblox user IDs. The example contains no login information.

Use **Backup → Import Organizer Backup** to select the JSON. REA validates the complete bounded payload before applying the merge. The file must be smaller than 1,000,000 bytes. Invalid entries reject the merge. Existing profiles are matched by case-insensitive username and retained; importing does not overwrite their labels or metadata. Favorites are matched by Place ID. Group names are matched exactly. Importing the same example twice does not create duplicate profiles or favorites.

Do not select the Windows manager's AccountData database, browser data or an exported authentication/session database. REA does not decrypt DPAPI data or migrate Roblox cookies, passwords or login sessions. This template is a public-metadata migration route, not an automatic Windows database converter.

## Fields and limits

- `username`: up to 20 ASCII letters, digits or underscores.
- `label`: optional display alias up to 60 characters; keep the key, even if its value is empty.
- `group`: optional name up to 60 characters.
- `description`: optional text up to 250 characters.
- `customFields`: optional list of up to ten unique name/value pairs; names up to 40 characters and values up to 250. Use public metadata only.
- `preferredPlaceID`: optional numeric Place ID or validated public Roblox experience URL.
- `publicUserID`: optional positive public Roblox user ID or public profile URL. It does not authenticate a profile.
- `preferredJobID`: optional canonical UUID reference requiring a preferred Place ID. It does not open a specific server or establish that a server is active.
- `favorites`: public Place IDs with nonempty names up to 60 characters.
- `groups`: names and collapsed state; omit dates unless you have valid REA-format metadata.

The JSON file is readable plaintext. Store it where other users and unwanted sync services cannot read it; remove working copies when no longer needed. The import is merged into REA's login Keychain organizer. Exported metadata backups remain readable plaintext and require the existing explicit warning/confirmation. This guide does not provide password-protected portable backups or weaken Keychain storage.

The committed example is validated through the real organizer merge in the Swift test suite. Native backup import/recovery is tested separately; physical Mac login Keychain authorization remains untested.
