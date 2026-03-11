---
name: weapp-fullstack-workflow
description: 微信小程序全栈开发工作流主入口。自动编排架构设计、需求分析、功能设计、测试生成、代码生成和文档同步的完整流程，支持用户反馈驱动的阶段回溯。
---

# 微信小程序全栈开发工作流

## Overview

这是一个自动化的全栈开发工作流，包含以下阶段：

```
阶段-1: 逆向工程 (weapp-reverse-engineering)  [仅既有项目首次使用]
阶段0:  架构设计/评估 (weapp-architecture-review)
阶段1:  需求分析 (weapp-requirements)
阶段2:  功能设计 (weapp-db-design + weapp-api-design)
阶段3:  测试生成 (weapp-test-generation)
阶段4:  代码生成 (weapp-backend-code + weapp-frontend-code)
阶段5:  文档同步 (weapp-doc-sync)
```

## 工作流规则

### 阶段执行顺序

1. **自动按顺序执行**: 每个阶段完成后，等待用户反馈
2. **用户确认后继续**: 只有用户确认当前阶段满意后，才进入下一阶段
3. **反馈驱动回溯**: 用户可以要求回到任何早期阶段进行调整

### 用户反馈点（6个）

| 阶段 | 反馈内容 |
|------|----------|
| 阶段0 | 架构设计/评估方案是否合理 |
| 阶段1 | User Story 是否完整准确 |
| 阶段2 | 类图和 API 是否符合预期 |
| 阶段3 | 测试覆盖是否充分 |
| 阶段4 | 代码实现是否符合要求 |
| 阶段5 | 整体是否满足需求 |

### 反馈处理规则

根据用户反馈类型，决定跳转目标：

| 反馈类型 | 跳转目标 | 需要同步更新的文档 |
|----------|----------|-------------------|
| "需要调整需求" | 阶段1 | User Story |
| "需要调整类图" | 阶段2 | 类图 + OpenAPI |
| "需要调整API" | 阶段2 | OpenAPI + 可能影响类图 |
| "需要调整测试" | 阶段3 | 测试代码 |
| "需要调整后端代码" | 阶段4 | 后端代码 + 可能影响类图 |
| "需要调整前端代码" | 阶段4 | 前端代码 + 可能影响API |
| "需要调整架构" | 阶段0 | 架构文档 |

### 文档存储结构

```
project/
├── docs/
│   ├── architecture/
│   │   ├── index.md          # 架构设计文档
│   │   └── decisions/        # 架构决策记录 (ADR)
│   ├── requirements/
│   │   └── user-stories/
│   │       └── 001-xxx.md
│   ├── design/
│   │   ├── db/
│   │   │   └── models.mmd
│   │   └── api/
│   │       └── openapi.yaml
│   └── tests/
│       ├── backend/
│       └── frontend/
├── backend/
│   └── (Django 项目)
└── frontend/
    └── (Taro 项目)
```

## 初始化流程

此技能支持两种场景：

### 场景A: 新项目（无现有代码）
直接进入正常的开发流程。

### 场景B: 既有项目（有现有代码）
需要先运行逆向工程，生成文档后再进行开发。

## 执行流程

### Step 1: 检测项目状态

1. 检查是否存在 `docs/architecture/index.md`
2. 检查是否存在 `docs/design/db/models.mmd`
3. 检查是否存在 `docs/design/api/openapi.yaml`
4. 检查是否存在 `backend/` 或 `frontend/` 目录

判断结果：
- **新项目**: 无现有文档和代码
- **既有项目但无文档**: 有代码但无文档 → 需要逆向工程
- **既有项目已有文档**: 有文档 → 正常开发流程

### Step 2: 根据项目状态执行

#### 如果是"既有项目但无文档"

询问用户：
```
检测到这是一个既有项目（存在 backend/ 或 frontend/ 目录），
但没有找到相关文档。

是否需要先运行逆向工程，从现有代码生成文档？
- 是: 运行 weapp-reverse-engineering
- 否: 直接开始新功能开发（可能与现有代码集成）
```

如果用户选择"是"，调用 `weapp-reverse-engineering`。

#### 如果是"新项目"或"既有项目已有文档"

继续正常的开发流程。

### Step 2: 阶段0 - 架构设计/评估

使用 Skill 工具调用 `weapp-architecture-review`:
- 如果是首次开发，生成完整的架构设计文档
- 如果已有架构，评估新功能对现有架构的影响

展示结果给用户，等待反馈：
- 如果满意，确认进入下一阶段
- 如果需要调整，调用 `weapp-architecture-review` 继续调整

**获取用户反馈后**，使用 Skill 工具调用 `weapp-workflow-feedback`:
- 分析反馈内容，判断是否需要修改技能定义
- 如需修改，执行技能更新
- 继续工作流

### Step 3: 阶段1 - 需求分析

使用 Skill 工具调用 `weapp-requirements`:
- 输入: 架构文档 + 原始需求
- 输出: User Story 文档

展示 User Story 给用户，等待反馈：
- 如果满意，确认进入下一阶段
- 如果需要调整，调用 `weapp-requirements` 继续调整

**获取用户反馈后**，使用 Skill 工具调用 `weapp-workflow-feedback`:
- 分析反馈内容，判断是否需要修改技能定义
- 如需修改，执行技能更新
- 继续工作流

### Step 4: 阶段2 - 功能设计

并行调用两个技能:
- `weapp-db-design`: 生成 Mermaid 类图
- `weapp-api-design`: 生成 OpenAPI 文档

展示设计结果给用户，等待反馈：
- 如果需要调整类图，调用 `weapp-db-design`
- 如果需要调整 API，调用 `weapp-api-design`
- 如果都满意，确认进入下一阶段

**获取用户反馈后**，使用 Skill 工具调用 `weapp-workflow-feedback`:
- 分析反馈内容，判断是否需要修改技能定义
- 如需修改，执行技能更新
- 继续工作流

### Step 5: 阶段3 - 测试生成

使用 Skill 工具调用 `weapp-test-generation`:
- 输入: OpenAPI + User Story
- 输出: 测试代码

展示测试结果给用户，等待反馈：
- 如果需要调整，调用 `weapp-test-generation`
- 如果满意，确认进入下一阶段

**获取用户反馈后**，使用 Skill 工具调用 `weapp-workflow-feedback`:
- 分析反馈内容，判断是否需要修改技能定义
- 如需修改，执行技能更新
- 继续工作流

### Step 6: 阶段4 - 代码生成

并行调用两个技能:
- `weapp-backend-code`: 生成 Django 后端代码
- `weapp-frontend-code`: 生成 Taro 前端代码

展示代码结果给用户，等待反馈：
- 如果需要调整后端，调用 `weapp-backend-code`
- 如果需要调整前端，调用 `weapp-frontend-code`
- 如果都满意，确认进入下一阶段

**获取用户反馈后**，使用 Skill 工具调用 `weapp-workflow-feedback`:
- 分析反馈内容，判断是否需要修改技能定义
- 如需修改，执行技能更新
- 继续工作流

### Step 7: 阶段5 - 文档同步

使用 Skill 工具调用 `weapp-doc-sync`:
- 输入: 所有产物
- 输出: 同步更新后的文档

展示同步结果给用户，等待最终确认。

**获取用户反馈后**，使用 Skill 工具调用 `weapp-workflow-feedback`:
- 分析反馈内容，判断是否需要修改技能定义
- 如需修改，执行技能更新
- 继续工作流

### Step 8: 完成

- 标记所有 Todo 为完成
- 提示用户可以开始下一个需求

**最终反馈收集**:
使用 Skill 工具调用 `weapp-workflow-feedback`:
- 询问用户对整个工作流的评价和建议
- 收集对工作流本身的反馈
- 如需修改，执行技能更新

## 重要提示

1. **始终等待用户确认**: 不要自动跳到下一阶段
2. **记录每次调整**: 反馈循环中，记录用户要求调整的内容
3. **级联更新**: 调整时考虑对下游文档的影响
4. **保持一致性**: 确保代码、文档、设计保持同步
5. **工作流自我优化**: 每个反馈点后调用 `weapp-workflow-feedback`，分析是否需要修改技能定义，使工作流不断迭代优化

## 子技能列表

需要按需调用的子技能:
- `weapp-reverse-engineering`: 逆向工程（既有项目首次使用）
- `weapp-architecture-review`: 架构设计/评估
- `weapp-requirements`: 需求分析
- `weapp-db-design`: 数据库设计
- `weapp-api-design`: API 设计
- `weapp-test-generation`: 测试生成
- `weapp-backend-code`: 后端代码生成
- `weapp-frontend-code`: 前端代码生成
- `weapp-doc-sync`: 文档同步
- `weapp-workflow-feedback`: 工作流反馈处理（每个反馈点后调用）
