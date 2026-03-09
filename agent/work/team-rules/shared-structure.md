# 共享交付目录规范

建议的共享目录结构：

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

输出物约定：

- `prd/*.md`：PRD、用户故事、验收标准
- `design/*.md`：技术方案、架构决策、风险说明
- `tasks/*.md`：任务拆解、进度看板、交接记录
- `code/*.md`：变更摘要、代码路径索引、实现说明
- `tests/*.md`：测试计划、测试用例、测试报告
- `reports/*.md`：阶段总结、缺陷报告、质量报告
- `deploy/*.md`：部署计划、发布检查单、回滚预案
- `status/project-status.md`：统一项目状态
