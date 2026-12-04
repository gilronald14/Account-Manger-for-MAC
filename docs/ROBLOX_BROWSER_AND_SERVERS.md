# Roblox browser and public servers

Reviewed November 30, 2026. This feature keeps account sign-in in the default browser. REA opens Roblox sign-in, the account switcher entry page, account settings, Quick Login and account security help, and experience charts. Public username search opens a Roblox search page for the explicitly selected local profile. The search action should be hidden when username masking is enabled. [Account Switching](https://en.help.roblox.com/hc/en-us/articles/21037888001044-Account-Switching) · [Quick Login](https://en.help.roblox.com/hc/en-us/articles/360056582012-Quick-Login) · [Keep Your Account Safe](https://en.help.roblox.com/hc/en-us/articles/203313380-Keep-Your-Account-Safe) · [Roblox Charts](https://www.roblox.com/charts)

## Public server listing

The Roblox Creator Hub documents the `games.roblox.com` public server listing with an unauthenticated option. REA submits a read-only HTTPS request for ten entries by numeric place ID. An anonymous web request on the review date returned ten public server records for a public test experience and provided a next-page cursor. Only the response shape and aggregate counts were inspected. REA's decoder retains server Job ID, player count, maximum players and the page cursors. Player identity fields, tokens and other data are discarded. An ephemeral network session rejects redirects and avoids cookie handling, credential storage and cache persistence. [Roblox Games API reference](https://create.roblox.com/docs/cloud/reference/domains/games)

Public server sorting, filtering, least-populated selection and shuffle are scoped to the displayed page. Selecting or copying a Job ID does not join the server. Use the server choices on the official experience page. Requests are manual, bounded and cancellable when the sheet closes. The UI offers a retry after failure and tells the user to wait after rate limiting.

## Verification and remaining gates

- Model tests exercise official destinations, request host and canonical place handling, cursor encoding, no cookie handling, aggregate decoding, duplicate rejection and empty results.
- The documented API was independently checked without authentication. Hosted CI should avoid live network dependencies. Validate the actual app integration by opening a public experience, browsing multiple pages, filtering full servers, selecting a visible server, copying its Job ID and handing the experience page to the browser. Repeat with unavailable or rate-limited data if possible.
- Browser acceptance is a handoff only. Authentication, Player launch, account identity, sharing a server and multiplayer behavior require independent verification. REA does not automate Play or use raw Job IDs to launch.
- OAuth remains unavailable pending an owner-registered app and approval of a supported callback and scope design. The owner must use Roblox Creator Dashboard with an ID-verified account they control, register the app, configure minimum scopes and the agreed redirect, and complete program review when publishing. Do not provide a client secret to REA. Registration grants no authority to create Player sessions. [Roblox OAuth overview](https://create.roblox.com/docs/cloud/auth/oauth2-overview) · [Registration](https://create.roblox.com/docs/cloud/auth/oauth2-registration)
- REA uses whichever browser and browser profile handle the system HTTPS request. Profile-specific automated browser selection and direct Player account verification remain unavailable.
- Concurrent independently authenticated Player windows remain unavailable pending an official supported flow. Public server discovery does not alter that status. [Multi Roblox feasibility](MULTI_ROBLOX_FEASIBILITY.md)


## Hosted native evidence — December 4, 2026

The [official Games API reference](https://create.roblox.com/docs/cloud/reference/domains/games) lists the public servers endpoint with Cookie None (reviewed December 4). REA's bounded credential-free reader is unchanged. Stable accessibility identifiers were added to existing controls for native interaction checks.

Runtime c7819a8 passed full ARM64 run 47247524028: 71 XCTest plus 3 orchestration tests, record/credential checks, ad hoc app, mounted DMG, ZIP/SHA-256 and packaged workspace/restart. Artifact 15792524276. Hosted sample: 78,896 KiB resident and 1.38% CPU over 5.09 seconds; not physical M1, cold-start, peak or thermal evidence.

Test-only b9b5c45 passed native run 47248832680 on standard macOS 26 ARM64. Artifact 15799915003 includes both reviewed screenshots. The 1818 response had two distinct player populations, so Fewest/Most order assertions exercised actual differences. That response had no next cursor; pagination was honestly NOT RUN for that place. The 4924922222 response had ten full servers and Next/Previous was exercised. Hide Full filtering, least-populated selection, shuffle membership, copying a selected public UUID, refresh selection clearing, dismissal and organizer return passed. Tests do not assert statistical randomness or stable provider populations.

Earlier failures were automation issues, retained in task V13-509: a System Events property-name collision, incorrect segmented-name lookup and an unmaterialized AppleScript list reference. The final script reuses the existing Title/Description-aware helper and preserves strict input/order/copy assertions. No server logic or authentication was changed.

No sign-in, account ownership, browser handoff, specific-server join or Player operation was executed. Controlled native UI timeout/error/empty-provider branches, whole VoiceOver and physical M1 remain unverified. A separate credential-field import defect found during security audit holds product security acceptance pending its staged correction; passing server controls is not whole-product release approval.
