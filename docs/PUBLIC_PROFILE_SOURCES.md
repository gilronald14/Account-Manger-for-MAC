# Public profile and avatar sources

Reviewed December3,2026 against Roblox's current Creator Hub reference.

- [Users domain](https://create.roblox.com/docs/cloud/reference/domains/users): username-to-user lookup is listed as experimental and does not require authentication. Detailed single-user retrieval is marked not recommended. No authenticated account or sensitive user endpoints are used.
- [Thumbnail reference](https://create.roblox.com/docs/cloud/reference/features/thumbnails): avatar headshot retrieval is listed as stable with no authentication required. This supports investigating optional public images; it does not establish account ownership, browser identity or Player identity.
- [User profile reference](https://create.roblox.com/docs/cloud/reference/features/user-profiles): distinguishes public profile data from cookie-authenticated account changes.

The first implementation stores an optional, explicitly user-entered public profile ID and canonical official profile URL. It does not resolve names, authenticate users, prove ownership, fetch private information or fetch images. Only positive integer IDs and exact HTTPS Roblox profile routes are accepted; credentials, ports, queries, fragments and lookalike hosts are rejected. The field is included in metadata backups, masked in the privacy editor and unavailable to copy/navigation actions while username masking is enabled. Existing profiles decode without the new field.

Optional public avatar display remains unfinished. Its future implementation needs credential-free bounded image requests, strict official thumbnail/CDN destinations, user control, cancellation, memory bounds and honest unavailable states. No automatic identity association is approved by this research.
