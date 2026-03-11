---
name: weapp-backend-code
description: 微信小程序后端代码生成技能。根据 Mermaid 类图、OpenAPI 文档和 User Story，生成 Django 后端代码。
---

# 后端代码生成技能

## Overview

此技能负责：
1. 根据 Mermaid 类图生成 Django Model
2. 根据 OpenAPI 文档生成 Django REST Framework API
3. 确保代码符合 Django 最佳实践

## 使用场景

当 `weapp-fullstack-workflow` 调用此技能时使用。

## 输入

- `Mermaid 类图`: `docs/design/db/models.mmd`
- `OpenAPI 文档`: `docs/design/api/openapi.yaml`
- `User Story`: `docs/requirements/user-stories/`
- `架构文档`: `docs/architecture/index.md`

## 输出

- Django Model 代码: `backend/users/models.py`
- Django Serializer 代码: `backend/users/serializers.py`
- Django ViewSet 代码: `backend/users/views.py`
- Django URL 配置: `backend/users/urls.py`

## Django Model 模板

```python
# models.py
from django.db import models
from django.contrib.auth.models import AbstractUser


class User(AbstractUser):
    """用户模型"""
    bio = models.TextField(blank=True, default='')
    avatar = models.ImageField(upload_to='avatars/', blank=True, null=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'users'
        verbose_name = '用户'
        verbose_name_plural = '用户'

    def __str__(self):
        return self.username
```

## Django Serializer 模板

```python
# serializers.py
from rest_framework import serializers
from .models import User


class UserSerializer(serializers.ModelSerializer):
    """用户序列化器"""
    
    class Meta:
        model = User
        fields = ['id', 'username', 'email', 'bio', 'avatar', 'created_at', 'updated_at']
        read_only_fields = ['id', 'created_at', 'updated_at']


class UserCreateSerializer(serializers.ModelSerializer):
    """用户创建序列化器"""
    password = serializers.CharField(write_only=True, min_length=8)
    password_confirm = serializers.CharField(write_only=True)
    
    class Meta:
        model = User
        fields = ['username', 'email', 'password', 'password_confirm', 'bio']
    
    def validate(self, data):
        if data['password'] != data['password_confirm']:
            raise serializers.ValidationError('密码不匹配')
        return data
    
    def create(self, validated_data):
        validated_data.pop('password_confirm')
        user = User.objects.create_user(**validated_data)
        return user
```

## Django ViewSet 模板

```python
# views.py
from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from .models import User
from .serializers import UserSerializer, UserCreateSerializer


class UserViewSet(viewsets.ModelViewSet):
    """用户视图集"""
    queryset = User.objects.all()
    serializer_class = UserSerializer
    permission_classes = [IsAuthenticated]
    
    def get_serializer_class(self):
        if self.action == 'create':
            return UserCreateSerializer
        return UserSerializer
    
    @action(detail=False, methods=['get'])
    def me(self, request):
        """获取当前用户信息"""
        serializer = self.get_serializer(request.user)
        return Response(serializer.data)
    
    @action(detail=False, methods=['patch'], permission_classes=[IsAuthenticated])
    def update_me(self, request):
        """更新当前用户信息"""
        serializer = self.get_serializer(request.user, data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        serializer.save()
        return Response(serializer.data)
```

## Django URL 配置模板

```python
# urls.py
from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import UserViewSet

router = DefaultRouter()
router.register(r'users', UserViewSet, basename='user')

urlpatterns = [
    path('', include(router.urls)),
]
```

## 执行流程

### Step 1: 分析输入

1. 解析 Mermaid 类图获取数据模型
2. 解析 OpenAPI 文档获取 API 端点
3. 理解 User Story 的功能需求

### Step 2: 生成 Model 代码

根据类图生成 Django Model：
1. 每个实体对应一个 Model
2. 字段类型从需求映射到 Django 字段
3. 添加时间戳字段
4. 设置合理的 Meta 选项

### Step 3: 生成 Serializer 代码

根据 API Schema 生成 Serializer：
1. 每个 Model 对应一个 Serializer
2. 处理字段验证
3. 处理嵌套关系

### Step 4: 生成 ViewSet 代码

根据 API 端点生成 ViewSet：
1. 使用 ModelViewSet 处理 CRUD
2. 添加自定义 Action
3. 设置权限类

### Step 5: 生成 URL 配置

生成 URL 路由配置。

### Step 6: 代码质量检查

- 遵循 PEP 8
- 遵循 Django 最佳实践
- 检查安全漏洞

## 重要提示

1. **使用 ModelViewSet**: 推荐使用 DRF 的 ModelViewSet 处理标准 CRUD
2. **保持简洁**: View 中应该保持业务逻辑简洁，复杂逻辑放入 Service
3. **权限控制**: 使用合适的权限类保护 API
4. **验证**: 在 Serializer 中进行数据验证
5. **软删除**: 推荐使用 is_deleted 字段实现软删除
6. **代码组织**: 按照 Django 最佳实践组织代码结构
