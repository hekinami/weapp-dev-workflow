---
name: weapp-db-design
description: 微信小程序项目数据库设计技能。根据 User Story 和架构文档，生成 Mermaid 类图。
---

# 数据库设计技能

## Overview

此技能负责：
1. 分析 User Story 中的数据需求
2. 设计数据库模型
3. 生成 Mermaid 类图

## 使用场景

当 `weapp-fullstack-workflow` 调用此技能时使用。

## 输入

- `User Story 文档`: `docs/requirements/user-stories/`
- `架构文档`: `docs/architecture/index.md`
- `现有类图`: `docs/design/db/models.mmd`（如有）

## 输出

- Mermaid 类图: `docs/design/db/models.mmd`

## Mermaid 类图模板

```mermaid
erDiagram
    USER ||--o{ ORDER : places
    ORDER ||--o{ ORDER_ITEM : contains
    PRODUCT ||--o{ ORDER_ITEM : included_in
    
    USER {
        int id PK
        string username
        string email
        string password_hash
        datetime created_at
        datetime updated_at
    }
    
    ORDER {
        int id PK
        int user_id FK
        string status
        decimal total_amount
        datetime created_at
        datetime updated_at
    }
    
    ORDER_ITEM {
        int id PK
        int order_id FK
        int product_id FK
        int quantity
        decimal price
    }
    
    PRODUCT {
        int id PK
        string name
        string description
        decimal price
        int stock
        datetime created_at
    }
```

## 执行流程

### Step 1: 收集数据需求

从所有相关的 User Story 中提取数据需求：
1. 实体（需要持久化的对象）
2. 属性（实体的字段）
3. 关系（实体之间的关联）
4. 约束（唯一性、必填等）

### Step 2: 对照现有模型

检查 `docs/design/db/models.mmd`：
1. 是否有已存在的相关模型
2. 新需求是否需要扩展现有模型
3. 是否有冲突或不一致

### Step 3: 设计新模型

对于每个新实体：
1. 确定主键（自增 ID 或 UUID）
2. 列出所有字段及类型
3. 定义字段约束
4. 确定与其他模型的关系

### Step 4: 生成类图

使用 Mermaid ER Diagram 语法生成类图。

### Step 5: 保存文档

将类图保存到 `docs/design/db/models.mmd`。

## Django 模型字段参考

| 需求字段类型 | Django 字段 |
|-------------|-------------|
| 短文本 | CharField(max_length=xxx) |
| 长文本 | TextField |
| 整数 | IntegerField |
| 浮点数 | DecimalField(max_digits=xxx, decimal_places=xxx) |
| 布尔值 | BooleanField |
| 日期 | DateField |
| 时间 | TimeField |
| 日期时间 | DateTimeField |
| 外键 | ForeignKey |
| 多对多 | ManyToManyField |
| 图片/文件 | ImageField / FileField |
| JSON | JSONField |
| UUID | UUIDField |

## 关系类型

| 关系 | Mermaid 语法 | Django 实现 |
|------|-------------|-------------|
| 一对多 | `||--o{` | ForeignKey |
| 一对一 | `||--||` | OneToOneField |
| 多对多 | `}o--o{` | ManyToManyField |

## 重要提示

1. **遵循命名规范**: 
   - 模型名: PascalCase (如 UserProfile)
   - 字段名: snake_case (如 created_at)
2. **添加时间戳**: 几乎所有模型都需要 created_at 和 updated_at
3. **考虑性能**: 对于频繁查询的字段，考虑添加索引
4. **软删除**: 推荐使用 is_deleted 字段而非真正删除数据
5. **保持一致性**: 确保新设计与现有模型风格一致
