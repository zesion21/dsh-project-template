# DSH 项目模板

通过 [DeepSeek Harness](https://github.com/deepseek-ai/deepseek-harness) 使用项目级技能和协作规则。基础模板适用于应用开发、数据处理与文档项目，Vue + Midway 模块规则与 MCP 挂载示例按需使用。

## 创建项目

需要 Git 和 DSH CLI。以下命令导出模板仓库当前提交，并将项目初始化为独立仓库。请使用尚不存在的 `your-project` 目录。

**Windows PowerShell**

```powershell
$dshTemplateArchive = Join-Path ([IO.Path]::GetTempPath()) "dsh-template-$([guid]::NewGuid()).zip"
try {
    git -C dsh-project-template archive --format=zip "--output=$dshTemplateArchive" HEAD
    if ($LASTEXITCODE -ne 0) { throw '模板导出失败' }
    Expand-Archive -LiteralPath $dshTemplateArchive -DestinationPath ./your-project
} finally {
    if (Test-Path -LiteralPath $dshTemplateArchive) { Remove-Item -LiteralPath $dshTemplateArchive }
}
Set-Location ./your-project
git init
```

**Bash（macOS / Linux）**

```bash
mkdir your-project &&
  (set -o pipefail; git -C dsh-project-template archive HEAD | tar -xf - -C your-project) &&
  cd your-project &&
  git init
```

### 填写项目专属约定

打开新项目根目录的 [AGENTS.md](AGENTS.md#项目专属约定)，将「项目专属约定」表里的五处 `{{ ... }}` 替换为本项目的实际信息。

| 项目 | 填写说明 |
| --- | --- |
| 项目定位 | 填项目名称、主要用途和目标用户。 |
| 实际技术栈 | 填已选的框架、数据库和运行环境。单体脚本或文档项目只列实际使用的技术。 |
| 目录与技能 | 用仓库相对路径列出主要模块、对应的 `AGENTS.md` 和改动前必读的 `SKILL.md`。 |
| 启动与验证 | 列出已有的启动、类型检查、构建或测试命令，注明每条命令的运行目录。 |
| 特殊约束 | 写明已确认且影响开发或交付的约定，例如部署环境、浏览器兼容范围或时区。 |

确实不适用的项填「不适用」。尚未确定的技术选型或命令填「待确认」，确定后更新。

按实际情况初始化 `docs/PROJECT_STATUS.md` 和 `docs/logs/PROJECT_STATUS_LOG.md`，将模板自己的维护记录换成新项目首条记录。完成初始化后提交一次，作为本地状态检查的基线。

### 启动 DSH

在项目根目录启动 DSH Web，并选择该目录作为会话工作目录。

```bash
dsh web
```

无界面单次任务使用 `dsh headless "阅读项目状态并总结待办"`。CLI 命令按本机 DSH `0.2.2-rc.5` 核对。

## 目录结构

```text
your-project/
├── AGENTS.md                  # 项目级指令和规则入口
├── README.md                  # 初始化、目录和运行说明
├── cordis.patch.example.yml   # 可选 MCP 配置
├── .dsh/
│   └── skills/                # 项目级技能
├── docs/
│   ├── PROJECT_STATUS.md      # 项目状态快照
│   └── logs/
│       └── PROJECT_STATUS_LOG.md
├── templates/
│   ├── docs/                  # PRD、架构、API、数据库、部署、发布日志骨架
│   └── vue-midway/
│       ├── frontend/AGENTS.md
│       └── backend/AGENTS.md
└── scripts/
    ├── check-status.ps1
    ├── install-skills.ps1
    └── install-skills.sh
```

### 按项目启用模块和文档

Vue 3 + TypeScript + Ant Design Vue、Midway.js 项目可将 `templates/vue-midway/frontend/AGENTS.md` 和 `templates/vue-midway/backend/AGENTS.md` 分别复制到实际模块根目录。仓库已有模块指令时，合并所需条款。模块规则只描述技术与接口约定，应用代码由项目按实际依赖初始化。

需要某份技术文档时，将 `templates/docs/` 下的对应文件复制到 `docs/` 并填写。接口变更用 `API-SPEC.md`，数据库结构变更用 `DATABASE.md`。发布版本对外记录用 `CHANGELOG.md`。

### TypeScript 与 Vue 检查

在新项目根目录安装模板检查工具，传入项目实际存在的源码目录。

```sh
npm ci --prefix templates/vue-midway/quality
node templates/vue-midway/quality/node_modules/eslint/bin/eslint.js --config templates/vue-midway/quality/eslint.config.mjs frontend/src backend/src
npm test --prefix templates/vue-midway/quality
```

在模块的编译配置中将 `templates/vue-midway/quality/tsconfig.base.json` 加入 `extends`（路径相对该 tsconfig），再运行模块自身的类型检查。业务调用方可从公共类型入口导出 [response.ts](.dsh/skills/frontend/reference/response.ts) 的 `Res<T>` 和 `isSuccess`。模板测试同时编译正反例并检查成功码。

SQLite 项目可在迁移后运行 `python templates/vue-midway/quality/check-sqlite.py <数据库文件>`，以只读方式检查业务表主键、时间字段、逻辑删除字段和外键索引。

运行 `git log -1 --format=%s | node scripts/check-commit.mjs` 可校验最近一次提交标题。运行 `node --test scripts/tests/agent-contracts.test.mjs` 验证提交标题与大纲检查器。

### 使用技能

DSH 从 `.dsh/skills/` 发现项目技能的名称和描述，按任务加载正文。可以在对话中点名。开始修改模块前，按 `AGENTS.md` 指向的路径主动加载必读技能和目录规则。

- `frontend` 用于 Vue 3 / TypeScript / Ant Design Vue，`uniapp-architect` 用于 UniApp，`electron` 用于 Electron。
- `backend-midway` 用于 Midway.js，`backend` 用于 Spring Boot 或 Express，`python-pro` 用于 Python 二进制数据处理，`postgresql-designer` 用于 PostgreSQL。
- 其他技能覆盖产品、设计、方案写作、演示、公众号与航天遥感，可查看 `.dsh/skills/` 中各技能的 `SKILL.md`。

需要在其他项目复用时，可运行 `pwsh -NoProfile -File scripts/install-skills.ps1` 或 `bash scripts/install-skills.sh`，复制到 `$DSH_HOME/skills`（默认 `~/.dsh/skills`）。安装脚本跳过已有同名技能。

## 按需挂载 MCP

将 [cordis.patch.example.yml](cordis.patch.example.yml) 复制为 `cordis.patch.yml`，把需要的服务的 `disabled` 改为 `false`。共享模板仓库忽略本地的 `cordis.patch.yml`。服务命令由 DSH 在宿主机执行，启用前确认来源及运行环境。

| 服务 | 所需命令或配置 |
| --- | --- |
| docx、fetch | `uvx` |
| pdf-reader、excel、web-browsing | `npx` |
| ragflow | `uv`、已部署的 `ragflow-mcp` 本地项目和下列环境变量 |

启用 RagFlow 前，在启动 DSH 的环境中设置 `RAGFLOW_MCP_DIR`（项目绝对路径）、`RAGFLOW_URL`（API 地址）、`RAGFLOW_API_KEY`（密钥）。

```bash
dsh web --patch ./cordis.patch.yml --dump-config
dsh web --patch ./cordis.patch.yml
```

第一条查看合成配置。第二条启动后，在 DSH 会话里确认已出现对应服务的工具，并用一项只读操作验证连通性。

## 检查项目状态

`docs/PROJECT_STATUS.md` 就地维护当前状态。完成一次修改后，在 `docs/logs/PROJECT_STATUS_LOG.md` 或当年卷 `docs/logs/PROJECT_STATUS_LOG-YYYY.md` 的「变更记录」表头下插入新行。同步快照的「最后更新」和「最近变更」。日志持续增长时可按年分卷，快照链接指向当前卷。

**本地检查**覆盖暂存、未暂存及未跟踪文件。

```powershell
pwsh -NoProfile -File scripts/check-status.ps1
```

**CI 检查**比较目标分支与当前提交的合并基点至 `HEAD`。请先取到目标分支与合并基点所需的历史。以下目标分支为 `main` 示例。

```powershell
pwsh -NoProfile -File scripts/check-status.ps1 -BaseRef origin/main
```

Windows 也可用 `powershell -NoProfile -File scripts/check-status.ps1`。退出码 `1` 表示状态记录不符合约定，`2` 表示 Git 仓库或基准无法读取。模板可直接运行脚本，DSH 的可选 [Codex 钩子桥接](https://github.com/deepseek-ai/deepseek-harness/blob/dsh-v0.2.2-rc.5/packages/experimental/hooks-codex/README.md) 需要单独配置。

维护模板时，可用 `pwsh -NoProfile -File scripts/tests/check-status.tests.ps1` 在临时 Git 仓库验证检查脚本。
