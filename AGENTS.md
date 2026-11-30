# Repository instructions

Read MASTER_PROMPT.md, PROJECT_SPECIFICATION.md, CHECKPOINT.yaml, TASKS.yaml and BLOCKERS.md before resuming. Check Git status and preserve unrelated changes. Use SwiftUI and an ARM64 CI build. Keep account authentication in the official browser unless a specific documented OAuth integration has been approved. Never collect passwords or Roblox cookies, alter the Roblox client, or defeat client controls. Keep the Multi Roblox control disabled until its requirements are verified. Report browser handoff and observed Player behavior separately.

Run the model tests and the Mac ARM64 workflow. Verify the exact pushed commit. Report physical M1 checks only when executed on that hardware.

For V2, read orchestration/CONTINUATION_PROMPT.md and run python scripts/orchestrate.py resume. TASK_QUEUE.yaml is canonical for dependencies and active assignments.

For delivery work, read orchestration/DELIVERY_DIRECTIVE_V3.md and orchestration/SUBSYSTEM_OWNERSHIP.md. Use the release-candidate gates before requesting final acceptance.
