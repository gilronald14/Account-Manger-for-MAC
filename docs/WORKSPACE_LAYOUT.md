# Narrow workspace layout

Reviewed December 4, 2026.

The account footer and both experience action rows now wrap whole native controls using a shared SwiftUI Layout. Actions, selection rules, disabled conditions, privacy state and the removal confirmation are preserved. No minimum size increase or authentication/launch behavior change was made.

## Measured regression and correction

The source-equivalent e90ee7b geometry probe47242026230,artifact15792335001 measured the privacy toggle at48/64points tall for700/650point-wide windows. Remove narrowed from66to48points at650and its label truncated. Heading and search AX bounds remained inside the window; one automated700capture showed a painting anomaly.

Runtime59fc962 and test-only85c5236 passed native diagnostics47245483558 and47246153564. The stricter checks retain a selected synthetic profile with a preferred experience so the extra action is present. They require all measured action/search bounds inside the window,a single-line privacy control and full Remove width at650/700widths. Pointer events also resize the right window edge to700. Screenshots15793018681/15795055169 show readable headings,search and actions. The pointer capture did not reproduce the earlier painting anomaly; its cause is not established.

A420point outer-height request settled to650×452: macOS includes title-bar/window chrome in addition to the configured420point minimum content height. This is the actual observed minimum,not a claimed650×420outer window.

Full ARM64 run47245484857 at59fc962 passed71 XCTest+3 orchestration,records/credential checks,ad hoc app,mounted DMG,ZIP/SHA-256,packaged workspace actions and restart. Artifact15794086764. The native diagnostics also export JSON through the real Save panel and verify its field allowlist. Test-only85c5236 changes no app sources/resources.

Focused independent source review found no sizing or caller behavior blocker and executed no tests. Hosted sample79,184KiB resident,0.00%CPU over5.07s is not physical M1,cold-start,peak-memory or thermal evidence.

## Limits

Default hosted palette/text settings were exercised. Whole VoiceOver,all locale/text-size combinations and physical M1 remain unverified. No real authentication,Player launch or concurrent Player operation was tested. Multi Roblox remains BLOCKED/NOT DELIVERED.

Native columns47246156973/artifact15794412571 also passed keyboard/edit/filter/privacy/copy/group/restart and theme behavior,with actual header resize155→185 at85c5236. Column reorder dragging is not included.
