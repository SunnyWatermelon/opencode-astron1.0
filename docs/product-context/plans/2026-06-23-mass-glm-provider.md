# MASS GLM Provider Plan

Status: foundation provider configuration added.

Decisions:

- Reuse the MASS API key from local environment config, preferably `.env.astroncode` or `ASTRONCODE_MAAS_ENV_FILE`.
- Do not copy or commit the key.
- Keep the runtime provider isolated as `mass-glm`.
- Use the current MASS Anthropic-compatible endpoint because the local Astroncode config declares `ASTRONCODE_PROVIDER_API=anthropic-compatible`.
- For opencode's `@ai-sdk/anthropic` provider, configure the base URL as `/anthropic/v1` because the SDK appends `/messages`.
- Keep Spark/Xinghuo reserved until its protocol contract is confirmed.

Verification:

- Installed `bun@1.3.14`.
- Installed project dependencies.
- Confirmed `POST /anthropic/messages` returns `403 {"message":"not found"}`.
- Confirmed `POST /anthropic/v1/messages` returns `200 OK` with `model=astron-code-latest`.
- Still need an end-to-end TUI prompt after restarting opencode with the updated config.
