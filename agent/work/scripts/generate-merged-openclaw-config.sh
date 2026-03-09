#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORK_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
# shellcheck disable=SC1091
source "$SCRIPT_DIR/load-openclaw-env.sh"

REMOTE_HOST="${1:-$OPENCLAW_REMOTE_HOST}"
OUTPUT_DIR="$SCRIPT_DIR/.generated"
OUTPUT_PATH="${2:-$OUTPUT_DIR/openclaw-config-merged.local.json}"

if [[ -z "$REMOTE_HOST" ]]; then
  echo "Missing remote host. Set OPENCLAW_REMOTE_HOST or pass <user@host>."
  exit 1
fi

mkdir -p "$OUTPUT_DIR"

REMOTE_JSON="$(ssh "$REMOTE_HOST" "python3 - <<'PY'
from pathlib import Path
path = Path('$OPENCLAW_REMOTE_CONFIG_PATH').expanduser()
print(path.read_text())
PY")"
export REMOTE_JSON

python3 - "$WORK_ROOT/team-rules/openclaw-config-draft.json" "$OUTPUT_PATH" <<'PY'
import json
import sys
import os

draft_path = sys.argv[1]
output_path = sys.argv[2]
remote_json = os.environ["REMOTE_JSON"]

remote = json.loads(remote_json)
draft = json.load(open(draft_path, encoding="utf-8"))

remote.setdefault("agents", {})
remote["agents"].setdefault("defaults", {"compaction": {"mode": "safeguard"}})
remote["agents"]["list"] = draft["agents"]["list"]

with open(output_path, "w", encoding="utf-8") as f:
    json.dump(remote, f, ensure_ascii=False, indent=2)
    f.write("\n")
PY

echo "Generated merged config at $OUTPUT_PATH"
