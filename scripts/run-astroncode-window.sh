#!/usr/bin/env sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ROOT_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
ELECTRON_CLI="$ROOT_DIR/packages/desktop/node_modules/.bin/electron"

if [ ! -x "$ELECTRON_CLI" ]; then
  echo "Electron is not installed at $ELECTRON_CLI"
  echo "Run: bun install"
  exit 1
fi

export NODE_PATH="$ROOT_DIR/packages/desktop/node_modules:$ROOT_DIR/packages/app/node_modules${NODE_PATH:+:$NODE_PATH}"
export ELECTRON_MIRROR="${ELECTRON_MIRROR:-https://npmmirror.com/mirrors/electron/}"
sh "$SCRIPT_DIR/install-electron-binary.sh"

ELECTRON_DIR=$(
  NODE_PATH="$ROOT_DIR/packages/desktop/node_modules:$ROOT_DIR/node_modules${NODE_PATH:+:$NODE_PATH}" \
    node -e 'const path = require("node:path"); console.log(path.dirname(require.resolve("electron/package.json")))'
)
ELECTRON_BIN="$ELECTRON_DIR/dist/$(cat "$ELECTRON_DIR/path.txt")"

if [ ! -x "$ELECTRON_BIN" ]; then
  echo "Electron binary is not executable at $ELECTRON_BIN"
  exit 1
fi

exec "$ELECTRON_BIN" "$ROOT_DIR/scripts/astroncode-window/main.cjs" "$@"
