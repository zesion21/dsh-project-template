# 项目状态快照

> - 最后更新：2026-12-14

开工时读本快照。需要追溯变更时，从[明细日志](logs/PROJECT_STATUS_LOG.md)查看相关条目。

## 项目概况

| 项目名称 | DeepSeek Harness 项目模板 |
| --- | --- |
| 当前阶段 | 模板维护 |
| 运行环境 | Git、DeepSeek Harness、PowerShell 或 Bash |

## 能力基线

| 能力域 | 当前状态 | 位置 |
| --- | --- | --- |
| 项目指令 | 根规则提供五项项目专属约定占位符，并按任务指向技能与模块规则 | [AGENTS.md](../AGENTS.md) |
| 模块和文档 | 按需启用技术文档与 Vue + Midway 模块规则 | [templates](../templates/) |
| MCP | 六个可选服务示例，默认禁用，RagFlow 路径从环境读取 | [配置示例](../cordis.patch.example.yml) |
| 状态检查 | 支持工作区和基准分支检查，识别主日志及年度卷，并提供 Git 回归测试 | [check-status.ps1](../scripts/check-status.ps1) |

## 最近变更

| 日期 | 摘要 |
| --- | --- |
| 2026-12-14 | 新增 [TypeScript 与 Vue 检查](../README.md#typescript-与-vue-检查)、响应体类型及提交标题测试。DSH 文字规则对照评测等待模型凭据。 |

## 待开发项

暂无已确认事项。

## 阻塞问题

暂无。
