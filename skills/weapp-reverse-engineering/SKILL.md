---
name: weapp-reverse-engineering
description: 微信小程序项目逆向工程技能。从现有 Django + DRF 代码逆向生成架构文档、Mermaid 类图和 OpenAPI 文档。
---

# 逆向工程技能

## Overview

此技能负责：
1. 分析现有 Django 代码 → 生成 Mermaid 类图
2. 分析现有 DRF API → 生成 OpenAPI 文档
3. 分析项目结构 → 生成架构文档

## 使用场景

- 首次使用工作流处理既有项目时
- 需要为现有代码补充文档时

## 输入

- `现有 Django 项目`: backend/ 目录
- `现有 Taro 项目`: frontend/ 目录（如有）

## 输出

- 架构文档: `docs/architecture/index.md`
- Mermaid 类图: `docs/design/db/models.mmd`
- OpenAPI 文档: `docs/design/api/openapi.yaml`

## 执行流程

### Step 1: 分析项目结构

检查现有代码结构：
1. Django Apps 列表
2. 每个 App 的 Models
3. 每个 App 的 Views/ViewSets
4. URL 路由配置

### Step 2: 逆向生成类图

对于每个 Django Model：
1. 提取字段定义
2. 提取关系定义（ForeignKey, ManyToMany, OneToOne）
3. 转换为 Mermaid ER Diagram 语法

示例输出：
```mermaid
erDiagram
    USER ||--o{ POST : writes
    USER ||--o{ COMMENT : writes
    
    USER {
        int id PK
        string username
        string email
        datetime created_at
    }
    
    POST {
        int id PK
        int user_id FK
        string title
        text content
        datetime created_at
    }
    
    COMMENT {
        int id PK
        int post_id FK
        int user_id FK
        text content
        datetime created_at
    }
```

### Step 3: 逆向生成 OpenAPI

对于每个 DRF ViewSet：
1. 提取 HTTP 方法（GET, POST, PUT, PATCH, DELETE）
2. 提取请求参数
3. 提取响应格式
4. 转换为 OpenAPI 3.0 语法

### Step 4: 生成架构文档

根据项目结构生成架构文档：
1. 后端模块列表
2. 前端模块列表
3. 技术栈
4. 部署架构（推测）

### Step 5: 创建文档目录结构

```
docs/
├── architecture/
│   └── index.md
├── design/
│   ├── db/
│   │   └── models.mmd
│   └── api/
│       └── openapi.yaml
└── requirements/
    └── user-stories/
```

## Django 模型到 Mermaid 映射

| Django 字段 | Mermaid 语法 |
|------------|-------------|
| `id = models.AutoField(primary_key=True)` | `int id PK` |
| `name = models.CharField(max_length=100)` | `string name` |
| `description = models.TextField()` | `text description` |
| `created_at = models.DateTimeField(auto_now_add=True)` | `datetime created_at` |
| `user = models.ForeignKey(User, on_delete=models.CASCADE)` | `int user_id FK` |
| `tags = models.ManyToManyField(Tag)` | `}o--o{` |

## DRF ViewSet 到 OpenAPI 映射

| ViewSet Action | OpenAPI Operation |
|---------------|-------------------|
| `list()` | GET /resources |
| `retrieve()` | GET /resources/{id} |
| `create()` | POST /resources |
| `update()` | PUT /resources/{id} |
| `partial_update()` | PATCH /resources/{id} |
| `destroy()` | DELETE /resources/{id} |
| 自定义 action | 自定义 endpoint |

## 重要提示

1. **手动确认**: 逆向工程结果需要用户确认准确性
2. **推测标注**: 对于不确定的内容，标注为"推测"
3. **保持简洁**: 只生成必要的文档，不过度设计
4. **代码优先**: 如果代码与文档不一致，以代码为准
