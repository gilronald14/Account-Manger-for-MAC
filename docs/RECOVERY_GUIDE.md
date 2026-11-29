# Recovery

REA saves data to the login Keychain and preserves the prior payload when a save fails. If access is denied, confirm your login Keychain is unlocked, then choose Retry Keychain. If the payload cannot be decoded, preserve the Keychain item and record the error. Deletion permanently discards the organizer and should be used only if you intend to start over.

For development recovery, start from CHECKPOINT.yaml, confirm the current Git branch and exact CI result, and check TASKS.yaml and BLOCKERS.md. The previous verified commit is the most recent confirmed checkpoint when that file was updated.

Use Backup > Export Organizer Backup to save a JSON copy of profiles and public favorites. Store it privately because it is readable text. Import validates the file and merges new entries while retaining existing entries. Recent history and private invitations are excluded.
