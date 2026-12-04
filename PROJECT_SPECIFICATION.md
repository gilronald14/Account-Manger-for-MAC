# REA project specification

[Master specification and execution protocol](MASTER_PROMPT.md) contains the full requirements.

Build an original native SwiftUI Apple Silicon app, preserve existing local data, and invoke Roblox through supported user-driven flows. The concurrent-play acceptance criterion is distinct accounts joining the same experience on the same desktop at the same time. Enable that capability only with documented support and technical validation.

The five referenced screenshots were described in the specification. The two received attachments are text files. Design decisions should follow the specified compact two-column workflow and macOS conventions.

## Permanent comparative references

- [Original RAM GitBook API](https://ic3w0lf22.gitbook.io/roblox-account-manager/): required V14 native-operation comparison. This is the upstream manager's interface,not an official Roblox API;credential-export endpoints and an unnecessary local HTTP server are outside REA's scope.
- [Mac feasibility research](docs/MULTI_ROBLOX_FEASIBILITY.md): V14 requires current source/license/compatibility review of intraducine/Roblox-Account-Manager-Mac,estevanhernandez-stack-ed/rororo-mac,Insadem/multi-roblox-macos,BakedAleska/Toolblox and the AppleBlox organization. References are pending verification;README claims alone are not implementation or authorization evidence.
