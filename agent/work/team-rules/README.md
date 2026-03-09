# Team Rules

这里放所有 Agent 共用的团队规则。

这是正式版本，建议部署到：

```text
~/.openclaw/team-rules/
```

目录定位：

- `team-rules/` 是规则源，不是产出目录
- 所有 Agent 都应先读取这里的规则，再开始执行任务
- 具体产出物应写入 `shared/` 及其子目录，而不是写回 `team-rules/`

包含内容：

- `shared-structure.md`：共享交付目录规范
- `message-protocol.md`：Agent 间消息与交接格式
- `naming-conventions.md`：命名规范
- `project-status-template.md`：项目状态看板模板
- `openclaw-config-draft.json`：团队配置草案
- `decision-log-template.md`：关键决策记录模板
