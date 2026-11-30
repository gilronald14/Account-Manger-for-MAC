# System diagnostics

The Diagnostics view shows the REA executable's architecture, macOS version, installed physical memory and current macOS thermal state. It uses Foundation's [physical memory](https://developer.apple.com/documentation/foundation/processinfo/physicalmemory), [thermal state](https://developer.apple.com/documentation/foundation/processinfo/thermalstate-swift.property) and [thermal change notification](https://developer.apple.com/documentation/foundation/processinfo/thermalstatedidchangenotification). The view refreshes when shown and when macOS delivers a thermal change event. It requests no additional permissions and saves or transmits no readings.

## Verification

- Build on the macOS ARM64 runner. The build covers API compatibility and packaging.
- On the physical M1, open Diagnostics and check for ARM64 and the expected installed memory. Compare the macOS version to About This Mac.
- Close and reopen Diagnostics with the Mac under ordinary use. Verify that a thermal state is still shown.
- Record the actual environment, duration and workload separately for any performance run. A thermal category and installed capacity are individual measurements. Memory pressure, swap, per-client resources and simultaneous play require independent validation.

The physical Mac checks remain unexecuted.

Export Diagnostics writes only the app version, architecture, macOS version, installed memory and thermal category to a local JSON file chosen by the user. It does not read profile records, logins, process identifiers or path names.
