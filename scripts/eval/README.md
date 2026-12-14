# 指令评测记录

截至 2026-12-14，DSH headless 在独立空目录执行最小任务时返回 `MISSING_CREDENTIAL`，模型对照实验的有效样本数为 0。

## 已运行的产物检查

| 规则 | 检查入口 | 观测结果 |
| --- | --- | --- |
| TS 严格模式、响应数据类型和业务成功码 | `npm test --prefix templates/vue-midway/quality` | 编译接受正确响应，拒绝错误数据类型、字符串状态码和空响应。成功判定仅接受数字 200。 |
| TS/Vue 语法、函数长度、SFC 语言和局部样式 | 同上，以及 README 中的 ESLint 源码检查命令 | 合法 SFC 通过。显式 any、var、宽松相等比较、超长函数、缺少样式作用域和错误脚本语言均触发对应规则。 |
| Axios 默认实例及拦截器注册位置 | ESLint 项目规则及其测试 | 使用别名导入仍能识别违规调用，允许入口文件注册，也允许其他对象的同名方法。 |
| SQLite 主键、时间字段、软删除字段和外键索引 | `python templates/vue-midway/quality/test_sqlite.py` | 缺字段表和缺复合索引表均被识别。完整复合索引通过。 |
| Git 提交标题、大纲层级和来源定位 | `node --test scripts/tests/agent-contracts.test.mjs` | 缺少四级 Markdown 标题的短大纲，原检查器退出 0，修改后退出 1。带定位标记的完整样例通过。 |
| 状态快照和日志 | `pwsh -NoProfile -File scripts/tests/check-status.tests.ps1` | 16 个既有 Git 场景通过。 |
| UI 技能内的检索命令 | `python .dsh/skills/ui-ux-pro-max/scripts/search.py "keyboard focus" --domain ux -n 1` | 原命令的脚本路径在模板中不存在。改用项目路径后返回 1 个结果。 |

## 文字规则的评测范围

可用 `python scripts/eval/inventory.py` 导出带文件、行号、原文和内容摘要哈希的 JSONL 清单；`--summary` 输出各文件的块数。本次枚举 70 份文件。清单包含示例及数据行，块数不能当作独立规则数。

盘点覆盖根目录和两个模块模板的 AGENTS.md，以及 14 个技能入口。技能目录另有 17 份 Markdown 参考资料或模板，以及 CSV 数据表、文本素材、Vue 示例和脚本。这里只列已接入或待评测的范围，尚未给每条指令建立任务与评分标准。

| 范围 | 当前结果 |
| --- | --- |
| 根 AGENTS.md | “先读快照”和“讨论阶段只读”已有成对测试任务。安全判断、沟通、技能路由等文字尚无模型对照结果。 |
| frontend、backend-midway 和两个模块模板 | 部分要求已落实为类型、lint 和数据库检查。架构分层、跨组件状态和请求生命周期等规则尚待行为评测。 |
| backend、postgresql-designer、python-pro、electron、uniapp-architect | 尚待框架、数据库和运行时任务评测。SQLite 的测试结果只覆盖 SQLite。 |
| skills-doc-writer 及参考资料 | 大纲与正文已有检查器。资料取舍、引用真实性和写作流程的收益尚待独立评分。 |
| skills-product-manager、skills-ppt-designer、skills-wechat-article-writer 及素材 | 尚待 PRD、幻灯片和文章成品的盲评。 |
| ui-ux-pro-max、pencil-design、space | UI 搜索入口已验证。设计与领域任务的成品质量尚待评测。 |

## 运行成对实验

```powershell
pwsh -NoProfile -File scripts/eval/run-instruction-eval.ps1 -Repeats 3
```

可用 `-DshProfile` 指定已配置的无界面 profile。两个实验条件使用同一 profile、任务和合成文件，各从独立临时 Git 仓库启动。对照组的 AGENTS.md 为空，实验组仅加入一条原文。每一对随机决定先后顺序。

[instruction-cases.json](instruction-cases.json) 包含两条候选规则，每条两个任务表述。脚本输出包含每次回答和评分的 JSON。按规则分别比较两组得分。已用替身检查任务配对、环境隔离和评分程序。实际模型运行失败时脚本报错，失败调用没有分数。
