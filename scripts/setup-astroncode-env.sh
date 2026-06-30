#!/usr/bin/env sh
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname "$0")" && pwd)"
ROOT_DIR="$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)"
TARGET="$ROOT_DIR/.env.astroncode"
EXAMPLE="$ROOT_DIR/.env.astroncode.example"

if [ -f "$TARGET" ]; then
  echo ".env.astroncode already exists."
  echo "Edit it if you need to change your MASS API key or model."
  exit 0
fi

cp "$EXAMPLE" "$TARGET"
echo "Created .env.astroncode from .env.astroncode.example."
echo "Open .env.astroncode and fill in ASTRONCODE_API_KEY before running AstronCode."
