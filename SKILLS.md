# 技能清单

本文档列出所有可用的技能及其用途。

## 技能总览

| # | 技能名称 | 类型 | 描述 |
|---|----------|------|------|
| 1 | weapp-fullstack-workflow | 主技能 | 工作流主入口，自动编排各阶段 |
| 2 | weapp-workflow-feedback | 子技能 | 反馈处理，技能自我优化 |
| 3 | weapp-reverse-engineering | 子技能 | 逆向工程，从现有代码生成文档 |
| 4 | weapp-architecture-review | 子技能 | 架构设计/评估 |
| 5 | weapp-requirements | 子技能 | 需求分析，生成 User Story |
| 6 | weapp-db-design | 子技能 | 数据库建模，生成 Mermaid 类图 |
| 7 | weapp-api-design | 子技能 | API 设计，生成 OpenAPI 文档 |
| 8 | weapp-test-generation | 子技能 | 测试代码生成 |
| 9 | weapp-backend-code | 子技能 | Django 后端代码生成 |
| 10 | weapp-frontend-code | 子技能 | Taro 前端代码生成 |
| 11 | weapp-doc-sync | 子技能 | 文档同步，确保一致性 |

## 技能关系

```
weapp-fullstack-workflow (主)
    │
    ├── weapp-reverse-engineering (首次既有项目)
    ├── weapp-architecture-review
    ├── weapp-requirements
    ├── weapp-db-design
    ├── weapp-api-design
    ├── weapp-test-generation
    ├── weapp-backend-code
    ├── weapp-frontend-code
    ├── weapp-doc-sync
    │
    └── weapp-workflow-feedback (每个反馈点后调用)
```

## 技能详细说明

### 1. weapp-fullstack-workflow

**类型**: 主技能  
**描述**: 微信小程序全栈开发工作流主入口  
**职责**: 
- 检测项目状态（新项目/既有项目）
- 自动编排各阶段的执行顺序
- 管理用户反馈和阶段回溯
- 调用 weapp-workflow-feedback 优化技能

**使用方式**:
```
使用 Skill 工具调用 weapp-fullstack-workflow
```

---

### 2. weapp-workflow-feedback

**类型**: 子技能  
**描述**: 工作流反馈处理技能  
**职责**:
- 分析用户反馈内容
- 判断是否需要修改技能定义
- 执行技能更新
- 返回处理结果报告

**反馈类型处理**:

| 反馈类型 | 处理方式 |
|----------|----------|
| 输出路径问题 | 修改对应技能的输出章节 |
| 模板内容问题 | 修改对应技能的模板章节 |
| 流程顺序问题 | 修改主技能执行流程 |
| 遗漏功能 | 创建新技能 |
| 其他建议 | 记录到技能备注 |

---

### 3. weapp-reverse-engineering

**类型**: 子技能  
**描述**: 逆向工程技能  
**职责**:
- 分析现有 Django 代码 → 生成 Mermaid 类图
- 分析现有 DRF API → 生成 OpenAPI 文档
- 分析项目结构 → 生成架构文档

**使用场景**: 既有项目首次使用，需要补充文档时

---

### 4. weapp-architecture-review

**类型**: 子技能  
**描述**: 架构设计/评估技能  
**职责**:
- 首次开发: 生成完整架构设计文档
- 后续需求: 评估对现有架构的影响

**输出**: `docs/architecture/index.md`

---

### 5. weapp-requirements

**类型**: 子技能  
**描述**: 需求分析技能  
**职责**:
- 与用户讨论需求细节
- 生成结构化 User Story 文档

**输出**: `docs/requirements/user-stories/XXX.md`

---

### 6. weapp-db-design

**类型**: 子技能  
**描述**: 数据库设计技能  
**职责**:
- 分析 User Story 数据需求
- 设计 Django Model
- 生成 Mermaid ER Diagram

**输出**: `docs/design/db/models.mmd`

---

### 7. weapp-api-design

**类型**: 子技能  
**描述**: API 设计技能  
**职责**:
- 分析 User Story 接口需求
- 设计 RESTful API
- 生成 OpenAPI 3.0 文档

**输出**: `docs/design/api/openapi.yaml`

---

### 8. weapp-test-generation

**类型**: 子技能  
**描述**: 测试代码生成技能  
**职责**:
- 生成 Django 后端测试
- 生成 Taro 前端测试
- 确保覆盖所有 User Story 验收标准

**输出**: 
- `backend/tests/`
- `frontend/tests/`

---

### 9. weapp-backend-code

**类型**: 子技能  
**描述**: 后端代码生成技能  
**职责**:
- 根据类图生成 Django Model
- 根据 OpenAPI 生成 DRF Serializer/ViewSet
- 生成 URL 配置

**输出**:
- `backend/{app}/models.py`
- `backend/{app}/serializers.py`
- `backend/{app}/views.py`
- `backend/{app}/urls.py`

---

### 10. weapp-frontend-code

**类型**: 子技能  
**描述**: 前端代码生成技能  
**职责**:
- 生成 API 服务层代码
- 生成页面组件代码
- 生成类型定义

**输出**:
- `frontend/src/services/`
- `frontend/src/pages/`
- `frontend/src/types/`

---

### 11. weapp-doc-sync

**类型**: 子技能  
**描述**: 文档同步技能  
**职责**:
- 检查所有文档一致性
- 同步更新相关文档
- 生成同步报告

---

## 安装方式

### 全局安装

```bash
~/.weapp-workflow/install.sh --global
```

安装到: `~/.config/opencode/skills/`

### 项目本地安装

```bash
~/.weapp-workflow/install.sh --local /path/to/project
```

安装到: `{project}/.opencode/skills/`

### 优先级

项目本地 > 全局
