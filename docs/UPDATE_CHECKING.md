# Manual published-release checking

General settings offer Check for Updates and the existing Browse REA Builds link. The check runs only after an explicit click. It reads the authorized repository's public latest stable release; no account metadata,Roblox session or credentials are sent. No release is a normal result. Newer releases offer a canonical project release/notes link; equal or older versions do not offer it. Development builds remain on the separate Actions page.

Semantic Versioning precedence includes numeric component ordering,prerelease identifiers and ignored build metadata,with bounded ASCII parsing and an optional v tag prefix. Draft and prerelease responses are rejected even if the provider mislabels the tag. Response destinations must match the exact project release path; the browser link is reconstructed locally. The shared reader retains its262144-byte limit,request/resource timeouts,ephemeral credential-free configuration,redirect rejection and invalidation. HTTP404 has a separate internal result; existing public-server and avatar failure mappings remain unavailable. HTTP429 and403 with GitHub rate-limit headers are reported as rate-limited. There are no automatic retries or background checks. View cancellation/generation guards discard obsolete completion.

This implements release discovery and user-controlled release-note navigation. It does not verify or install release binaries. Verified download,production signing/notarization and optional beta distribution remain separate original requirements. User data is not rewritten during checks.

Five focused tests cover SemVer/hostile versions,stable payload and canonical URL validation,no downgrade/credential-free requests,HTTP outcomes with existing consumer mappings,and cancellation before networking. Existing transport assertions remain unchanged. A manually enabled full ARM64 workflow probe uses the actual packaged app and bundled version,then tests the accessible check control,status,release-link availability and separate development navigation. It fails rather than silently passing if GUI authorization or the live provider is unavailable. At1e37043, full ARM64 run47238511816 passed71 XCTest and3 orchestration plus packaging and packaged workspace/restart. The explicit packaged native probe passed the real no-published-release branch; capture15789921547 was visually inspected. Newer-release UI is covered by source/model tests,not a fabricated live release. A focused independent source reviewer found no blocker and ran no tests.

Primary references reviewed December4,2026:
- [GitHub latest published release API](https://docs.github.com/en/rest/releases/releases#get-the-latest-release)
- [GitHub REST rate limits](https://docs.github.com/en/rest/using-the-rest-api/rate-limits-for-the-rest-api)
- [Semantic Versioning2.0.0](https://semver.org/spec/v2.0.0.html)

The live unauthenticated endpoint returned404 during research. No stable release was published for testing.


## Verified manual package download (staged)

The original Master§29 verified-download/integrity implementation gap is being closed separately from metadata discovery. Newer stable releases may offer the exact ARM64 ZIP/DMG package names only when GitHub publishes an uploaded asset,size and valid sha256 digest. The user explicitly confirms downloading and chooses a destination after verification. Nothing is opened,installed or executed.

Metadata keeps the existing262KiB/no-redirect credential-free reader. Binary reads use a separate100MiB/120s bounded stream with64KiB buffers and private0700/0600 temporary storage. Only one canonical GitHub-to-release-assets.githubusercontent.com handoff is allowed; request headers are rebuilt without cookies/credentials and CDN query values are never displayed or stored. Missing/malformed digests leave downloading unavailable. Older/equal/unknown versions are refused.

Bytes and size are checked before saving; a sibling staging copy is checked again before replacing an existing chosen file. Cancellation/failure removes owned partial files and does not replace a prior destination. Saved files must retain macOS quarantine metadata. Integrity against GitHub metadata is not Apple signing,notarization,malware scanning or package execution. Public release permission/publisher trust and production signing remain separate.

Primary sources reviewed December4,2026:
- [GitHub release asset API](https://docs.github.com/en/rest/releases/assets#get-a-release-asset): browser_download_url,size,digest and200/302 handling.
- [GitHub runner network reference](https://docs.github.com/en/actions/reference/runners/github-hosted-runners): release-assets.githubusercontent.com for release downloads.
- [Apple quarantine resource key](https://developer.apple.com/documentation/foundation/urlresourcekey/quarantinepropertieskey) and [quarantine type](https://developer.apple.com/documentation/coreservices/klsquarantinetypewebdownload).

Seven synthetic tests and full ARM64/native no-release regression are pending. No published stable release exists at the last check; no release is fabricated or published to obtain a live download result. This remains an explicit live end-to-end validation limit. The app does not alter organizer data during downloads; preserve a metadata backup and review release notes before manually installing a future build.


First staged run47254467826 at17afb004 passed all82 XCTest+3 orchestration,package integrity and packaged workspace/restart. Optional live update check encountered a correctly reported GitHub rate limit; its availability-only probe failed and no package artifact was uploaded. The probe now verifies that exact expected rate-limit state,no release/download action and recovered manual button,while explicitly reporting live availability/binary transfer NOT RUN. Independent source review found no blocker and executed no tests. Complete corrected pipeline remains pending.


## Verified staged checkpoint

Test-onlyc6b8123 (same17afb004 app source) passed full run47255614305:82 XCTest+3 orchestration,all7new synthetic tests,ARM64/ad hoc app,mountedDMG,ZIP/SHA-256,packaged workspace/restart and explicit native update check. The actual provider response was no published stable release; screenshot15804165500 was inspected readable. Package artifact15804755288. No actual published asset/CDN transfer,native download Save-panel interaction,installation or execution was performed. A focused independent source reviewer found no concrete blocker and executed no tests. Hosted sample79,952KiB resident,0.20%CPU over5.07s is not physical M1,cold-start,peak or thermal evidence.
