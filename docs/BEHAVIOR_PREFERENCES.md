# Native behavior preferences

V14 implementation stage; no new test result claimed before CI.

Behavior Settings adds explicit reversible launch-at-login using SMAppService.mainApp (macOS13+); no helper/daemon and no automatic registration. Status refreshes when Settings becomes active; requiresApproval offers Apple's Login Items panel. Unsupported installations show unavailable. Reset attempts to unregister only enabled/pending items first; an error preserves other preferences and is surfaced. CI must never enable a login item or approve system permissions.

Notifications are off by default. Only the user's toggle requests macOS alert permission; denial/error leaves off. Only an accepted experience browser handoff can post, after rechecking preference and system permission. Fixed generic content contains no account/destination data and makes no Player claim. Turning off/reset removes REA's single bounded notification identifier; macOS authorization itself is not revoked.

Disable Public Images cancels the selected public-avatar request, invalidates its generation, clears loaded data and blocks both start/completion. Re-enabling does not automatically request an image. Existing masking/owner lifecycle remains. No image cache/background fetch was added.

Date region applies to metadata dates and Last Browser Handoff table text; existing table cells reload on region changes. OS time zone and stored instants stay unchanged. Optional Local Profile Inactivity is displayed in profile details, calculated from last browser handoff or creation, never modification time. Missing/future/nonfinite dates report Unknown. This is not session validity or gameplay detection; no timers or network checks.

Shuffle Prefers Least changes only candidate choice on the currently displayed,filtered public-server page. Equal-lowest candidates are randomly selected; ordinary shuffle remains default. Selection is not server joining.

Existing recent-limit, appearance, privacy, history, explicit update checks, Keychain and recovery settings remain. Launch delay for unavailable batch Player launching remains dependent; no fake working control was added. Real login-item approval/next-login, owner notification permission/delivery, physical M1 and live Player require external testing. RC remains OPEN.

## Developer controls and staged evidence

Diagnostics adds two explicit off-by-default opt-ins. Verbose events accept only three fixed enum codes (browser accepted/rejected, local metadata saved), bounded to50 in memory; no arbitrary values or error strings. Turning off/reset clears events. Diagnostic JSON remains exactly the existing five-field allowlist. Current preview clearing is a local notification that cancels/invalidates avatars; no persistent/game-thumbnail cache is claimed. Explicit Finder support-folder action creates only REA's0700directory and rejects an existing symlink/non-directory.

Settings runtime d7330eb passed84XCTest+3/fullARM6447282560969/artifact15816825299. Native behavior47283125738 at1307901 passed off-default checks,date/image/inactivity/shuffle changes,persistence and confirmed reset over two normal restarts;capture15816520883 inspected. It intentionally did not register login items,request notification permission,fetch avatars or run Player. Source review identified the missing public-server notification caller (corrected) and new utility-menu narrow header risk (wrapping correction pending native bounds). New developer controls/utilities require latest-stage regression; earlier tests do not certify new changes.

Final functional audit corrected global reset of AccountControl's refresh/status flags and adds targeted Reset Appearance without changing privacy/startup. About includes Apple password-manager and official Roblox graphics guidance ([Apple](https://support.apple.com/105115),[graphics](https://en.help.roblox.com/hc/en-us/articles/203314310-Graphics-Quality),[official FPS release note](https://create.roblox.com/docs/release-notes/release-notes-695),recheckedDecember4). FPS guidance is conditional on the client's offered control,not a promise about M1 limits.

Diagnostics now offers an explicit bounded public-server API request using the existing cookie-free transport for fixed Place1818;Not checked/succeeded/failed-or-unavailable are distinct from offline feature labels. Closing cancels pending work;no background health polling. Actual latest-stage manual status UI is pending.

At1c1f56d,full47283805183 passed87XCTest+3/allpackage/workspace/restart,artifact15817007895;behavior47283833651 passed anddiagnostics47283842503 verified newmenu/Order/fullbounds at650/700widths and actual650x448minimumouterwindow,plus five-field JSONSave. Utility47283838564 stopped becauseNSAlert textfieldAXidentifier was unavailable;failurecapture15816441799 showed real focused field. Native probe now uses the verified dialog's focused AXTextField when the identifier is absent,while retaining exact concatenation/export assertions. No product failure or utilities pass is claimed from that run.

## Final staged validation

d28fd4b full47284690775 PASSED87XCTest+3/artifact15817716137;behavior47284709186 PASSED expandedappearance/privacy/controlflags/log/defaults/reset/restarts;diagnostics47284713019 PASSED bounds/JSONSave andmanualpublicAPIrequest(success);utilities47284705063 PASSED with exactappend/selected/groupSave/scope/restarts. Independent source review no remainingblocker,no executedtests. OSpermissions/nextlogin/M1/Player unrun. Exact-main follows integration.
