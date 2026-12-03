# Public profile and avatar sources

Reviewed December3,2026 against Roblox's current Creator Hub reference.

- [Users domain](https://create.roblox.com/docs/cloud/reference/domains/users): username-to-user lookup is listed as experimental and does not require authentication. Detailed single-user retrieval is marked not recommended. No authenticated account or sensitive user endpoints are used.
- [Thumbnail reference](https://create.roblox.com/docs/cloud/reference/features/thumbnails): avatar headshot retrieval is listed as stable with no authentication required. This supports investigating optional public images; it does not establish account ownership, browser identity or Player identity.
- [User profile reference](https://create.roblox.com/docs/cloud/reference/features/user-profiles): distinguishes public profile data from cookie-authenticated account changes.

The first implementation stores an optional, explicitly user-entered public profile ID and canonical official profile URL. It does not resolve names, authenticate users, prove ownership, fetch private information or fetch images. Only positive integer IDs and exact HTTPS Roblox profile routes are accepted; credentials, ports, queries, fragments and lookalike hosts are rejected. The field is included in metadata backups, masked in the privacy editor and unavailable to copy/navigation actions while username masking is enabled. Existing profiles decode without the new field.

## Optional avatar preview staging

The isolated avatar branch adds a manual Load Public Avatar control for one selected, visible, unmasked local profile with a user-entered ID. No request is made on launch, selection or automatic refresh. The official [thumbnail Swagger specification](https://thumbnails.roblox.com/docs/json/v1) was read directly on December3,2026: userIds is required;150x150 and Png are valid options; isCircular=false is supported.

Metadata is fetched only from thumbnails.roblox.com. Only a completed, matching target ID with an HTTPS tr.rbxcdn.com image URL is accepted. Credentials, ports, queries, fragments and alternate hosts are rejected. Both sequential reads reuse the extracted V11 bounded transport: ephemeral cookie/credential/cache-free sessions,262144-byte caps,15-second request/20-second resource limits, no redirects, immediate invalidation. Failures show unavailable/rate-limited status; no automatic retry or alternate private API is attempted.

The app validates PNG bytes, a single frame and pixel dimensions up to256 by256 before display. Only one in-memory preview is held. Changing public ID, hiding identity or leaving the view cancels the request and clears the image; request-generation checks reject stale completion. No avatar data is stored in Keychain or metadata backups. This is not a Roblox identity verification and does not alter the client.

Provider, HTTP routing, rejected destinations/rate limits and image validation have new focused tests. Results are pending; no live avatar or physical M1 claim is made.
