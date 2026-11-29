# Phase 0 audit

Reviewed November 30, 2026 (Asia/Manila). The destination repository was empty at checkout.

## Upstream and Mac candidates

[Roblox Account Manager by ic3w0lf22](https://github.com/ic3w0lf22/Roblox-Account-Manager) is archived. Audit baseline: commit `c2b13d146d5db609d499870145e8d2dff2506581`, GPL-3.0. The checked-out source includes a Windows Forms solution, native Windows dependencies, a browser login and session handling layer, credential storage, client settings and process controls, and local HTTP/WebSocket services. Relevant source areas include AccountBrowser, Account, AccountManager, Cryptography, ClientSettingsPatcher, RobloxProcess, WebServer, and Nexus. The audit was static.

The verified [intraducine Mac repository](https://github.com/intraducine/Roblox-Account-Manager-Mac) describes separate Roblox client copies and data folders. The verified [CodySimonds65 repository](https://github.com/CodySimonds65/robloxaccountmanager) describes separate login sessions and an Avalonia macOS frontend under validation. Both were evaluated from their published descriptions. REA uses an original SwiftUI implementation and incorporates no upstream or candidate code, artwork, or binaries. Any future reuse requires a separate license review, including GPL source and notice obligations where applicable.

## Policy decisions

- The [Terms of Use](https://en.help.roblox.com/hc/en-us/articles/115004647846-Roblox-Terms-of-Use), effective November 1, 2026, restrict unauthorized access, circumvention and reverse engineering of Roblox's services. The [Community Standards](https://about.roblox.com/community-standards) prohibit cheating and misuse of Roblox systems. REA opens public HTTPS pages through the system browser and leaves Roblox authentication and gameplay to Roblox.
- Roblox's [anti-cheat guidance](https://en.help.roblox.com/hc/en-us/articles/24275616578708-Anti-cheat-Messages) requires the official, unmodified client. REA keeps Roblox's client installation, settings and processes outside its control. Follow Roblox's [official installation and play flow](https://en.help.roblox.com/hc/en-us/articles/204473560-How-to-Install-and-Play-Roblox) from the experience page.
- The [web Account Switcher](https://en.help.roblox.com/hc/en-us/articles/21037888001044-Account-Switching) supports up to five accounts for eligible users aged 13 or older without parent privileges. Roblox may take action on accounts it associates with the same user. REA entries are local labels and carry no login state. Users confirm the active account on Roblox before playing.
- [Open Cloud OAuth 2.0](https://create.roblox.com/docs/cloud/auth/oauth2-overview) is documented for delegated API access. This organizer needs no API access and requests no OAuth scopes. Any future integration needs its own design review against the documented authorization and app registration requirements.
- [Custom experience rules](https://en.help.roblox.com/hc/en-us/articles/203312500-Understanding-Custom-Experience-Rules-on-Roblox) can govern play and alternate-account use, subject to platform rules. Read the relevant experience rules and direct appeals for custom-rule bans to the creator. Neither the organizer nor this review can guarantee that an account will avoid enforcement.

See the [upstream compatibility review](upstream-compatibility.md) for the release baseline, subsystem map, and simultaneous-play requirement.
