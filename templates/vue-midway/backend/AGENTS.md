# Midway 后端模块

适用于 Midway.js + TypeScript。修改本目录前，从仓库根目录读取 `.dsh/skills/backend-midway/SKILL.md`，涉及 PostgreSQL 结构或迁移时同时读取 `.dsh/skills/postgresql-designer/SKILL.md`。按项目实际配置选用 ORM 和数据库。

## 分层与接口

- Controller 校验参数、调用 Service 并返回响应。Service 处理业务逻辑和事务。Repository 负责数据访问，Service 不直接写 SQL。
- RESTful 接口使用 GET 查询、POST 新增、PUT 修改、DELETE 删除。响应体和成功判定采用 `.dsh/skills/frontend/reference/response.ts` 中的共享契约。失败使用约定的错误码（401 未登录、403 无权限、500 服务端错误），业务自定义码从 10000 起分配。
- 接口变更同步 `docs/API-SPEC.md`，并覆盖主要正常、异常和边界场景的集成测试。

## 数据库

- SQLite 迁移结果用 `templates/vue-midway/quality/check-sqlite.py` 校验字段及外键索引。其他数据库同样要求主键、创建和更新时间、关联字段索引。删除操作使用 `is_deleted`。
- 多表写操作在同一事务内完成。表结构或迁移变更同步 `docs/DATABASE.md`。
- 使用本模块 `package.json` 中适用的测试和构建命令验证改动。
