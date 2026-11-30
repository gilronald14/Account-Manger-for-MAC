# Performance report

The hosted macOS ARM64 runner measured decoding the organizer and searching 100 synthetic profiles over ten samples. The reported average was approximately 0.001 seconds, with sample range 0.000770–0.001001 seconds. The benchmark verifies twenty-character-safe local model inputs and the search result count. It measures the in-process model and excludes Keychain access, SwiftUI rendering, application startup and Roblox. [Hosted run](https://github.com/gilronald14/Account-Manger-for-MAC/actions/runs/46329308780)

On physical M1 8 GB hardware, cold startup, idle memory/CPU, actual 100-profile scrolling and search, and Roblox one-client memory pressure and thermal behavior remain NOT RUN. The packaged startup check establishes process liveness for five seconds in CI. It does not measure cold startup latency or prove GUI interactions. Account Control polls only while open, with bounded local history, and public server queries are paginated and response-bounded.
