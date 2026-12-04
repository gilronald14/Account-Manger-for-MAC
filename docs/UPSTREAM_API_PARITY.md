# Original RAM API and REA native parity

Audited December 4, 2026. Permanent reference: [RAM GitBook](https://ic3w0lf22.gitbook.io/roblox-account-manager/), including its master.md API index, and [Windows source c2b13d1](https://github.com/ic3w0lf22/Roblox-Account-Manager/tree/c2b13d146d5db609d499870145e8d2dff2506581). Source routing is in AccountManager.cs; WebServer.cs supplies the listener. This is the manager's local API, not a Roblox API. REA supplies native actions, not a compatible HTTP listener.

| Upstream operation | REA equivalent / decision | Evidence and remaining work |
| --- | --- | --- |
| GetAccounts, group filtering | Local profile list, group/search filtering, explicit username copy | Existing organizer/group/native suites; local metadata does not authenticate accounts. |
| GetAccountsJson | Versioned bounded metadata backup/import, synthetic migration template | Existing model/native backup tests; no cookies/CSRF tokens. Dedicated selected/group-filtered metadata JSON export is a genuine outstanding convenience, not full authenticated API compatibility. |
| GetAlias / SetAlias; GetDescription / SetDescription | Native profile editor and persisted metadata | Shared validation, stale-write protection, native metadata/restart tests. |
| AppendDescription | Existing editor can extend text manually | Windows source concatenates supplied body without an automatic separator. A dedicated validated append operation/action is an ordinary remaining gap; do not silently replace description or bypass metadata bounds. |
| GetField / SetField / RemoveField | Native custom-field editor | Shared model construction/decode/import credential-name/known-marker guard; atomic failed imports and protected recovery tested. Guard is not comprehensive free-text secret detection. |
| LaunchAccount | Explicit official experience/browser handoff | Adapted. Selected local record does not choose the browser/Player account. No batch or authenticated launch parity. |
| SetServer | Per-profile public Place ID / optional Job ID reference, explicit copy | Persisted validated UUID association; copying does not join or guarantee availability. |
| SetRecommendedServer | Public-server current-page least-populated / shuffle selection | Adapted page-local utility; does not configure subsequent Roblox matchmaking. Native sorting/filter/pagination tests passed. |
| FollowUser | Explicit public profile navigation / official Join when offered | No hidden presence or follows-disabled bypass; no automatic authenticated follow/join. |
| SetAvatar | Manual public avatar preview and official website navigation only | Upstream mutates the authenticated avatar. REA's read-only preview is not equivalent and does not change outfits. |
| BlockUser / UnblockUser / UnblockEveryone / GetBlockedList | User manages social/privacy settings on Roblox | No delegated bulk social mutation or protected-list collection. |
| GetCookie / GetCSRFToken / ImportCookie | Restricted; no equivalent endpoint | Never collect, expose, import or replay credentials. |

The master settings and backup requirements remain applicable. This audit adds no localhost listener, account-secret export, client modification or automated social action. See [feature parity matrix](FEATURE_PARITY_MATRIX.md), [security boundary](CREDENTIAL_METADATA_BOUNDARY.md) and [multi feasibility](MULTI_ROBLOX_FEASIBILITY.md). The 416 registry entries overlap and are not 416 independent features.

## Verified integrated baseline

Main f574add94f5349bae552043b10af580be1afab16 passed [ARM64 47277722446](https://github.com/gilronald14/Account-Manger-for-MAC/actions/runs/47277722446): 82 XCTest, three orchestration tests, credential/records validation, ARM64 package/DMG/ZIP/SHA checks, packaged workspace and restart. [Artifact 15815000029](https://github.com/gilronald14/Account-Manger-for-MAC/actions/runs/47277722446/artifacts/15815000029). Exact-main native favorites [47277722414](https://github.com/gilronald14/Account-Manger-for-MAC/actions/runs/47277722414) also passed. Runtime source is unchanged from 17afb004 (0.4.2 build11).

Hosted native column reorder/width and handoff sorting remain recorded in ACCOUNT_ORDERING.md. Browser handoff is not observed gameplay. Actual published update-asset transfer/Save interaction, physical M1, live Player and concurrent accounts remain NOT RUN. Multi remains BLOCKED / NOT DELIVERED; RC OPEN; ad hoc/not notarized.

## V14 implementation result

The two native gaps are now implemented: validated append and selected/group metadata export. d28fd4b full47284690775 passed87XCTest+3;nativeutilities47284705063 passed actualdialogs/Save,exactconcatenation,hostparsedscopes andtworestarts. No secretHTTP endpoints introduced. Remaining authenticated avatar/social/credential/Player operations retain their adapted/restricted/blocked scope.
