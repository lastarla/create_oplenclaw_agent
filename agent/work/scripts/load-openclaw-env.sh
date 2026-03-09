#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_LOCAL="$SCRIPT_DIR/openclaw-remote.env.local"

if [[ -f "$ENV_LOCAL" ]]; then
  # shellcheck disable=SC1090
  source "$ENV_LOCAL"
fi

export OPENCLAW_REMOTE_HOST="${OPENCLAW_REMOTE_HOST:-}"
export OPENCLAW_REMOTE_BASE_DIR="${OPENCLAW_REMOTE_BASE_DIR:-~/.openclaw}"
export OPENCLAW_REMOTE_CONFIG_PATH="${OPENCLAW_REMOTE_CONFIG_PATH:-$OPENCLAW_REMOTE_BASE_DIR/openclaw.json}"
export OPENCLAW_REMOTE_CONFIG_BACKUP_PATH="${OPENCLAW_REMOTE_CONFIG_BACKUP_PATH:-$OPENCLAW_REMOTE_BASE_DIR/openclaw.json.before-agent-team}"
export OPENCLAW_REMOTE_CONFIG_CANDIDATE_PATH="${OPENCLAW_REMOTE_CONFIG_CANDIDATE_PATH:-$OPENCLAW_REMOTE_BASE_DIR/openclaw.json.agent-team-candidate}"
