#!/usr/bin/env bash
#
# 向云端推送指定的 agent 目录，用来新建 agent。
# 如果远端已存在同名 workspace，则失败退出。
#
# 用法：
#   bash scripts/push-agent.sh <agent-dir>
#
# 示例：
#   bash scripts/push-agent.sh work/developer
#   bash scripts/push-agent.sh study
#
# agent-dir 可以是：
#   - 一个入口级 agent 目录（如 study），整个目录推送到 workspace-study
#   - 一个子 agent 目录（如 work/developer），推送到 workspace-developer
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AGENT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# shellcheck disable=SC1091
source "$SCRIPT_DIR/load-env.sh"

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <agent-dir>"
  echo ""
  echo "Examples:"
  echo "  $0 study              # push study agent"
  echo "  $0 work/developer     # push developer agent from work team"
  echo "  $0 work/team-rules    # push team-rules to cloud"
  exit 1
fi

AGENT_DIR="$1"
LOCAL_PATH="$AGENT_ROOT/$AGENT_DIR"

if [[ ! -d "$LOCAL_PATH" ]]; then
  echo "Error: directory not found: $LOCAL_PATH"
  exit 1
fi

REMOTE_HOST="${OPENCLAW_REMOTE_HOST}"
REMOTE_BASE_DIR="${OPENCLAW_REMOTE_BASE_DIR}"

if [[ -z "$REMOTE_HOST" ]]; then
  echo "Error: OPENCLAW_REMOTE_HOST not set. Check scripts/openclaw-remote.env.local"
  exit 1
fi

# 确定远端目标路径
# work/developer -> workspace-developer
# work/team-rules -> team-rules
# study -> workspace-study
BASENAME="$(basename "$AGENT_DIR")"

if [[ "$BASENAME" == "team-rules" ]]; then
  REMOTE_TARGET="$REMOTE_BASE_DIR/team-rules"
else
  REMOTE_TARGET="$REMOTE_BASE_DIR/workspace-$BASENAME"
fi

# 检查远端是否已存在
echo "Checking remote: $REMOTE_HOST:$REMOTE_TARGET ..."
if ssh "$REMOTE_HOST" "test -d $REMOTE_TARGET" 2>/dev/null; then
  echo "Error: remote directory already exists: $REMOTE_TARGET"
  echo "If you want to update an existing agent, remove it first or use rsync manually."
  exit 1
fi

# 创建并推送
echo "Pushing $LOCAL_PATH -> $REMOTE_HOST:$REMOTE_TARGET ..."
ssh "$REMOTE_HOST" "mkdir -p $REMOTE_TARGET"
rsync -az "$LOCAL_PATH/" "$REMOTE_HOST:$REMOTE_TARGET/"

echo "Done. Agent '$BASENAME' pushed to $REMOTE_HOST:$REMOTE_TARGET"
