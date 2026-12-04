# V13 independent security source audit

December 4, 2026. One focused independent Codex reviewer inspected runtime c7819a8 and rechecked the correction at 7de4faa. The reviewer executed no tests, exploit, downloads, browser handoff, live Player or physical hardware checks.

## Scope and finding

Reviewed Keychain revision checks/locking/recovery, bounded atomic import/export, official URL/private invitation boundaries, avatar/server transport and image/cancellation limits, Player observation/activation identity checks, diagnostics/privacy and manual release checking. Prior update/layout source findings were reused.

One P2 policy defect blocked security acceptance: credential-like custom fields were rejected only by the editor, while backup/primary decoding could retain them. Shared AccountField construction/decoding now applies the same policy. The reviewer found no echo, partial mutation, silent filtering or recovery-byte loss in the correction. See CREDENTIAL_METADATA_BOUNDARY.md.

No additional concrete defect was found in that reviewed scope. This is not whole-product functional acceptance or a guarantee against all secret content in arbitrary text.

## Executed validation by the supervisor's CI

Corrected runtime7de4faa passed full ARM64 run47250195673:75 XCTest plus3 orchestration tests,credential/record validation,ad hoc app,mounted DMG,ZIP/SHA-256 and packaged workspace/restart. Artifact15800945396. The three added tests cover field construction/decoding,atomic import/primary rejection and isolated Keychain preservation/archive/reexport. Native metadata47250194592 and unreadable recovery47250198001 passed; unreadable captures15800655282. Reviewer source hold and correction validation hold are resolved for this defect.

## Limits and future work

Exports intentionally contain readable metadata after warning. Masking leaves aliases/groups visible. Player observation does not identify signed-in accounts. Activation rechecks PID,launch date andpath against its cached static bundle-signature result. No in-app executable download/install or client alteration was present in the audited runtime.

The planned verified-download feature and additional settings require focused review of their later diffs. Production signing/notarization,normal-user Keychain authorization,physical M1,live Player and final integrated artifact/source verification remain separate. Release candidate stays OPEN.
