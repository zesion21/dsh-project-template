# 项目协作规则

本文件定义项目协作规则。从模板创建项目后，按 [README 的填写说明](README.md#填写项目专属约定) 替换下表中的五项占位符。

## 项目专属约定

| 项目 | 待填写内容 |
| --- | --- |
| 项目定位 | {{ 项目名称、主要用途和目标用户 }} |
| 实际技术栈 | {{ 已选框架、数据库和运行环境 }} |
| 目录与技能 | {{ 实际模块路径、目录规则文件和改动前必读的技能 }} |
| 启动与验证 | {{ 本项目实际使用的启动、检查与测试命令及运行目录 }} |
| 特殊约束 | {{ 本项目特有的部署、兼容性、时区或数据约定 }} |

## 讨论与实施

- 评估、讨论和方案阶段只读。收到明确实施指令或用户确认方案后，才在授权范围内修改文件。复杂改动先说明思路，授权自主执行时按授权推进。
- 开工先读 [项目状态快照](docs/PROJECT_STATUS.md)，再查目标文件和现有约定。需要追溯历史时，再读相关日志卷顶部条目。
- 修改模块前主动读取该目录已有的 `AGENTS.md` 和所需技能。处理硬约束冲突时，要求可同时满足就执行较严格者，结论相反就请用户确认。

## 按任务读取规则

- Vue 3 + TypeScript + Ant Design Vue 项目中，`frontend/` 的任何改动前都必须读取并遵循 [frontend 技能](.dsh/skills/frontend/SKILL.md)。技能缺失或无法读取时先说明，按目录规则与框架约定继续，并在交付中标明。
- 后端按实际技术栈选择入口。Midway.js 读 [backend-midway](.dsh/skills/backend-midway/SKILL.md)，Spring Boot 或 Express 的接口与服务层任务读 [backend](.dsh/skills/backend/SKILL.md)，Python 二进制数据处理读 [python-pro](.dsh/skills/python-pro/SKILL.md)，PostgreSQL 表结构或迁移读 [postgresql-designer](.dsh/skills/postgresql-designer/SKILL.md)。
- 编写技术方案、建议书、可研、投标、实施或验收文档时，先读 [skills-doc-writer](.dsh/skills/skills-doc-writer/SKILL.md)。其他技能按任务从 DSH 技能目录选择。

## 安全与质量

- 密钥、密码和 Token 由环境变量注入。日志须脱敏。后端校验所有用户输入，对非公开接口验证身份和权限。数据库查询使用 ORM 或参数化查询。渲染用户输入时转义。
- TypeScript 模块接入 [类型与 lint 检查](README.md#typescript-与-vue-检查)。异步失败须有捕获或统一处理入口。
- 同一逻辑重复超过两处时提取复用。其他语言的函数超过 80 行时拆分。文件和目录用 kebab-case，类型或类用 PascalCase，函数和变量用 camelCase，常量用 UPPER_SNAKE_CASE，框架约定的文件及命名例外见对应技能。
- 公共 TypeScript/JavaScript 函数和类写 JSDoc，其他语言按项目约定写注释。复杂逻辑说明思路，特殊处理说明原因。
- 核心逻辑有单元测试，API 集成测试覆盖正常、异常和边界。运行与变更有关的验证命令，并说明未验证项。
- 技术文档使用 Markdown。接口和表结构变更分别维护 `docs/API-SPEC.md` 与 `docs/DATABASE.md`，需要时从 [文档骨架](templates/docs/)创建。提交标题校验见 `scripts/check-commit.mjs`。

## 状态记录

- 完成一次代码、文档或配置修改后，在 [明细日志](docs/logs/PROJECT_STATUS_LOG.md) 的「变更记录」表头下插入新条目。项目使用当年卷 `docs/logs/PROJECT_STATUS_LOG-YYYY.md` 时，把新条目写入当年卷。
- 同步 [项目状态快照](docs/PROJECT_STATUS.md) 的「最后更新」日期和「最近变更」链接与摘要。有能力、待办或阻塞变化时，就地更新对应小节。
- 在仓库根目录运行 `pwsh -NoProfile -File scripts/check-status.ps1`。CI 使用 `-BaseRef` 指定目标分支并检查已提交的变更。参数和示例见 [README](README.md#检查项目状态)。
