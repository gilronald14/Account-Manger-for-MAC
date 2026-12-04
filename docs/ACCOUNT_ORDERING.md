# Account ordering

Reviewed December 4, 2026.

**Order → Sort by Last Browser Handoff** puts recently handed-off local profiles first within their groups. Profiles without a recorded handoff follow,then the displayed profile title resolves ties. Groups retain their own order. This is an adaptation of last-used sorting: it records accepted official browser URL handoffs,not authentication,account ownership,gameplay or online presence.

**Manual Profile Order** takes precedence and disables the handoff-sort command. Turning manual order off restores the selected automatic sorting preference. Both preferences survive normal quit/restart. No additional browser or image request is made by sorting.

Native run47253715757 at test-only5cfc2f8 passed the actual official public experience browser URL acceptance,visible alphabetical/recent/manual ordering,disabled command,first restart,Table/List transitions,turning sorting off and second restart. Synthetic local profiles were used. No login or Player joining was executed. Success produced logs but no screenshot artifact; earlier failure captures show the browser handoff only and are not passing-test evidence.

## Native columns

Drag a column header to reorder fields. Visibility,order and resize state use the existing native table preferences. List remains the default.

Run47252965029 at test-only2838236 passed the original exact155→185 resize and first restart,then a real pointer drag moving Group before Profile. The measured AX width at the new interior position was187; that post-reorder baseline persisted exactly through the next restart and List/Table transitions. These are separate observed geometry baselines,not a claim that first/interior accessibility frames must be numerically identical. The width and reorder assertions were both retained. Artifact15801532723 contains Light/Dark theme captures; existing edit/filter/keyboard/privacy/JobIDcopy/groupcopy checks also passed.

Earlier failed tests mixed pre/post-position frames or reopened a retained native popup. Their logs remain in the task queue. Bounded row settling and explicit popup dismissal corrected automation; no production sorting/table implementation was rewritten.

All these test-only commits use the same application source as7de4faa,whose full75-test ARM64/package/GUI workflow47250195673 passed. Integrated main e1d8177 also passed75+3 and packaging47252635442. Whole VoiceOver,normal-user Keychain and physical M1/live Player remain unverified.
