#!/usr/bin/env bash
#
# 基于云端 openclaw.json，合并本地新增 agent 的配置，生成新的 json。
# 只追加新 agent，不覆盖已有 agent（id 冲突则跳过并警告）。
#
# 用法：
#   bash scripts/merge-config.sh <agent-dir> [agent-dir ...]
#
# 示例：
#   bash scripts/merge-config.sh study
#   bash scripts/merge-config.sh work study
#   bash scripts/merge-config.sh study work
#
# 每个 agent-dir 下需要有 openclaw-config-draft.json 文件。
# 输出到 scripts/.generated/openclaw-config-merged.local.json
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AGENT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# shellcheck disable=SC1091
source "$SCRIPT_DIR/load-env.sh"

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <agent-dir> [agent-dir ...]"
  echo ""
  echo "Examples:"
  echo "  $0 study          # merge study agent config"
  echo "  $0 work study     # merge both work and study agent configs"
  exit 1
fi

REMOTE_HOST="${OPENCLAW_REMOTE_HOST}"

if [[ -z "$REMOTE_HOST" ]]; then
  echo "Error: OPENCLAW_REMOTE_HOST not set. Check scripts/openclaw-remote.env.local"
  exit 1
fi

# 收集所有本地 draft 文件
DRAFT_FILES=()
for AGENT_DIR in "$@"; do
  DRAFT_PATH="$AGENT_ROOT/$AGENT_DIR/openclaw-config-draft.json"
  if [[ ! -f "$DRAFT_PATH" ]]; then
    # work 下的 draft 在 team-rules 子目录
    DRAFT_PATH="$AGENT_ROOT/$AGENT_DIR/team-rules/openclaw-config-draft.json"
  fi
  if [[ ! -f "$DRAFT_PATH" ]]; then
    echo "Error: openclaw-config-draft.json not found in $AGENT_DIR"
    exit 1
  fi
  DRAFT_FILES+=("$DRAFT_PATH")
done

OUTPUT_DIR="$SCRIPT_DIR/.generated"
OUTPUT_PATH="$OUTPUT_DIR/openclaw-config-merged.local.json"
mkdir -p "$OUTPUT_DIR"

# 拉取远端配置
echo "Fetching remote config from $REMOTE_HOST ..."
REMOTE_JSON="$(ssh "$REMOTE_HOST" "python3 - <<'PY'
from pathlib import Path
path = Path('$OPENCLAW_REMOTE_CONFIG_PATH').expanduser()
print(path.read_text())
PY")"
export REMOTE_JSON

# 合并：追加新 agent，id 冲突则跳过
DRAFT_ARGS=()
for f in "${DRAFT_FILES[@]}"; do
  DRAFT_ARGS+=("$f")
done

python3 - "${DRAFT_ARGS[@]}" "$OUTPUT_PATH" <<'PYEOF'
import json
import sys
import os

output_path = sys.argv[-1]
draft_paths = sys.argv[1:-1]

remote = json.loads(os.environ["REMOTE_JSON"])
remote.setdefault("agents", {})
remote["agents"].setdefault("defaults", {"compaction": {"mode": "safeguard"}})
existing_list = remote["agents"].get("list", [])
existing_ids = {a["id"] for a in existing_list}

added_agents = []
skipped_agents = []
added_channels = []
skipped_channels = []

for draft_path in draft_paths:
    with open(draft_path, encoding="utf-8") as f:
        draft = json.load(f)

    # 合并 agents
    for agent in draft.get("agents", {}).get("list", []):
        aid = agent["id"]
        if aid in existing_ids:
            skipped_agents.append(aid)
        else:
            existing_list.append(agent)
            existing_ids.add(aid)
            added_agents.append(aid)

    # 合并 channels（新增账号，已有则跳过）
    for ch_type, ch_config in draft.get("channels", {}).items():
        remote.setdefault("channels", {}).setdefault(ch_type, {})
        for section, section_data in ch_config.items():
            if section == "accounts" and isinstance(section_data, dict):
                remote["channels"][ch_type].setdefault("accounts", {})
                for acct_name, acct_config in section_data.items():
                    if acct_name in remote["channels"][ch_type]["accounts"]:
                        skipped_channels.append(f"{ch_type}.{acct_name}")
                    else:
                        remote["channels"][ch_type]["accounts"][acct_name] = acct_config
                        added_channels.append(f"{ch_type}.{acct_name}")

remote["agents"]["list"] = existing_list

with open(output_path, "w", encoding="utf-8") as f:
    json.dump(remote, f, ensure_ascii=False, indent=2)
    f.write("\n")

if added_agents:
    print(f"Added agents: {', '.join(added_agents)}")
if skipped_agents:
    print(f"Skipped agents (already exist): {', '.join(skipped_agents)}")
if added_channels:
    print(f"Added channels: {', '.join(added_channels)}")
if skipped_channels:
    print(f"Skipped channels (already exist): {', '.join(skipped_channels)}")
if not added_agents and not added_channels:
    print("Nothing new to add.")
PYEOF

echo "Generated merged config at $OUTPUT_PATH"
