#!/usr/bin/env sh
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname "$0")" && pwd)"
ROOT_DIR="$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)"

if ! command -v bun >/dev/null 2>&1; then
  echo "Bun is not installed. Install it from https://bun.sh first." >&2
  exit 1
fi

if [ ! -d "$ROOT_DIR/node_modules" ]; then
  echo "Dependencies are not installed. Run: bun install" >&2
  exit 1
fi

if [ ! -f "$ROOT_DIR/.env.astroncode" ] && [ -z "${ASTRONCODE_API_KEY:-}" ] && [ -z "${ASTRONCODE_MAAS_ENV_FILE:-}" ]; then
  echo "Missing MASS config. Run: bun run setup:astron" >&2
  echo "Then edit .env.astroncode and fill in ASTRONCODE_API_KEY." >&2
  exit 1
fi

# shellcheck disable=SC1091
. "$SCRIPT_DIR/load-astron-maas-env.sh" ""

if [ ! -x "$ROOT_DIR/packages/desktop/node_modules/.bin/electron" ]; then
  echo "Electron package is missing. Run: bun install" >&2
  exit 1
fi

echo "AstronCode is ready."
echo "Window mode:   bun run dev:astron-window:spark"
echo "Terminal mode: bun run dev:mass:spark"
