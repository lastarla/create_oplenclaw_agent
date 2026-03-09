# OpenClaw Config Merge Plan

这个文件说明如何在**不把云端私有配置写进仓库**的前提下，把 6 个 agent 接入现有 OpenClaw。

目标：

- 保留现有 `meta`、`gateway`、`plugins`、`channels` 等配置
- 仅补充 `agents.list`
- 不自动覆盖远端配置，由你确认后再执行

## 当前判断

云端当前还是单 `main` agent 形态：

- `openclaw.json` 里还没有 `agents.list`
- `~/.openclaw/agents/` 里只有 `main/`
- 因此这次接入的关键是：给 `openclaw.json` 增加显式的多 agent 列表

## 本地输入文件

- agent 列表草案：`team-rules/openclaw-config-draft.json`
- 远端连接变量：`scripts/openclaw-remote.env.local`

## 本地生成文件

- 合并后的本地私有文件：`scripts/.generated/openclaw-config-merged.local.json`

这个文件由脚本临时生成，应该保留在本地，不应提交到 GitHub。

## 推荐流程

### 1. 先正式部署材料

```bash
bash scripts/deploy-to-openclaw-remote.sh
```

### 2. 备份远端配置

```bash
source scripts/load-openclaw-env.sh
ssh "$OPENCLAW_REMOTE_HOST" "cp $OPENCLAW_REMOTE_CONFIG_PATH $OPENCLAW_REMOTE_CONFIG_BACKUP_PATH"
```

### 3. 在本地生成合并后的私有配置

```bash
bash scripts/generate-merged-openclaw-config.sh
```

### 4. 上传到远端临时文件

```bash
source scripts/load-openclaw-env.sh
scp scripts/.generated/openclaw-config-merged.local.json "$OPENCLAW_REMOTE_HOST:$OPENCLAW_REMOTE_CONFIG_CANDIDATE_PATH"
```

### 5. 远端人工确认差异

```bash
source scripts/load-openclaw-env.sh
ssh "$OPENCLAW_REMOTE_HOST" "python3 - <<'PY'
from pathlib import Path
old = Path('$OPENCLAW_REMOTE_CONFIG_PATH').expanduser().read_text()
new = Path('$OPENCLAW_REMOTE_CONFIG_CANDIDATE_PATH').expanduser().read_text()
import difflib
print("".join(difflib.unified_diff(old.splitlines(True), new.splitlines(True), fromfile="openclaw.json", tofile="openclaw.json.agent-team-candidate")))
PY"
```

### 6. 确认无误后替换

```bash
source scripts/load-openclaw-env.sh
ssh "$OPENCLAW_REMOTE_HOST" "cp $OPENCLAW_REMOTE_CONFIG_CANDIDATE_PATH $OPENCLAW_REMOTE_CONFIG_PATH"
```

### 7. 如需回滚

```bash
source scripts/load-openclaw-env.sh
ssh "$OPENCLAW_REMOTE_HOST" "cp $OPENCLAW_REMOTE_CONFIG_BACKUP_PATH $OPENCLAW_REMOTE_CONFIG_PATH"
```

## 说明

- 这份合并版只补了 `agents.list`
- 没有删除现有插件、通道和认证配置
- 不再把远端真实配置写入仓库内的可提交文件
- 还没有自动生成 `agents/main` 之外的会话状态目录，这部分通常会在 OpenClaw 启动并识别配置后逐步创建
