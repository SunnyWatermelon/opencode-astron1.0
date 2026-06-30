#!/usr/bin/env sh
set -eu

if [ -d "$HOME/.local/bin" ]; then
  PATH="$HOME/.local/bin:$PATH"
  export PATH
fi

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname "$0")" && pwd)"
ROOT_DIR="$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)"

# shellcheck disable=SC1091
. "$SCRIPT_DIR/load-astron-maas-env.sh" ""

cd "$ROOT_DIR"

if [ "$#" -eq 0 ]; then
  set -- bun run dev
fi

exec "$@"
