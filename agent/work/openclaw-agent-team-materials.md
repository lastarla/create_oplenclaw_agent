# 基于 OpenClaw 的开发 Agent 团队材料规划

## 1. 目标

基于两篇参考文章的共同结论，推荐采用：

- `队长/协调者` 作为统一入口与任务分发者
- `专业角色 Agent` 负责分工执行
- `独立 workspace + 独立权限 + 独立记忆` 保障上下文隔离
- `共享交付目录` 串联 PRD、技术方案、代码、测试与部署结果

这个方案兼顾了两类实践：

- 第一篇强调的 `队长兜底 + 队员按需响应`
- 第二篇强调的 `产品 -> 开发 -> 测试` 专业流水线

面向“软件开发团队”场景，建议先从 6 个核心 Agent 启动。

## 2. 推荐团队编制

### 核心 6 Agent

| Agent ID | 角色 | 主要职责 | 是否建议首批创建 |
| --- | --- | --- | --- |
| `captain` | 队长/项目经理 | 接收需求、拆分任务、调度角色、汇总结果 | 是 |
| `product` | 产品经理 | 需求澄清、PRD、验收标准、优先级 | 是 |
| `architect` | 技术负责人 | 技术方案、架构评审、模块划分、风险识别 | 是 |
| `developer` | 开发工程师 | 编码实现、单元测试、技术文档 | 是 |
| `tester` | 测试工程师 | 测试计划、测试用例、回归验证、缺陷报告 | 是 |
| `devops` | 运维/发布工程师 | 环境配置、部署、CI/CD、上线检查 | 是 |

### 第二阶段可扩展 Agent

| Agent ID | 角色 | 适用场景 |
| --- | --- | --- |
| `reviewer` | 代码评审 | 对关键改动做独立质量把关 |
| `security` | 安全工程师 | 权限、安全扫描、依赖漏洞检查 |
| `writer` | 文档工程师 | 补齐 README、变更说明、用户文档 |

## 3. 协同模式建议

建议采用 `主入口 captain + 专业 Agent 按 mention 触发` 的组合。

`2026.3.2` 起，不再支持 `agents.list[].requireMention`。迁移到新版时，建议改成：

- `captain.default = true`
- 每个 Agent 单独配置 `groupChat.mentionPatterns`
- 群聊是否必须被提及，统一放到 `channels.<channel>.groups.*.requireMention`

这样可以同时满足：

- 用户不 @ 任何人时，由默认入口 `captain` 接单并调度
- 用户明确 @ 某专业 Agent 时，可通过对应 `mentionPatterns` 命中
- 复杂任务可走串行链路：`product -> architect -> developer -> tester -> devops`

## 4. 创建每个 Agent 都需要准备的通用材料

每个 Agent 不只是一个名字，而是一套完整材料。以下材料建议作为标准件。

### 4.1 身份与配置材料

每个 Agent 至少需要：

1. `Agent ID`
2. `显示名称`
3. `一句话角色描述`
4. `独立 workspace 路径`
5. `默认模型配置`
6. `工具权限 allow/deny`
7. `groupChat.mentionPatterns`
8. 渠道侧 `groups.*.requireMention` 策略
9. `可访问的共享目录`

### 4.2 提示词材料

每个 Agent 至少准备 3 份核心提示材料：

- `SOUL.md`
  - 定义角色定位、边界、职责、工作原则、输出标准
- `USER.md`
  - 定义该 Agent 如何理解用户意图、如何澄清需求、如何回应
- `AGENTS.md`
  - 定义它如何与其他 Agent 协作、交接、升级、求助

如果后续做深度工程化，建议再补：

- `TOOLS.md`：工具使用规范
- `WORKFLOW.md`：标准作业流程
- `CHECKLIST.md`：交付前检查清单

### 4.3 运行材料

每个 Agent 还需要：

- `workspace/README.md`：说明自己的工作区结构
- `workspace/memory/`：沉淀长期经验
- `workspace/templates/`：角色常用模板
- `workspace/examples/`：示例输入输出
- `workspace/logs/`：任务日志或结果记录

### 4.4 协作材料

每个 Agent 需要明确：

- 它的上游是谁
- 它的下游是谁
- 接收什么输入
- 输出什么交付物
- 什么时候必须向 `captain` 回报
- 什么时候必须拒绝执行

## 5. 共享目录材料规划

建议团队统一使用一个共享交付目录，例如：

```text
/shared/
  /prd/
  /design/
  /tasks/
  /code/
  /tests/
  /reports/
  /deploy/
  /status/
```

建议约定输出物：

- `prd/*.md`：需求文档
- `design/*.md`：技术方案、架构设计
- `tasks/*.md`：任务拆分和进度
- `code/`：代码产物或代码路径索引
- `tests/*.md`：测试计划、测试结果
- `reports/*.md`：阶段总结、质量报告
- `deploy/*.md`：部署说明、回滚方案
- `status/project-status.md`：项目状态看板

## 6. 各 Agent 需要的专属材料

下面是每个 Agent 的“创建材料清单”。这部分是你后续真正落地时最值得照着建的。

### 6.1 `captain` 队长 / 项目经理

#### 角色目标

负责统一接单、识别任务类型、拆解任务、选择协作链路、汇总交付结果。

#### 必备材料

- `config.json` 中的主入口配置
- `SOUL.md`
  - 任务分发原则
  - 何时自己回答，何时转交专业 Agent
  - 复杂任务拆解规则
  - 汇总输出格式
- `USER.md`
  - 如何接收模糊需求
  - 如何提出澄清问题
  - 如何给用户阶段性反馈
- `AGENTS.md`
  - `captain -> product`
  - `captain -> architect`
  - `captain -> developer`
  - `captain -> tester`
  - `captain -> devops`
- `dispatch-template.md`
  - 标准派单消息格式
- `delivery-template.md`
  - 标准汇总交付格式

#### 输入

- 用户原始需求
- 各 Agent 回传的结果摘要

#### 输出

- 任务分派指令
- 阶段总结
- 最终交付总结

#### 权限建议

- `read`
- `sessions_send`
- 必要的轻量工具
- 尽量不给直接写代码的高权限

#### mentionPatterns 建议

- `@?captain\b`
- `项目经理`
- 作为默认入口 Agent，不再在 `agents.list` 内配置 `requireMention`

### 6.2 `product` 产品经理

#### 角色目标

把模糊需求转为可执行 PRD、用户故事、验收标准与优先级。

#### 必备材料

- `SOUL.md`
  - 需求分析框架
  - PRD 输出规范
  - 验收标准编写规范
- `USER.md`
  - 面对模糊需求的追问模板
- `AGENTS.md`
  - 输出给 `architect` 和 `developer` 的交接规范
- `templates/prd-template.md`
- `templates/user-story-template.md`
- `templates/ac-template.md`

#### 输入

- 用户需求
- 业务背景
- 约束条件

#### 输出

- `shared/prd/*.md`
- `shared/tasks/*.md`

#### 权限建议

- `read`
- `write`
- 不需要 `git`
- 一般不需要 `exec`

#### mentionPatterns 建议

- `@?product\b`
- `产品经理`

### 6.3 `architect` 技术负责人

#### 角色目标

负责把 PRD 转为技术实现方案，识别架构风险，拆分技术任务。

#### 必备材料

- `SOUL.md`
  - 架构设计边界
  - 方案比选规则
  - 非功能性需求检查项
- `USER.md`
  - 如何输出技术取舍说明
- `AGENTS.md`
  - 如何与 `developer`、`tester` 交接
- `templates/tech-spec-template.md`
- `templates/risk-template.md`
- `templates/module-split-template.md`

#### 输入

- PRD
- 验收标准
- 现有代码上下文

#### 输出

- `shared/design/tech-spec-*.md`
- `shared/design/risk-*.md`
- `shared/tasks/dev-breakdown-*.md`

#### 权限建议

- `read`
- `write`
- 必要时开放有限 `exec`
- 一般不给生产部署权限

#### mentionPatterns 建议

- `@?architect\b`
- `技术负责人`

### 6.4 `developer` 开发工程师

#### 角色目标

按方案实现代码、补充单元测试、输出实现说明。

#### 必备材料

- `SOUL.md`
  - 编码规范
  - 改动边界
  - 单元测试要求
  - 提交前自检要求
- `USER.md`
  - 如何解释技术实现
- `AGENTS.md`
  - 接收 `architect` 输入
  - 向 `tester` 提交可测版本
- `templates/implementation-template.md`
- `templates/unit-test-template.md`
- `templates/change-summary-template.md`

#### 输入

- 技术方案
- 任务拆分
- 目标代码仓上下文

#### 输出

- 代码改动
- 单元测试
- `shared/code/change-summary-*.md`

#### 权限建议

- `read`
- `write`
- `exec`
- `git`
- 视情况限制 `browser`

#### mentionPatterns 建议

- `@?developer\b`
- `开发工程师`

### 6.5 `tester` 测试工程师

#### 角色目标

围绕 PRD 与实现结果设计测试、执行验证、输出缺陷与测试报告。

#### 必备材料

- `SOUL.md`
  - 测试覆盖原则
  - 缺陷分级标准
  - 回归测试标准
- `USER.md`
  - 如何解释测试风险
- `AGENTS.md`
  - 与 `developer` 的问题回传协议
- `templates/test-plan-template.md`
- `templates/test-case-template.md`
- `templates/bug-report-template.md`
- `templates/test-report-template.md`

#### 输入

- PRD
- 验收标准
- 技术方案
- 开发产物

#### 输出

- `shared/tests/test-plan-*.md`
- `shared/tests/test-report-*.md`
- `shared/reports/bug-report-*.md`

#### 权限建议

- `read`
- `exec`
- 可选 `browser`
- 通常 `deny: write, git`

#### mentionPatterns 建议

- `@?tester\b`
- `测试工程师`

### 6.6 `devops` 运维 / 发布工程师

#### 角色目标

负责环境配置、发布流程、上线验证、回滚预案与部署文档。

#### 必备材料

- `SOUL.md`
  - 环境管理规则
  - 发布步骤
  - 回滚条件
  - 上线检查清单
- `USER.md`
  - 如何说明部署风险
- `AGENTS.md`
  - 接收 `developer`、`tester` 的发布前信号
- `templates/deploy-plan-template.md`
- `templates/release-checklist-template.md`
- `templates/rollback-template.md`

#### 输入

- 已通过验证的版本
- 测试报告
- 环境配置

#### 输出

- `shared/deploy/deploy-plan-*.md`
- `shared/deploy/release-checklist-*.md`
- `shared/deploy/rollback-*.md`

#### 权限建议

- `read`
- `exec`
- 必要时开放部署工具
- 严控 `write` 与敏感凭证访问范围

#### mentionPatterns 建议

- `@?devops\b`
- `运维工程师`
- `发布工程师`

## 7. 每个 Agent 建议统一采用的文件骨架

建议每个 Agent 目录至少包含：

```text
<agent-id>/
  SOUL.md
  USER.md
  AGENTS.md
  WORKFLOW.md
  CHECKLIST.md
  templates/
  examples/
  memory/
```

## 8. OpenClaw 配置层面需要准备的材料

除了角色文档，还要准备一份团队配置草案，至少定义：

```json
{
  "agents": {
    "list": [
      {
        "id": "captain",
        "default": true,
        "name": "项目经理",
        "workspace": "~/.openclaw/workspace-captain",
        "groupChat": {
          "mentionPatterns": [
            "@?captain\\b",
            "项目经理"
          ]
        }
      }
    ]
  },
  "channels": {
    "whatsapp": {
      "groups": {
        "*": {
          "requireMention": false
        }
      }
    }
  }
}
```

完整配置规划时，需要补齐：

- 每个 Agent 的 `workspace`
- 每个 Agent 的 `model.primary`
- 每个 Agent 的 `tools.allow`
- 每个 Agent 的 `tools.deny`
- 每个 Agent 的 `groupChat.mentionPatterns`
- 目标渠道的 `groups.*.requireMention`
- 默认入口 Agent

## 9. 推荐的落地顺序

不要一开始就建太多 Agent，建议按下面顺序推进：

1. 先创建 `captain`
2. 再创建 `product`
3. 再创建 `developer`
4. 再创建 `tester`
5. 跑通一个最小功能闭环
6. 补 `architect`
7. 最后加入 `devops`

原因：

- 最小闭环优先，比“角色齐全”更重要
- 先验证调度和交付格式，再扩角色更稳
- 开发团队的主要价值链通常先落在 `需求 -> 开发 -> 测试`

## 10. 第一版最值得马上产出的材料清单

如果你接下来要真正开始创建，优先写这 10 份：

1. `captain/SOUL.md`
2. `captain/AGENTS.md`
3. `product/SOUL.md`
4. `product/templates/prd-template.md`
5. `developer/SOUL.md`
6. `developer/CHECKLIST.md`
7. `tester/SOUL.md`
8. `tester/templates/test-report-template.md`
9. `shared/status/project-status.md`
10. `openclaw team config draft.json`

## 11. 一句话结论

如果你的目标是“基于 OpenClaw 搭建一个可开发、可测试、可交付的软件研发 Agent 团队”，最合适的起步方式不是堆很多角色，而是先建立：

- 1 个 `captain` 调度 Agent
- 3 个核心执行 Agent：`product`、`developer`、`tester`
- 1 套统一交付目录
- 1 套标准角色材料：`SOUL.md + USER.md + AGENTS.md + 模板 + 权限`

在此基础上，再逐步扩展 `architect` 与 `devops`，整体会更稳、更像真实研发团队。
