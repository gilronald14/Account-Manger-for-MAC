# Regression matrix

| Workflow | Automated evidence | Physical M1 |
| --- | --- | --- |
| Original account schema loads | ProfileDetailsTests decodes a legacy profile | Not run |
| Edit, group, remove and import profiles | OrganizerTests and ProfileDetailsTests | Not run |
| Official experience and invitation URL validation | ExperienceDestinationTests and PrivateServerInvitationTests | Not run |
| Recent browser destinations | ProfileDetailsTests checks dedupe, reload and removal | Not run |
| Open browser and start official Player | Browser handoff code compiles | Not run |
| Package installation and update | ARM64 workflow verifies bundle, signature, disk image and checksums | Not run |
| Backup validation and idempotent merge | OrganizerBackupTests | Not run |
