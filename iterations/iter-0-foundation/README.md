# Iteration 0: Foundation

Goal: establish the opencode baseline inside AstronClaw and prepare the path for custom provider integration.

Scope:

- Import the opencode framework into this workspace.
- Preserve upstream structure where possible.
- Map the provider abstraction, configuration flow, streaming path, tool calling behavior, and error handling.
- Prepare GLM as the first concrete provider target.
- Keep Spark/Xinghuo implementation pending until the protocol is confirmed.

Out of scope:

- Guessing Spark/Xinghuo request or response schemas.
- Large framework rewrites before one custom provider works end to end.
- mimocode-based behavior changes before the provider baseline is verified.

Status:

- Framework source imported.
- Documentation skeleton created.
- Baseline install, typecheck, and run verification still pending.
