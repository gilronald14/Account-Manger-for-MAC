# Saved public Job ID reference

A profile may optionally retain a public server UUID with a preferred Place ID. The value is a local reference, not a launch ticket, private invitation or proof that a server is still available. REA does not join that Job ID or connect a selected local profile to a Roblox session.

The model accepts only a complete hyphenated UUID, normalizes uppercase to lowercase, and requires a validated preferred Place ID. A blank Job ID explicitly clears it. Clearing the preferred place while retaining a Job ID is rejected. Changing its canonical Place ID while retaining the same saved Job ID is also rejected atomically; clear or replace the Job ID first. Equivalent numeric Place IDs preserve the reference. Existing edit, group, handoff and validated backup paths retain both fields; backup imports still create new local profile IDs and omit selection/history.

Profile details use a secure field while Hide Usernames is on. Copy Saved Public Job ID is available from visible unmasked profile context menus in both views, with the native table rechecking the current UUID, enabled state and masking when invoked. No additional network request or client action is introduced.

Three model tests cover canonicalization/rejection, preservation/clear/reload/backup behavior and legacy/atomic invalid-backup handling. The native metadata suite adds invalid-value rejection, canonical restart/recovery, copying, masking and explicit clearing. These checks are pending execution for this branch; physical M1, real server availability, live Player and Multi Roblox remain unverified/blocked as applicable.
