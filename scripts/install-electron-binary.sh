#!/usr/bin/env sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ROOT_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
ELECTRON_DIR=$(
  NODE_PATH="$ROOT_DIR/packages/desktop/node_modules:$ROOT_DIR/node_modules${NODE_PATH:+:$NODE_PATH}" \
    node -e 'const path = require("node:path"); console.log(path.dirname(require.resolve("electron/package.json")))'
)
VERSION=$(node -e 'console.log(require(process.argv[1]).version)' "$ELECTRON_DIR/package.json")
PLATFORM=${ELECTRON_INSTALL_PLATFORM:-$(node -p 'process.platform')}
ARCH=${ELECTRON_INSTALL_ARCH:-$(node -p 'process.arch')}
MIRROR=${ELECTRON_MIRROR:-https://npmmirror.com/mirrors/electron/}

case "$PLATFORM" in
  darwin | mas)
    PLATFORM_PATH="Electron.app/Contents/MacOS/Electron"
    ;;
  linux | freebsd | openbsd)
    PLATFORM_PATH="electron"
    ;;
  win32)
    PLATFORM_PATH="electron.exe"
    ;;
  *)
    echo "Unsupported Electron platform: $PLATFORM"
    exit 1
    ;;
esac

if [ -x "$ELECTRON_DIR/dist/$PLATFORM_PATH" ]; then
  exit 0
fi

FILENAME="electron-v$VERSION-$PLATFORM-$ARCH.zip"
CACHE_DIR="$HOME/Library/Caches/electron-astron"
CACHE_FILE="$CACHE_DIR/$FILENAME"
FOUND_CACHE=$(find "$HOME/Library/Caches/electron" -name "$FILENAME" -type f 2>/dev/null | head -n 1 || true)

mkdir -p "$CACHE_DIR"
if [ ! -f "$CACHE_FILE" ]; then
  if [ -n "$FOUND_CACHE" ]; then
    cp "$FOUND_CACHE" "$CACHE_FILE"
  else
    curl -fL --retry 3 --connect-timeout 20 "$MIRROR$VERSION/$FILENAME" -o "$CACHE_FILE"
  fi
fi

rm -rf "$ELECTRON_DIR/dist"
mkdir -p "$ELECTRON_DIR/dist"

if command -v ditto >/dev/null 2>&1; then
  ditto -x -k "$CACHE_FILE" "$ELECTRON_DIR/dist"
else
  unzip -q "$CACHE_FILE" -d "$ELECTRON_DIR/dist"
fi

printf "%s" "$PLATFORM_PATH" > "$ELECTRON_DIR/path.txt"

if [ ! -x "$ELECTRON_DIR/dist/$PLATFORM_PATH" ]; then
  echo "Electron binary was extracted but is not executable: $ELECTRON_DIR/dist/$PLATFORM_PATH"
  exit 1
fi
