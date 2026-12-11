# 项目状态明细日志

对应[项目状态快照](../PROJECT_STATUS.md)。每次完成修改，在「变更记录」表头下插入新条目，并同步快照日期与摘要。条目按时间倒序。

日志持续增长时，可把旧年份移至 `PROJECT_STATUS_LOG-YYYY.md`，也可把新一年单独记入当年卷。年度卷使用同样的表结构，快照指向当前卷。

## 变更记录

| 日期 | 变更人 | 变更内容 | 涉及文件/模块 | 版本 |
| ---- | ------ | -------- | ------------- | ---- |
| 2026-12-11 | Codex | 精简根指令，分离可选模块规则和文档骨架，整合技能入口，MCP 改为按需挂载，状态检查新增年度卷及提交差异模式 | AGENTS.md、README.md、templates/、.dsh/skills/、cordis.patch.example.yml、scripts/、docs/ | 模板维护 |
| {{ YYYY-MM-DD }} | DSH 迁移 | 模板从 Codex 迁移到 DeepSeek Harness：技能移至 .dsh/skills、MCP 改为 cordis.patch.yml、AGENTS.md/README/脚本同步更新；状态文档改为「快照 + 明细日志」双文件（见 AGENTS.md 硬约束 #26 与 docs/logs/ 说明） | .dsh/skills、cordis.patch.yml、AGENTS.md、README.md、scripts/、docs/PROJECT_STATUS.md、docs/logs/ | {{ v1.0.0 }} |
