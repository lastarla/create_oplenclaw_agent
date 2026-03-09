# Scripts

共用部署脚本，所有 agent（work、study 等）共享。

## 配置

复制 `openclaw-remote.env.example` 为 `openclaw-remote.env.local`，填入你的远端信息。

## 命令

### 1. push-agent — 推送 agent 到云端

```bash
bash scripts/push-agent.sh <agent-dir>
```

将本地 agent 目录推送到云端创建新 agent。远端已存在同名目录则失败。

示例：

```bash
bash scripts/push-agent.sh study              # 推送 study agent
bash scripts/push-agent.sh work/developer     # 推送 work 下的 developer
bash scripts/push-agent.sh work/team-rules    # 推送 team-rules
```

### 2. merge-config — 合并 agent 配置到云端 json

```bash
bash scripts/merge-config.sh <agent-dir> [agent-dir ...]
```

拉取云端 `openclaw.json`，合并本地新增 agent 的配置（从各目录的 `openclaw-config-draft.json` 读取），生成新的合并文件。id 冲突的 agent 会跳过并警告。

输出到：`scripts/.generated/openclaw-config-merged.local.json`

示例：

```bash
bash scripts/merge-config.sh study           # 只合并 study
bash scripts/merge-config.sh work study      # 合并 work 和 study
```
