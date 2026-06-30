#!/usr/bin/env sh
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname "$0")" && pwd)"
ROOT_DIR="$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)"

has_required_astron_env() {
  [ -n "${ASTRONCODE_API_KEY:-}" ] && [ -n "${ASTRONCODE_BASE_URL:-}" ] && [ -n "${ASTRONCODE_MODEL:-}" ]
}

resolve_source_file() {
  if [ -n "${1:-}" ]; then
    printf '%s' "$1"
    return
  fi
  if [ -n "${ASTRONCODE_MAAS_ENV_FILE:-}" ]; then
    printf '%s' "$ASTRONCODE_MAAS_ENV_FILE"
    return
  fi
  if [ -f "$ROOT_DIR/.env.astroncode" ]; then
    printf '%s' "$ROOT_DIR/.env.astroncode"
    return
  fi
  if [ -f "$ROOT_DIR/.env.local" ]; then
    printf '%s' "$ROOT_DIR/.env.local"
    return
  fi
  if [ -f "$ROOT_DIR/.env" ]; then
    printf '%s' "$ROOT_DIR/.env"
    return
  fi
}

SOURCE_FILE="$(resolve_source_file "${1:-}" || true)"

load_astron_mass_env() {
  awk '
    function trim(value) {
      sub(/^[[:space:]]+/, "", value)
      sub(/[[:space:]]+$/, "", value)
      return value
    }
    function unquote(value) {
      value = trim(value)
      if ((substr(value, 1, 1) == "\"" && substr(value, length(value), 1) == "\"") ||
          (substr(value, 1, 1) == "'\''" && substr(value, length(value), 1) == "'\''")) {
        return substr(value, 2, length(value) - 2)
      }
      return value
    }
    /^[[:space:]]*ASTRONCODE_(API_KEY|BASE_URL|MODEL|PROVIDER_API)=/ {
      separator = index($0, "=")
      key = trim(substr($0, 1, separator - 1))
      if (seen[key]) next
      seen[key] = 1
      value = unquote(substr($0, separator + 1))
      print key "=" value
    }
  ' "$SOURCE_FILE"
}

if ! has_required_astron_env; then
  if [ -z "$SOURCE_FILE" ]; then
    echo "Missing AstronCode MASS config." >&2
    echo "Copy .env.astroncode.example to .env.astroncode and fill in your MASS API key, or set ASTRONCODE_MAAS_ENV_FILE." >&2
    return 1 2>/dev/null || exit 1
  fi
  if [ ! -f "$SOURCE_FILE" ]; then
    echo "Missing AstronCode MASS source file: $SOURCE_FILE" >&2
    return 1 2>/dev/null || exit 1
  fi

  while IFS='=' read -r key value; do
    case "$key" in
      ASTRONCODE_API_KEY|ASTRONCODE_BASE_URL|ASTRONCODE_MODEL|ASTRONCODE_PROVIDER_API)
        export "$key=$value"
        ;;
    esac
  done <<EOF
$(load_astron_mass_env)
EOF
fi

: "${ASTRONCODE_API_KEY:?ASTRONCODE_API_KEY is required}"
: "${ASTRONCODE_BASE_URL:?ASTRONCODE_BASE_URL is required}"
: "${ASTRONCODE_MODEL:?ASTRONCODE_MODEL is required}"

case "$ASTRONCODE_API_KEY" in
  replace-with-your-mass-api-key|your_api_key_here)
    echo "ASTRONCODE_API_KEY is still a placeholder. Edit .env.astroncode and set your real MASS API key." >&2
    return 1 2>/dev/null || exit 1
    ;;
esac

normalize_anthropic_ai_sdk_base_url() {
  case "$1" in
    */anthropic)
      printf '%s/v1' "$1"
      ;;
    */v2)
      printf '%s/anthropic/v1' "${1%/v2}"
      ;;
    *)
      printf '%s' "$1"
      ;;
  esac
}

normalize_openai_ai_sdk_base_url() {
  case "$1" in
    */anthropic)
      printf '%s/v2' "${1%/anthropic}"
      ;;
    */anthropic/v1)
      printf '%s/v2' "${1%/anthropic/v1}"
      ;;
    *)
      printf '%s' "$1"
      ;;
  esac
}

ASTRONCODE_ANTHROPIC_AI_SDK_BASE_URL="$(normalize_anthropic_ai_sdk_base_url "$ASTRONCODE_BASE_URL")"
ASTRONCODE_OPENAI_BASE_URL="$(normalize_openai_ai_sdk_base_url "$ASTRONCODE_BASE_URL")"

export MASS_CODING_API_KEY="${MASS_CODING_API_KEY:-$ASTRONCODE_API_KEY}"
export MASS_CODING_BASE_URL="${MASS_CODING_BASE_URL:-$ASTRONCODE_OPENAI_BASE_URL}"
export MASS_CODING_MODEL_SPARK="${MASS_CODING_MODEL_SPARK:-xsparkx2flash}"
export MASS_CODING_MODEL_GLM="${MASS_CODING_MODEL_GLM:-xopglm5}"
export MASS_CODING_MODEL_GLM51="${MASS_CODING_MODEL_GLM51:-xopglm51}"
export MASS_GLM_API_KEY="${MASS_GLM_API_KEY:-$ASTRONCODE_API_KEY}"
export MASS_GLM_BASE_URL="${MASS_GLM_BASE_URL:-$ASTRONCODE_ANTHROPIC_AI_SDK_BASE_URL}"
export MASS_GLM_MODEL="${MASS_GLM_MODEL:-xopglm5}"

if [ -n "$SOURCE_FILE" ] && [ -f "$SOURCE_FILE" ]; then
  echo "Loaded MASS provider env from $SOURCE_FILE"
else
  echo "Loaded MASS provider env from current shell environment"
fi
echo "Source Model: $ASTRONCODE_MODEL"
echo "Switchable Models: $MASS_CODING_MODEL_SPARK, $MASS_CODING_MODEL_GLM, $MASS_CODING_MODEL_GLM51, astron-code-latest"
echo "Source Base URL: $ASTRONCODE_BASE_URL"
echo "OpenAI Base URL: $MASS_CODING_BASE_URL"
echo "Anthropic Base URL: $MASS_GLM_BASE_URL"
