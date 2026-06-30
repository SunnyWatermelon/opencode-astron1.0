# AstronCode

## 1. Fill in the MASS API key

Create the local env file:

```sh
cp .env.astroncode.example .env.astroncode
```

Edit `.env.astroncode`:

```sh
ASTRONCODE_API_KEY=your_mass_api_key
ASTRONCODE_BASE_URL=https://maas-coding-api.cn-huabei-1.xf-yun.com/v2
ASTRONCODE_MODEL=xsparkx2flash
ASTRONCODE_PROVIDER_API=openai-compatible
```

Only `ASTRONCODE_API_KEY` normally needs to be changed.

## 2. Install

```sh
bun install
```

## 3. Run

Standalone window:

```sh
bun run dev:astron-window:spark
```

Other models:

```sh
bun run dev:astron-window:glm
bun run dev:astron-window:glm51
```

Terminal mode:

```sh
bun run dev:mass:spark
```

## 4. Development Notes

Project feature docs live in `docs/progress-map/`.

- Read `docs/progress-map/1.0/feature-map.md` to understand the current feature set.
- Append future changes to `docs/progress-map/optimization-log.md`.
- Use `docs/progress-map/templates/optimization-record.md` as the format for new feature or optimization notes.

Every optimization note should explain:

- what changed
- why it changed
- what effect it has after the change
- how it was verified
