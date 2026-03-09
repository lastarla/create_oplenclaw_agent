# Remote Deployment Scripts

## 适用场景

这些脚本用于把本地生成的 OpenClaw 材料部署到远端云主机。

前提：

- 本机可以通过 `ssh` 连接远端主机
- 本机已安装 `rsync`
- 远端主机上 OpenClaw 使用的基础目录已知，默认是 `~/.openclaw`
- 如果你手动传第二个参数，脚本会自动把误展开成本地 home 的路径还原为远端 `~`

## 环境变量

脚本会优先读取以下文件：

- `scripts/openclaw-remote.env.local`

当前推荐使用的变量名：

- `OPENCLAW_REMOTE_HOST`
- `OPENCLAW_REMOTE_BASE_DIR`
- `OPENCLAW_REMOTE_CONFIG_PATH`
- `OPENCLAW_REMOTE_CONFIG_BACKUP_PATH`
- `OPENCLAW_REMOTE_CONFIG_CANDIDATE_PATH`

说明：

- `openclaw-remote.env.local` 已加入 `.gitignore`
- 适合放你自己的机器或云环境默认值
- `openclaw-remote.env.example` 适合提交到 GitHub 作为示例
- 不建议把真实主机地址、真实路径或任何认证信息写进可提交文件

## 目录查看

```bash
bash scripts/inspect-openclaw-remote.sh <user@host> [remote_openclaw_dir]
```

示例：

```bash
bash scripts/inspect-openclaw-remote.sh user@example.com ~/.openclaw
```

也可以直接省略第二个参数：

```bash
bash scripts/inspect-openclaw-remote.sh user@example.com
```

如果已经在 `openclaw-remote.env.local` 里配置了默认值，也可以直接运行：

```bash
bash scripts/inspect-openclaw-remote.sh
```

## 部署材料

```bash
bash scripts/deploy-to-openclaw-remote.sh [--dry-run] <user@host> [remote_openclaw_dir]
```

示例：

```bash
bash scripts/deploy-to-openclaw-remote.sh user@example.com ~/.openclaw
```

预演示例：

```bash
bash scripts/deploy-to-openclaw-remote.sh --dry-run user@example.com ~/.openclaw
```

如果你使用默认远端根目录，也可以直接省略第二个参数：

```bash
bash scripts/deploy-to-openclaw-remote.sh --dry-run user@example.com
```

如果已经在 `openclaw-remote.env.local` 里配置了默认值，也可以直接运行：

```bash
bash scripts/deploy-to-openclaw-remote.sh --dry-run
```

## 生成合并版配置

如果你要把 6 个 agent 正式接到现有 OpenClaw 配置里，建议先在本地生成一份**私有**合并文件：

```bash
bash scripts/generate-merged-openclaw-config.sh
```

默认输出到：

```text
scripts/.generated/openclaw-config-merged.local.json
```

这个文件包含远端当前配置内容，可能带有私有字段，因此：

- 只应保留在本地
- 不应提交到 GitHub
- 建议结合 `team-rules/openclaw-config-merge-plan.md` 使用

## 部署内容

脚本会同步：

- `team-rules/` -> `<remote_openclaw_dir>/team-rules/`
- `captain/` -> `<remote_openclaw_dir>/workspace-captain/`
- `product/` -> `<remote_openclaw_dir>/workspace-product/`
- `architect/` -> `<remote_openclaw_dir>/workspace-architect/`
- `developer/` -> `<remote_openclaw_dir>/workspace-developer/`
- `tester/` -> `<remote_openclaw_dir>/workspace-tester/`
- `devops/` -> `<remote_openclaw_dir>/workspace-devops/`

同时会创建远端 `shared/` 所需的子目录。

## 注意

- 脚本当前使用普通 `rsync -az`，不会主动删除远端已有文件
- 如果远端已经存在同名文件，仍会被本地版本覆盖，请先确认是否需要备份
- 使用 `--dry-run` 时只会预演同步内容，不会真正修改远端文件
- `openclaw-config-draft.json` 只是草案，不会自动覆盖远端实际配置文件
