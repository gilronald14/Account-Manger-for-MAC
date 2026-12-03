# Recovery

REA keeps organizer metadata in your login Keychain. If access is denied, unlock the login Keychain using macOS and choose Retry Keychain. Access errors are not treated as corrupted data. Any system Keychain authorization is handled by macOS; REA has no Keychain-password entry form.

If stored metadata cannot be decoded, choose **Restore Organizer Backup…** or **Backup → Import Organizer Backup**. REA validates the file before offering a confirmation showing profile and experience counts. Canceling leaves stored data unchanged. **Preserve and Restore** first copies the unreadable bytes into a separate protected Keychain item, then replaces the primary organizer. Archive failure or a changed revision stops replacement. Recovery archives use service `com.gilronald14.rea` with account `organizer-recovery-<UUID>`; keep them private.

Normal backup import merges validated metadata while retaining existing entries. Export produces readable JSON of local profiles and public favorites; recent handoff history and private invitations are excluded. Store backup files privately.

Hosted tests use unique synthetic services, not a normal user's organizer. Normal-user Keychain authorization and signed-app upgrade behavior remain physical acceptance checks. Do not deliberately corrupt real saved data to test recovery.

For development recovery, read CHECKPOINT.yaml, actual remote HEAD and associated CI results. A checkpoint identifies the latest verified source separately from unverified subsequent work.
