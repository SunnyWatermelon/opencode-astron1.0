# MASS Coding Plan Provider

This project reads the MASS API key from `.env.astroncode` by default:

```sh
cp .env.astroncode.example .env.astroncode
bun run check:astron
```

You can also point the loader at another local file with `ASTRONCODE_MAAS_ENV_FILE`.
The script exports:

- `ASTRONCODE_API_KEY`
- `ASTRONCODE_BASE_URL`
- `ASTRONCODE_MODEL`
- `MASS_CODING_API_KEY`
- `MASS_CODING_BASE_URL`
- `MASS_CODING_MODEL_SPARK`
- `MASS_CODING_MODEL_GLM`
- `MASS_CODING_MODEL_GLM51`
- `MASS_GLM_API_KEY`
- `MASS_GLM_BASE_URL` normalized for the Anthropic-compatible fallback
- `MASS_GLM_MODEL`

The current checked-in opencode config uses:

- Provider ID: `mass-coding`
- Default model: `mass-coding/xsparkx2flash`
- API package: `@ai-sdk/openai-compatible`
- Base URL: `https://maas-coding-api.cn-huabei-1.xf-yun.com/v2`

Selectable models:

- `mass-coding/xsparkx2flash` for Spark-X2-Flash.
- `mass-coding/xopglm5` for GLM-5.
- `mass-coding/xopglm51` for GLM-5.1.
- `mass-coding/astron-code-latest` for the model currently selected in the MASS console.

Smoke tests on 2026-06-26 confirmed `POST /v2/chat/completions` returns `200 OK`
for `xsparkx2flash`, `xopglm5`, `xopglm51`, and `astron-code-latest`.

The API key is not stored in this repository. opencode resolves it through the provider `env` field.

To run AstronCode with this environment in one command:

```sh
sh scripts/run-opencode-mass.sh
```

Convenience scripts:

```sh
bun run dev:mass:spark
bun run dev:mass:glm
bun run dev:mass:glm51
```
