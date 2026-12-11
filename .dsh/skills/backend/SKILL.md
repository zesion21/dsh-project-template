---
name: backend
description: 开发或评审 Spring Boot（含 MyBatis）或 Node.js Express 后端的 API 契约、服务层、数据访问和集成测试。Midway.js 项目使用 backend-midway。
license: MIT
---

# Spring Boot 与 Express 后端

- 根据现有依赖、入口和模块级规则判断实际框架、ORM 和数据库。Spring Boot 沿用项目的 Java、校验与事务约定，Express 沿用该项目的中间件、校验和错误处理。
- 先核对接口文档与前端调用方。新增或修改接口时明确方法和路径、请求参数、响应类型、业务错误码及兼容影响，同步维护接口文档。
- 在入口完成输入验证和鉴权。业务逻辑、事务和数据访问沿用已有分层，加入并发或重试前先确定幂等性和一致性要求。
- 通过集成测试验证正常、异常和边界条件。涉及数据库变更时核对迁移和索引，沿用项目已有的测试环境和依赖启动方式。
