#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORK_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
# shellcheck disable=SC1091
source "$SCRIPT_DIR/load-openclaw-env.sh"
DEFAULT_REMOTE_HOST="${OPENCLAW_REMOTE_HOST:-}"
DEFAULT_REMOTE_BASE_DIR="${OPENCLAW_REMOTE_BASE_DIR:-~/.openclaw}"
DRY_RUN=false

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

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      DRY_RUN=true
      shift
      ;;
    -*)
      echo "Unknown option: $1"
      echo "Usage: $0 [--dry-run] <user@host> [remote_openclaw_dir]"
      exit 1
      ;;
    *)
      break
      ;;
  esac
done

if [[ $# -lt 1 && -z "$DEFAULT_REMOTE_HOST" ]]; then
  echo "Usage: $0 [--dry-run] <user@host> [remote_openclaw_dir]"
  echo "Example: $0 --dry-run user@example.com ~/.openclaw"
  exit 1
fi

REMOTE_HOST="${1:-$DEFAULT_REMOTE_HOST}"
REMOTE_BASE_DIR="$(normalize_remote_base_dir "${2:-$DEFAULT_REMOTE_BASE_DIR}")"

if [[ -z "$REMOTE_HOST" ]]; then
  echo "Missing remote host. Set OPENCLAW_REMOTE_HOST or pass <user@host>."
  exit 1
fi

TEAM_RULES_SRC="$WORK_ROOT/team-rules"
AGENTS=(captain product architect developer tester devops)

ssh "$REMOTE_HOST" "mkdir -p $REMOTE_BASE_DIR $REMOTE_BASE_DIR/shared/prd $REMOTE_BASE_DIR/shared/design $REMOTE_BASE_DIR/shared/tasks $REMOTE_BASE_DIR/shared/code $REMOTE_BASE_DIR/shared/tests $REMOTE_BASE_DIR/shared/reports $REMOTE_BASE_DIR/shared/deploy $REMOTE_BASE_DIR/shared/status $REMOTE_BASE_DIR/team-rules"

RSYNC_ARGS=(-az)
if [[ "$DRY_RUN" == true ]]; then
  RSYNC_ARGS+=(--dry-run -v)
  echo "Running in dry-run mode. No remote files will be modified."
fi

rsync "${RSYNC_ARGS[@]}" "$TEAM_RULES_SRC/" "$REMOTE_HOST:$REMOTE_BASE_DIR/team-rules/"

for agent in "${AGENTS[@]}"; do
  rsync "${RSYNC_ARGS[@]}" "$WORK_ROOT/$agent/" "$REMOTE_HOST:$REMOTE_BASE_DIR/workspace-$agent/"
done

if [[ "$DRY_RUN" == true ]]; then
  echo "Dry-run completed for $REMOTE_HOST:$REMOTE_BASE_DIR"
else
  echo "Deployment completed to $REMOTE_HOST:$REMOTE_BASE_DIR"
fi
