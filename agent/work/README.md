# OpenClaw Agent Team Workspace

这个目录存放基于 OpenClaw 搭建开发 Agent 团队所需的落地材料。

目录约定：

- `team-rules/`：正式的团队规则目录，部署时建议放到 `~/.openclaw/team-rules/`
- `captain/`：队长 / 项目经理 Agent
- `product/`：产品经理 Agent
- `architect/`：技术负责人 Agent
- `developer/`：开发工程师 Agent
- `tester/`：测试工程师 Agent
- `devops/`：运维 / 发布工程师 Agent
- `scripts/`：本地部署到云端 OpenClaw 的辅助脚本

使用建议：

1. 先阅读 `team-rules/README.md`
2. 部署时把 `team-rules/` 放到远端 `~/.openclaw/team-rules/`
3. 再把各 Agent 目录复制到对应 workspace
4. 先落地 `captain`、`product`、`developer`、`tester`
5. 跑通一个最小需求闭环后，再启用 `architect` 和 `devops`
