#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "$SCRIPT_DIR/load-openclaw-env.sh"
DEFAULT_REMOTE_HOST="${OPENCLAW_REMOTE_HOST:-}"
DEFAULT_REMOTE_BASE_DIR="${OPENCLAW_REMOTE_BASE_DIR:-~/.openclaw}"

normalize_remote_base_dir() {
  local input="$1"
  if [[ "$input" == "$HOME" ]]; then
    echo "~"
  elif [[ "$input" == "$HOME/"* ]]; then
    echo "~/${input#"$HOME/"}"
  else
    echo "$input"
  fi
}

if [[ $# -lt 1 && -z "$DEFAULT_REMOTE_HOST" ]]; then
  echo "Usage: $0 <user@host> [remote_openclaw_dir]"
  echo "Example: $0 user@example.com ~/.openclaw"
  exit 1
fi

REMOTE_HOST="${1:-$DEFAULT_REMOTE_HOST}"
REMOTE_BASE_DIR="$(normalize_remote_base_dir "${2:-$DEFAULT_REMOTE_BASE_DIR}")"

if [[ -z "$REMOTE_HOST" ]]; then
  echo "Missing remote host. Set OPENCLAW_REMOTE_HOST or pass <user@host>."
  exit 1
fi

ssh "$REMOTE_HOST" "echo '[openclaw root]'; ls -la $REMOTE_BASE_DIR; echo; echo '[team-rules]'; ls -la $REMOTE_BASE_DIR/team-rules 2>/dev/null || true; echo; echo '[shared]'; ls -la $REMOTE_BASE_DIR/shared 2>/dev/null || true"
