---
name: weapp-api-design
description: 微信小程序项目 API 设计技能。根据 User Story 和架构文档，生成 OpenAPI 3.0 规范的接口文档。
---

# API 设计技能

## Overview

此技能负责：
1. 分析 User Story 中的接口需求
2. 设计 RESTful API
3. 生成 OpenAPI 3.0 规范的接口文档

## 使用场景

当 `weapp-fullstack-workflow` 调用此技能时使用。

## 输入

- `User Story 文档`: `docs/requirements/user-stories/`
- `架构文档`: `docs/architecture/index.md`
- `现有 OpenAPI 文档`: `docs/design/api/openapi.yaml`（如有）

## 输出

- OpenAPI 文档: `docs/design/api/openapi.yaml`

## OpenAPI 文档模板

```yaml
openapi: 3.0.3
info:
  title: 微信小程序 API
  version: 1.0.0
  description: 微信小程序后端 API 文档

servers:
  - url: http://localhost:8000/api/v1
    description: 本地开发服务器
  - url: https://api.example.com/v1
    description: 生产服务器

paths:
  /users/me:
    get:
      summary: 获取当前用户信息
      tags:
        - User
      security:
        - BearerAuth: []
      responses:
        '200':
          description: 成功
          content:
            application/json:
              schema:
                $ref: '#/components/schemas/User'
        '401':
          $ref: '#/components/responses/Unauthorized'

components:
  securitySchemes:
    BearerAuth:
      type: http
      scheme: bearer
      bearerFormat: JWT

  schemas:
    User:
      type: object
      properties:
        id:
          type: integer
          example: 1
        username:
          type: string
          example: johndoe
        email:
          type: string
          format: email
          example: john@example.com

  responses:
    Unauthorized:
      description: 未授权
      content:
        application/json:
          schema:
            type: object
            properties:
              detail:
                type: string
                example: Authentication credentials were not provided.
```

## 执行流程

### Step 1: 收集接口需求

从所有相关的 User Story 中提取接口需求：
1. 需要哪些 API 端点
2. 每个端点的功能
3. 请求参数和响应格式
4. 认证和权限要求

### Step 2: 对照现有 API

检查 `docs/design/api/openapi.yaml`：
1. 是否有已存在的相关 API
2. 新需求是否需要扩展现有 API
3. 是否有冲突或不一致

### Step 3: 设计 API 端点

遵循 RESTful 原则：

| 操作 | HTTP 方法 | URL 模式 |
|------|-----------|----------|
| 列表 | GET | /resources |
| 详情 | GET | /resources/{id} |
| 创建 | POST | /resources |
| 更新 | PUT/PATCH | /resources/{id} |
| 删除 | DELETE | /resources/{id} |

### Step 4: 定义 Schema

为每个资源定义数据模型：
1. 请求体的结构
2. 响应体的结构
3. 验证规则
4. 示例数据

### Step 5: 生成 OpenAPI 文档

使用 OpenAPI 3.0 规范生成 YAML 文档。

### Step 6: 保存文档

将 OpenAPI 文档保存到 `docs/design/api/openapi.yaml`。

## 认证方案

微信小程序推荐使用 JWT Token：
1. 小程序登录获取 code
2. 后端用 code 换取 openid/session_key
3. 生成 JWT Token 返回给小程序
4. 后续请求携带 JWT Token

## 分页规范

列表接口使用分页：

```yaml
/users:
  get:
    parameters:
      - name: page
        in: query
        schema:
          type: integer
          default: 1
      - name: page_size
        in: query
        schema:
          type: integer
          default: 20
          maximum: 100
```

响应格式：
```json
{
  "count": 100,
  "page": 1,
  "page_size": 20,
  "results": [...]
}
```

## 错误响应规范

```yaml
components:
  schemas:
    Error:
      type: object
      properties:
        code:
          type: string
          example: VALIDATION_ERROR
        message:
          type: string
          example: 验证失败
        details:
          type: array
          items:
            type: object
            properties:
              field:
                type: string
              message:
                type: string
```

## 重要提示

1. **RESTful 原则**: 遵循 RESTful 设计规范
2. **版本控制**: API 路径包含版本号 (/v1/)
3. **认证安全**: 使用 JWT，token 通过 Header 传递
4. **分页**: 列表接口必须支持分页
5. **错误处理**: 定义统一的错误响应格式
6. **保持一致**: 确保新 API 与现有 API 风格一致
