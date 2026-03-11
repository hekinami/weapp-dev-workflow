---
name: weapp-test-generation
description: 微信小程序项目测试代码生成技能。根据 User Story 和 OpenAPI 文档，生成后端 Django 测试和前端 Taro 测试代码。
---

# 测试代码生成技能

## Overview

此技能负责：
1. 根据 User Story 和 OpenAPI 生成后端测试代码
2. 根据 User Story 和 OpenAPI 生成前端测试代码
3. 确保测试覆盖所有功能需求

## 使用场景

当 `weapp-fullstack-workflow` 调用此技能时使用。

## 输入

- `User Story 文档`: `docs/requirements/user-stories/`
- `OpenAPI 文档`: `docs/design/api/openapi.yaml`
- `后端项目目录`: `backend/`
- `前端项目目录`: `frontend/`

## 输出

- 后端测试: `backend/tests/`
- 前端测试: `frontend/tests/`

## 后端测试模板 (Django)

```python
# backend/tests/test_users.py
import pytest
from django.urls import reverse
from rest_framework.test import APIClient
from rest_framework import status
from myapp.models import User

@pytest.fixture
def api_client():
    return APIClient()

@pytest.fixture
def user(db):
    return User.objects.create_user(
        username='testuser',
        email='test@example.com',
        password='testpass123'
)

@pytest.fixture
def authenticated_client(api_client, user):
    api_client.force_authenticate(user=user)
    return api_client

class TestUserAPI:
    """用户 API 测试"""
    
    def test_get_current_user(self, authenticated_client):
        """测试获取当前用户信息"""
        url = reverse('user-me')
        response = authenticated_client.get(url)
        
        assert response.status_code == status.HTTP_200_OK
        assert response.data['username'] == 'testuser'
    
    def test_update_profile(self, authenticated_client):
        """测试更新用户资料"""
        url = reverse('user-me')
        data = {'bio': 'Hello world'}
        response = authenticated_client.patch(url, data)
        
        assert response.status_code == status.HTTP_200_OK
        assert response.data['bio'] == 'Hello world'
```

## 前端测试模板 (Taro + Jest)

```typescript
// frontend/tests/user.test.ts
import { render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { UserProfile } from '@/pages/user/profile';

describe('UserProfile', () => {
  const mockUser = {
    id: 1,
    username: 'testuser',
    email: 'test@example.com',
    bio: '',
  };

  beforeEach(() => {
    jest.clearAllMocks();
  });

  it('should display user information', async () => {
    render(<UserProfile user={mockUser} />);
    
    expect(screen.getByText('testuser')).toBeInTheDocument();
    expect(screen.getByText('test@example.com')).toBeInTheDocument();
  });

  it('should update user bio', async () => {
    const onUpdate = jest.fn();
    render(<UserProfile user={mockUser} onUpdate={onUpdate} />);
    
    const bioInput = screen.getByLabelText('Bio');
    await userEvent.type(bioInput, 'Hello world');
    
    const submitButton = screen.getByRole('button', { name: 'Save' });
    await userEvent.click(submitButton);
    
    await waitFor(() => {
      expect(onUpdate).toHaveBeenCalledWith({ bio: 'Hello world' });
    });
  });
});
```

## 执行流程

### Step 1: 分析测试需求

从 User Story 中提取测试需求：
1. 每个功能的测试场景
2. 正常流程和异常流程
3. 边界条件

### Step 2: 生成后端测试

根据 OpenAPI 文档：
1. 为每个 API 端点生成测试
2. 覆盖所有 HTTP 方法
3. 测试正常情况和错误情况

### Step 3: 生成前端测试

根据 User Story 和 OpenAPI：
1. 为每个页面组件生成测试
2. 测试用户交互流程
3. 测试 API 调用

### Step 4: 保存测试文件

- 后端测试: `backend/tests/`
- 前端测试: `frontend/tests/`

## 测试覆盖要点

### 后端测试
- [ ] API 端点存在
- [ ] 认证/权限验证
- [ ] 请求参数验证
- [ ] 正常响应
- [ ] 错误响应
- [ ] 边界条件
- [ ] 数据库操作

### 前端测试
- [ ] 组件渲染
- [ ] 用户交互
- [ ] API 调用
- [ ] 状态管理
- [ ] 错误处理
- [ ] 加载状态

## 重要提示

1. **测试隔离**: 每个测试应该独立，不依赖其他测试
2. **清晰命名**: 测试函数名应该描述测试场景
3. **覆盖率**: 确保覆盖所有 User Story 的验收标准
4. **可维护**: 测试代码也应该保持良好的代码质量
5. **与代码同步**: 当 API 或功能变更时，测试也要相应更新
