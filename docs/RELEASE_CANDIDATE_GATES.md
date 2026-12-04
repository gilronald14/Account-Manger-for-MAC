# Release candidate gates

These 25 gates track supported-scope readiness separately from physical acceptance and original Windows parity. The release candidate remains OPEN. Counts in REQUIREMENTS.yaml are records, not completed features.

| Gate | State | Evidence and remaining work |
| --- | --- | --- |
| RC01 · Upstream inventory | Audited | UPSTREAM_AUDIT.md and FEATURE_PARITY_MATRIX.md retain the upstream inventory and scope decisions. |
| RC02 · Requirements traceability | Partial | 416 overlapping records:161 planned,124 implemented,85 verified,23 adapted,19 blocked,4 restricted. Historical broad/atomic reconciliation remains open. |
| RC03 · Account management | Partial | Profile CRUD, duplicate rejection, description reopen and account/group ordering have hosted evidence. Custom-field CRUD/restart/native backup recovery, empty group creation/rename/member move/collapse/expand/confirmed deletion and persistent selection passed at3848bd0. Public metadata, manual selected-profile avatar and resizable/hidden columns have later hosted proof; saved public Job ID metadata now has66-test/native proof; broad authorization and accessibility remain open. |
| RC04 · Authentication and switching | Adapted | Official browser sign-in and account-switcher routing only. Actual authentication and owner-registered OAuth remain separate. |
| RC05 · Game launching | Adapted | Official public experience and private invitation handoff; selected local metadata is not Player identity. Real Player joining and Multi Roblox remain unverified/blocked. |
| RC06 · Game utilities | Hosted native core verified; broader scope open | Public-server native47248832680 passed varied sorting,HideFull,selection/copy/refresh and real Next/Previous;source/model bounds/failures tested. No specific-server joining,ping/FPS/region proof or full GUI failure matrix. |
| RC07 · Process monitoring | Partial | Read-only signed-application observation and activation; model tests do not verify live Player lifecycle or identity. |
| RC08 · Account Control | Partial | Packaged GUI opens/dismisses the panel. Local selection, browser handoff and OS observation remain distinct; live Player interaction is not verified. |
| RC09 · Settings and themes | Hosted supported settings verified; external permissions open | V14 behavior47284709186 passed native preferences,appearance-only/globalreset,controlflags,logs andtwo restarts. Actual OSlogin/notification approval/delivery,allVoiceOver/physical variants unrun. |
| RC10 · Storage and recovery | Hosted verified; physical open | Four real Keychain tests plus47059776717 verify original bytes, stale rejection, archive failure, invalid/cancel preservation, explicit restore and restart. Normal-user access/upgrades remain open. |
| RC11 · Independent security | Focused final deltas reviewed; production/hardware open | Existing credential/import/downloader corrections preserved;V14 research,metadata,settings/diagnostics/layout sources independently reviewed,corrections verified87-test/native. Reviewer executed no tests. |
| RC12 · Roblox regulation | Reviewed with limits | December4 official FAQ/Terms/account switching/OAuth/OIDC/OpenCloud/Community/anti-cheat/experience rules plusApple and5pinnedMac sources;no complete supported concurrentaccount candidate established,no impossible claim,no workaround enabled. |
| RC13 · Integrated GUI | Passing checkpoints; broader accessibility open | Native metadata,recovery,groups,selection,themes,columns/public metadata,saved Job IDs,narrow resizing,public servers and adapted handoff sorting have hosted evidence. Current source17afb004 packaged workspace/no-release UI passed;full VoiceOver/physical open. |
| RC14 · Unit tests | Passing87 staged | Source d28fd4b full47284690775 passed87XCTest+3orchestration;exact-main validation follows integration. |
| RC15 · Integration tests | Hosted passing; physical open | Actual Keychain recovery and GUI suites passed. Physical Keychain and browser-to-Player checks remain open. |
| RC16 · Regression | Passing staged checkpoint | d28fd4b full47284690775 andnativebehavior47284709186/utilities47284705063/diagnostics47284713019 passed. Exact-main follows push;physical/broaderaccessibility separate. |
| RC17 · Hosted macOS | Passing ARM64 | d28fd4b standard macos15 ARM64 full/native passed;not physicalM1. Earliermacos26 evidence retained. |
| RC18 · ARM64 | Passing checkpoint | Native runner/executable architecture and packaged app verified by full ARM64 workflow. |
| RC19 · Performance | Hosted sample;physical open | d28fd4b:79,680KiB resident,.20%CPU/5.05s;notcold-start/peakmemory/thermal/Playerload/physicalM1proof. |
| RC20 · Package and DMG | Passing0.4.2build14 staged | d28fd4b full47284690775/artifact15817716137 ARM64 ad hoc app,mountedDMG/ZIP/SHA verified;notnotarized. Exact-main package follows integration. |
| RC21 · Checksums | Passing staged package | 47255614305 verified ZIP/DMG SHA-256. No artifacts written to Windows drives;only captures streamed in memory. |
| RC22 · Documentation | Updated;final handoff open | PinnedMac/OAuth/API audit,behavior/nativeevidence,migration/security/update/ordering guides current;physical acceptance andbroadtraceability remain separate. |
| RC23 · GitHub synchronization | Checkpoint verified | Incremental non-force pushes preserve history. Verify final remote head and tested source/artifact revision before handoff. |
| RC24 · Independent final audit | Focused supported deltas audited;whole-product acceptance open | Reviews identified andcorrected four ordinarysettings omissions,headerlayout andcaller issues. No remaining sourceblocker in reviewedV14scope;no executedtests byreviewer,no whole-product/M1 certification. |
| RC25 · Ordinary unblocked defects | No known blocker in reviewedV14scope | Settings,append/scopedexports andidentifiedreset/guidance/APIstatus/layout corrections implemented andhostedverified;exact-main still required. Originalparity/Multi,physicalpermissions andbroaderaccessibility remainopen. |

Physical M1 testing, actual Roblox Player integration and sleep/wake/thermal behavior remain NOT RUN. Multi Roblox remains BLOCKED. Refer to BLOCKERS.md and the canonical task queue.

## V12.1 verified checkpoint

Runtime3848bd0781ab064bb44dd4f632ba18676ebba4c6 passed full ARM64 run47059768056 (62 XCTest and3 orchestration tests); artifact15696698549 contains the ZIP, DMG and SHA-256 manifest. Metadata47058731255, groups47059780895 and selection47059784731 passed, followed by all four V11 regressions listed above.

The credential scanner remains unchanged. Only a static detection marker representation changed, with explicit rejection tests. The focused source reviewer previously verified selection-save reconciliation; failed-write fault injection was not executed. Later test-only diagnostic/layout commits do not change the packaged application. Physical M1, live Roblox Player, notarization, broader accessibility and final whole-product audit remain open. Multi Roblox remains BLOCKED; this is not RC acceptance.

V12 public metadata and manual selected-profile avatar preview are integrated at3848bd0 with full62-test ARM64 proof. Native metadata/clipboard/masking/avatar-control47058731255 passed; all seven main integrated regressions passed, including selection47059784731. A focused reviewer checked the bounded network extraction, strict image destinations, decode bounds and owner/public-ID lifecycle key without another concrete regression. This is not whole-product certification or deterministic in-flight GUI cancellation proof. Normal-quit window restoration47062300866 and a read-only public thumbnail smoke47062304971 passed at test-only1890555 (same app source3848bd0). The latter decoded15250bytes at150x150 and proves no auth/Player behavior. RC02/RC13/RC24/RC25 remain open, including broader accessibility and remaining supported-scope gaps.

## Integrated native columns and public avatar

App source3b70c07 passed full ARM64 run47077882212 (63 XCTest +3 orchestration), artifact15703669694. Test-only6aa092b native columns47078630171 passed actual header drag155→185, exact restart width, saved visibility/mode, keyboard/edit/filter/masking/group-copy and Light/Dark custom theme screenshots. Avatar-ui47077884310 at3b70c07 passed explicit real public ID1 previews, labeled decoded image, same-ID local owner reset, loaded-image masking and no-auto-image restarts. A focused reviewer read exact source/assertions/logs and supported three narrow hosted VERIFIED records; root visually inspected captures. No tests were executed by the reviewer. Earlier failed runs remain documented in the task queue/checkpoint history; assertions were preserved while menu mark handling and native pointer input replaced invalid automation assumptions. Main integration regressions will run at the exact pushed revision. RC02/RC13/RC24/RC25 remain OPEN; no all-row avatar, deterministic GUI in-flight cancellation, column reorder dragging, whole VoiceOver, physical M1 or live Player proof is claimed.

## V13 current checkpoint

Runtime97f4b8c passed66 XCTest+3 orchestration and full ARM64 packaging47081572888/artifact15708465293. All eight native regression suites plus columns passed at identical app source; final metadata47088543970,columns47088547958 and diagnostics47088539617 passed at test-only1aac2f0. Integration records follow in CHECKPOINT.yaml. Stable release checking,recorded narrow-layout bounds review,broader public-server GUI/accessibility and independent final audit remain open; no RC designation or physical acceptance request is justified yet.

## Manual update-check checkpoint

1e37043 passed71 XCTest+3 orchestration and ARM6447238511816,artifact15790176044 (0.4.2 build7). Explicit packaged native checking correctly handled the live404/no-stable-release case; source/model tests cover version precedence,hostile destinations,other HTTP outcomes and old consumer mappings. Focused source review found no blocker. This closes two narrow checking records,not the broad download/integrity/install system. Narrow-layout bounds,broader server GUI/accessibility and final audit still keep RC02/RC13/RC24/RC25 open. Physical M1/live Player remain NOT RUN; Multi Roblox remains BLOCKED.


## V13 narrow workspace correction — December 4, 2026

Runtime59fc962 passed71 XCTest+3 orchestration and full ARM6447245484857/artifact15794086764. Whole-control wrapping corrects measured Remove truncation and multiline privacy labels. Test-only85c5236 native diagnostics47246153564/artifact15795055169 passed650/700widths,actual650×452minimumouterwindow and pointer700; screenshots inspected readable. Native columns47246156973/artifact15794412571 passed preserved selection/edit/filter/keyboard/privacy/copy/restart/theme behavior and header resize155→185. Focused source review found no blocker and executed no tests. Details:docs/WORKSPACE_LAYOUT.md.

One narrow resizing record is VERIFIED. Registry416 overlapping records:190 planned,109 implemented,82 verified,13 adapted,18 blocked,4 restricted. Public-server GUI,broader accessibility and final independent whole-product review remain open. RC stays OPEN; physical M1/live Player NOT RUN and Multi Roblox BLOCKED/NOT DELIVERED.


## V13 integrated security and utilities checkpoint

Shared credential-field validation correction7de4faa passed75 XCTest+3 orchestration and full ARM6447250195673/artifact15800945396,plus native metadata47250194592 and unreadable47250198001. Independent source reviewer rechecked the fixed P2 finding;see docs/SECURITY_AUDIT_V13.md. Native public-server47248832680 passed actual varied sorting/filtering/copy/refresh/pagination at source-equivalentb9b5c45;artifact15799915003 visually inspected. Metadata JSON template tested through real model merge. Registry416 overlapping records:188planned,109implemented,84verified,13adapted,18blocked,4restricted.

Column reorder/recent sorting native extensions are still under investigation. Verified release download/integrity and remaining ordinary settings are real supported gaps;RC stays OPEN. Physical M1/live Player NOT RUN,Multi Roblox BLOCKED/NOT DELIVERED,package ad hoc/not notarized. Exact merged-main validation follows push; no passing result claimed in advance.


## V13 verified updater and ordering integration

Runtime17afb004/test-onlyc6b8123 passed82 XCTest+3 orchestration,ARM64/package integrity,workspace/restart and explicit live no-stable-release UI47255614305;artifact15804755288,capture15804165500 inspected. Bounded explicit asset download,SHA-256/quarantine/staged save and cancellation are tested synthetically;actual published-asset/CDN/native Save interaction remains unverified. Source review found no blocker and executed no tests. Native column reorder47252965029 and adapted browser-handoff sorting47253715757 passed. Registry416:186 planned,110 implemented,84 verified,14 adapted,18 blocked,4 restricted. Remaining ordinary settings and final audit keep RC OPEN. Physical M1/live Player NOTRUN;Multi Roblox BLOCKED/NOTDELIVERED.

## V14 supported integration — December4,2026

Source d28fd4b107067eeb87e23ac520731d8dfb3f1e63 (0.4.2 build14) passed [full ARM64 47284690775](https://github.com/gilronald14/Account-Manger-for-MAC/actions/runs/47284690775):87XCTest+3orchestration,records/resume,credential scan,ARM64/ad hoc app,mountedDMG/ZIP/SHA andpackagedworkspace/restart;[artifact15817716137](https://github.com/gilronald14/Account-Manger-for-MAC/actions/runs/47284690775/artifacts/15817716137). Hosted sample79,680KiB resident,.20%CPU/5.05s;notphysical/cold/peak/thermal evidence.

[Behavior47284709186](https://github.com/gilronald14/Account-Manger-for-MAC/actions/runs/47284709186) passed off-defaultoptins,privacy-preservingappearance-onlyreset,AccountControlglobalreset,opt-infixedlog/clear,date/image/inactivity/shuffle,persistence andreset acrossnormalrestarts. [Utilities47284705063](https://github.com/gilronald14/Account-Manger-for-MAC/actions/runs/47284705063) passed exactdescriptionappend,selected/groupnativeSave,host-parsedJSONscope andtworestarts;capture15816994134 inspected. [Diagnostics47284713019](https://github.com/gilronald14/Account-Manger-for-MAC/actions/runs/47284713019) passed650/700bounds,wholemenus/five-fieldJSONSave andexplicitpublicAPIrequest(success). Earlier NSAlert identifier-only testfailure was corrected using verifieddialog/focusedtextfield;exactfunctional assertions retained.

Independent source reviews covered research/security/metadata/layout/settings andfoundno remainingblocker aftercorrections;reviewerexecutednotests. [Behavior limits](BEHAVIOR_PREFERENCES.md),[upstream API parity](UPSTREAM_API_PARITY.md),[five-project feasibility](MULTI_ROBLOX_FEASIBILITY.md) document precise scope. No third-party application installed/executed/copied;no Windowsproject/artifactfiles orconfigurationchanges.

Registry416 overlappingrecords:161planned,124implemented,85verified,23adapted,19blocked,4restricted. Historical broad/atomic reconciliation andwhole-productaccessibility remainopen. Exact integrated-main CI follows push;no passing result claimed in advance. **RC OPEN; Multi Roblox BLOCKED/NOT DELIVERED; physical M1/live Player NOT RUN; OSloginapproval/nextlogin andnotificationpermission/delivery NOT RUN; actualpublishedasset/CDN/nativeSave E2E unverified; ad hoc/notnotarized.** No stable release published orfullWindowsparity claimed.
