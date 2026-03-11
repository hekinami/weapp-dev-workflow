---
name: weapp-frontend-code
description: 微信小程序前端代码生成技能。根据 OpenAPI 文档和 User Story，生成 Taro 前端代码。
---

# 前端代码生成技能

## Overview

此技能负责：
1. 根据 OpenAPI 文档生成 API 调用层
2. 根据 User Story 生成页面组件
3. 确保代码符合 Taro 和 React 最佳实践

## 使用场景

当 `weapp-fullstack-workflow` 调用此技能时使用。

## 输入

- `OpenAPI 文档`: `docs/design/api/openapi.yaml`
- `User Story`: `docs/requirements/user-stories/`
- `架构文档`: `docs/architecture/index.md`

## 输出

- API 服务层代码: `frontend/src/services/`
- 页面组件代码: `frontend/src/pages/`
- 类型定义代码: `frontend/src/types/`

## API 服务层模板 (Taro)

```typescript
// services/api.ts
import Taro from '@tarojs/taro';
import { BASE_URL } from '@/config';

interface RequestOptions {
  url: string;
  method?: 'GET' | 'POST' | 'PUT' | 'PATCH' | 'DELETE';
  data?: Record<string, unknown>;
  headers?: Record<string, string>;
}

class ApiService {
  private baseUrl: string;
  private token: string = '';

  constructor(baseUrl: string) {
    this.baseUrl = baseUrl;
  }

  setToken(token: string) {
    this.token = token;
  }

  private async request<T>(options: RequestOptions): Promise<T> {
    const { url, method = 'GET', data, headers = {} } = options;
    
    const requestHeaders: Record<string, string> = {
      'Content-Type': 'application/json',
      ...headers,
    };

    if (this.token) {
      requestHeaders['Authorization'] = `Bearer ${this.token}`;
    }

    try {
      const response = await Taro.request({
        url: `${this.baseUrl}${url}`,
        method,
        data,
        header: requestHeaders,
      });

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return response.data as T;
      }

      throw new Error(response.data?.message || '请求失败');
    } catch (error) {
      console.error('API Error:', error);
      throw error;
    }
  }

  async get<T>(url: string, params?: Record<string, unknown>): Promise<T> {
    const queryString = params 
      ? '?' + new URLSearchParams(params as Record<string, string>).toString()
      : '';
    return this.request<T>({ url: url + queryString, method: 'GET' });
  }

  async post<T>(url: string, data?: Record<string, unknown>): Promise<T> {
    return this.request<T>({ url, method: 'POST', data });
  }

  async put<T>(url: string, data?: Record<string, unknown>): Promise<T> {
    return this.request<T>({ url, method: 'PUT', data });
  }

  async patch<T>(url: string, data?: Record<string, unknown>): Promise<T> {
    return this.request<T>({ url, method: 'PATCH', data });
  }

  async delete<T>(url: string): Promise<T> {
    return this.request<T>({ url, method: 'DELETE' });
  }
}

export const api = new ApiService(BASE_URL);
export default api;
```

## 用户 API 服务模板

```typescript
// services/user.ts
import api from './api';

export interface User {
  id: number;
  username: string;
  email: string;
  bio?: string;
  avatar?: string;
  created_at: string;
  updated_at: string;
}

export interface LoginParams {
  username: string;
  password: string;
}

export interface LoginResponse {
  access: string;
  user: User;
}

export const userApi = {
  login: (data: LoginParams) => 
    api.post<LoginResponse>('/auth/login/', data),
  
  logout: () => 
    api.post('/auth/logout/'),
  
  getCurrentUser: () => 
    api.get<User>('/users/me/'),
  
  updateCurrentUser: (data: Partial<User>) => 
    api.patch<User>('/users/update_me/', data),
  
  register: (data: { 
    username: string; 
    email: string; 
    password: string; 
  }) => api.post<User>('/users/', data),
};
```

## 页面组件模板 (Taro)

```typescript
// pages/user/profile/index.tsx
import { useState, useEffect } from 'react';
import { View, Text, Image, Button } from '@tarojs/components';
import { useStore } from '@/store';
import { userApi, User } from '@/services/user';
import './index.less';

export default function UserProfile() {
  const { user, setUser } = useStore();
  const [loading, setLoading] = useState(false);
  const [editing, setEditing] = useState(false);
  const [formData, setFormData] = useState<Partial<User>>({});

  useEffect(() => {
    loadUserProfile();
  }, []);

  const loadUserProfile = async () => {
    try {
      setLoading(true);
      const userData = await userApi.getCurrentUser();
      setUser(userData);
      setFormData(userData);
    } catch (error) {
      console.error('Failed to load profile:', error);
    } finally {
      setLoading(false);
    }
  };

  const handleSubmit = async () => {
    try {
      setLoading(true);
      const updatedUser = await userApi.updateCurrentUser(formData);
      setUser(updatedUser);
      setEditing(false);
      Taro.showToast({ title: '保存成功', icon: 'success' });
    } catch (error) {
      Taro.showToast({ title: '保存失败', icon: 'error' });
    } finally {
      setLoading(false);
    }
  };

  if (loading && !user) {
    return <View className="loading">加载中...</View>;
  }

  return (
    <View className="user-profile">
      <View className="profile-header">
        <Image 
          className="avatar" 
          src={user?.avatar || '/assets/default-avatar.png'} 
        />
        <Text className="username">{user?.username}</Text>
      </View>

      <View className="profile-form">
        <View className="form-item">
          <Text className="label">邮箱</Text>
          <Text>{user?.email}</Text>
        </View>

        <View className="form-item">
          <Text className="label">个人简介</Text>
          {editing ? (
            <Input
              value={formData.bio || ''}
              onInput={(e) => setFormData({ ...formData, bio: e.detail.value })}
              placeholder="请输入个人简介"
            />
          ) : (
            <Text>{user?.bio || '暂无简介'}</Text>
          )}
        </View>
      </View>

      <View className="action-buttons">
        {editing ? (
          <>
            <Button onClick={() => setEditing(false)}>取消</Button>
            <Button type="primary" onClick={handleSubmit} loading={loading}>
              保存
            </Button>
          </>
        ) : (
          <Button type="primary" onClick={() => setEditing(true)}>
            编辑资料
          </Button>
        )}
      </View>
    </View>
  );
}
```

## 执行流程

### Step 1: 分析输入

1. 解析 OpenAPI 文档获取 API 端点
2. 理解 User Story 的功能需求

### Step 2: 生成 API 服务层

生成 API 调用代码：
1. 创建基础 API 服务类
2. 为每个资源生成 API 方法
3. 处理认证 Token

### Step 3: 生成类型定义

根据 OpenAPI Schema 生成 TypeScript 类型。

### Step 4: 生成页面组件

根据 User Story 生成页面代码：
1. 页面布局
2. 状态管理
3. API 调用
4. 用户交互

### Step 5: 代码质量检查

- 遵循 React/Taro 最佳实践
- 使用 Hooks 管理状态
- 错误处理

## 重要提示

1. **类型安全**: 使用 TypeScript 定义完整的类型
2. **状态管理**: 使用 useStore 或 Context 管理全局状态
3. **错误处理**: 每个 API 调用都应该有错误处理
4. **加载状态**: 显示适当的加载指示器
5. **用户反馈**: 使用 Toast 显示操作结果
6. **保持简洁**: 组件应该保持简洁，复杂逻辑抽取到 Hooks
