# 康复陪伴助手 - 技术规格文档

## 一、项目概述

### 1.1 产品信息
- **产品名称**：康复陪伴助手
- **产品类型**：跨平台健康管理与康复指导应用
- **目标用户**：术后康复患者、慢病患者、老年康复群体及其家属

### 1.2 技术架构
```
┌─────────────────────────────────────────────────────────┐
│                    Flutter 跨平台前端                     │
│         (App / Web / 微信小程序 - 共用核心代码)              │
└─────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────┐
│                   Golang RESTful API                     │
│                    (统一后端服务)                          │
└─────────────────────────────────────────────────────────┘
                            │
              ┌─────────────┴─────────────┐
              ▼                           ▼
      ┌─────────────┐             ┌─────────────┐
      │    MySQL    │             │    Redis    │
      │  (主数据库)  │             │   (缓存)    │
      └─────────────┘             └─────────────┘
```

### 1.3 三端部署架构
- **Flutter App**：Android/iOS 原生应用
- **Flutter Web**：响应式网页应用
- **微信小程序**：微信内嵌轻量应用
- **后端服务**：腾讯云服务器 (Golang)

---

## 二、数据库设计

### 2.1 用户相关表

#### users (用户表)
| 字段名 | 类型 | 说明 |
|--------|------|------|
| id | BIGINT | 主键 |
| phone | VARCHAR(20) | 手机号 |
| password_hash | VARCHAR(255) | 密码哈希(预留) |
| nickname | VARCHAR(50) | 昵称 |
| avatar_url | VARCHAR(255) | 头像URL |
| mode | TINYINT | 0=标准版, 1=长辈模式 |
| created_at | DATETIME | 创建时间 |
| updated_at | DATETIME | 更新时间 |

#### sms_codes (短信验证码表)
| 字段名 | 类型 | 说明 |
|--------|------|------|
| id | BIGINT | 主键 |
| phone | VARCHAR(20) | 手机号 |
| code | VARCHAR(10) | 验证码 |
| expired_at | DATETIME | 过期时间 |
| created_at | DATETIME | 创建时间 |

#### family_bindings (亲友绑定表)
| 字段名 | 类型 | 说明 |
|--------|------|------|
| id | BIGINT | 主键 |
| user_id | BIGINT | 用户ID |
| family_id | BIGINT | 家人用户ID |
| relation | VARCHAR(20) | 关系(父母/子女/配偶等) |
| created_at | DATETIME | 创建时间 |

### 2.2 医嘱相关表

#### medical_records (医嘱记录表)
| 字段名 | 类型 | 说明 |
|--------|------|------|
| id | BIGINT | 主键 |
| user_id | BIGINT | 用户ID |
| record_type | TINYINT | 1=图片, 2=PDF, 3=语音 |
| file_url | VARCHAR(500) | 文件URL |
| original_text | TEXT | 原始文本 |
| parsed_result | JSON | AI解析结果 |
|康复_cycle | INT | 康复周期(天) |
| parsed_at | DATETIME | 解析时间 |
| created_at | DATETIME | 创建时间 |

#### parsed_advice (解析后的医嘱详情表)
| 字段名 | 类型 | 说明 |
|--------|------|------|
| id | BIGINT | 主键 |
| record_id | BIGINT | 医嘱记录ID |
| advice_type | VARCHAR(20) | diet/exercise/medication/recheck |
| content | TEXT | 具体内容 |
| priority | INT | 优先级 1=高 2=中 3=低 |
| created_at | DATETIME | 创建时间 |

### 2.3 用药相关表

#### medications (药品表)
| 字段名 | 类型 | 说明 |
|--------|------|------|
| id | BIGINT | 主键 |
| user_id | BIGINT | 用户ID |
| name | VARCHAR(100) | 药品名称 |
| dosage | VARCHAR(50) | 剂量 |
| usage_type | TINYINT | 1=口服, 2=滴耳, 3=外用 |
| frequency | VARCHAR(100) | 服用频率 |
| reminder_times | JSON | 提醒时间列表 |
| video_url | VARCHAR(500) | 教学视频URL(外用药) |
| start_date | DATE | 开始日期 |
| end_date | DATE | 结束日期 |
| created_at | DATETIME | 创建时间 |
| updated_at | DATETIME | 更新时间 |

#### medication_logs (用药记录表)
| 字段名 | 类型 | 说明 |
|--------|------|------|
| id | BIGINT | 主键 |
| medication_id | BIGINT | 药品ID |
| user_id | BIGINT | 用户ID |
| taken_at | DATETIME | 实际服用时间 |
| status | TINYINT | 0=未服用, 1=已服用, 2=跳过 |
| created_at | DATETIME | 创建时间 |

### 2.4 任务相关表

#### daily_tasks (每日任务表)
| 字段名 | 类型 | 说明 |
|--------|------|------|
| id | BIGINT | 主键 |
| user_id | BIGINT | 用户ID |
| title | VARCHAR(200) | 任务标题 |
| description | TEXT | 任务描述 |
| deadline | DATETIME | 截止时间 |
| status | TINYINT | 0=待完成, 1=已完成 |
| completed_at | DATETIME | 完成时间 |
| created_at | DATETIME | 创建时间 |
| updated_at | DATETIME | 更新时间 |

### 2.5 进度相关表

#### rehabilitation_progress (康复进度表)
| 字段名 | 类型 | 说明 |
|--------|------|------|
| id | BIGINT | 主键 |
| user_id | BIGINT | 用户ID |
| total_days | INT | 总康复天数 |
| completed_days | INT | 已完成天数 |
| progress_percentage | DECIMAL(5,2) | 完成百分比 |
| current_phase | VARCHAR(50) | 当前阶段 |
| updated_at | DATETIME | 更新时间 |

---

## 三、后端 API 设计

### 3.1 认证模块

#### POST /api/v1/auth/send_sms
发送短信验证码
```json
Request: { "phone": "13800138000" }
Response: { "code": 0, "message": "发送成功", "data": { "expired_at": "2024-01-01T10:00:00Z" } }
```

#### POST /api/v1/auth/login
手机号验证码登录
```json
Request: { "phone": "13800138000", "code": "123456" }
Response: { "code": 0, "message": "登录成功", "data": { "token": "xxx", "user": {...} } }
```

#### POST /api/v1/auth/logout
退出登录
```json
Response: { "code": 0, "message": "退出成功" }
```

### 3.2 用户模块

#### GET /api/v1/user/profile
获取用户资料
```json
Response: { "code": 0, "data": { "id": 1, "phone": "13800138000", "nickname": "张三", "mode": 0, ... } }
```

#### PUT /api/v1/user/profile
更新用户资料
```json
Request: { "nickname": "张三", "avatar_url": "https://..." }
Response: { "code": 0, "message": "更新成功" }
```

#### PUT /api/v1/user/mode
切换模式
```json
Request: { "mode": 1 }
Response: { "code": 0, "message": "切换成功" }
```

### 3.3 医嘱解析模块

#### POST /api/v1/medical/upload
上传医嘱(图片/PDF)
```json
Request: multipart/form-data { "file": File, "type": "image/pdf" }
Response: { "code": 0, "data": { "record_id": 1, "file_url": "https://..." } }
```

#### POST /api/v1/medical/voice
语音录入医嘱
```json
Request: multipart/form-data { "audio": File }
Response: { "code": 0, "data": { "record_id": 1, "text": "转写文字..." } }
```

#### POST /api/v1/medical/parse/{id}
解析医嘱(触发AI分析)
```json
Response: { "code": 0, "data": { "record_id": 1, "parsed_result": {...}, "status": "completed" } }
```

#### GET /api/v1/medical/records
获取医嘱记录列表
```json
Response: { "code": 0, "data": { "list": [...], "total": 100, "page": 1, "page_size": 20 } }
```

#### GET /api/v1/medical/records/{id}
获取医嘱详情
```json
Response: { "code": 0, "data": { "id": 1, "parsed_result": {...}, "advice_list": [...] } }
```

### 3.4 用药管理模块

#### GET /api/v1/medications
获取用药列表
```json
Response: { "code": 0, "data": { "list": [{ "id": 1, "name": "阿司匹林", ... }] } }
```

#### POST /api/v1/medications
添加药品
```json
Request: { "name": "阿司匹林", "dosage": "100mg", "usage_type": 1, "frequency": "每日一次", "reminder_times": ["08:00", "20:00"] }
Response: { "code": 0, "message": "添加成功", "data": { "id": 1 } }
```

#### PUT /api/v1/medications/{id}
更新药品信息
```json
Request: { "name": "阿司匹林", "dosage": "100mg" }
Response: { "code": 0, "message": "更新成功" }
```

#### DELETE /api/v1/medications/{id}
删除药品
```json
Response: { "code": 0, "message": "删除成功" }
```

#### POST /api/v1/medications/{id}/take
标记已服用
```json
Response: { "code": 0, "message": "记录成功" }
```

#### GET /api/v1/medications/today
获取今日用药计划
```json
Response: { "code": 0, "data": { "list": [...], "completed_count": 3, "total_count": 5 } }
```

### 3.5 每日任务模块

#### GET /api/v1/tasks
获取任务列表
```json
Response: { "code": 0, "data": { "list": [...], "total": 20 } }
```

#### POST /api/v1/tasks
创建任务
```json
Request: { "title": "做康复体操", "description": "每天上午10点", "deadline": "2024-01-01T10:00:00Z" }
Response: { "code": 0, "message": "创建成功", "data": { "id": 1 } }
```

#### PUT /api/v1/tasks/{id}
更新任务
```json
Request: { "title": "做康复体操", "status": 1 }
Response: { "code": 0, "message": "更新成功" }
```

#### DELETE /api/v1/tasks/{id}
删除任务
```json
Response: { "code": 0, "message": "删除成功" }
```

#### PUT /api/v1/tasks/{id}/complete
完成任务
```json
Response: { "code": 0, "message": "任务已完成" }
```

### 3.6 康复进度模块

#### GET /api/v1/progress
获取康复进度
```json
Response: { "code": 0, "data": { "total_days": 30, "completed_days": 15, "percentage": 50.00, "current_phase": "第二阶段" } }
```

#### PUT /api/v1/progress
更新康复进度
```json
Request: { "completed_days": 16 }
Response: { "code": 0, "message": "更新成功" }
```

### 3.7 亲友管理模块

#### GET /api/v1/family
获取亲友列表
```json
Response: { "code": 0, "data": { "list": [{ "id": 1, "family_id": 2, "relation": "父母", "family_user": {...} }] } }
```

#### POST /api/v1/family
添加亲友
```json
Request: { "phone": "13800138001", "relation": "父母" }
Response: { "code": 0, "message": "绑定成功" }
```

#### DELETE /api/v1/family/{id}
解除绑定
```json
Response: { "code": 0, "message": "解除成功" }
```

### 3.8 数据备份模块

#### GET /api/v1/backup
获取备份信息
```json
Response: { "code": 0, "data": { "last_backup_at": "2024-01-01T00:00:00Z", "status": "completed" } }
```

#### POST /api/v1/backup
手动备份
```json
Response: { "code": 0, "message": "备份已启动" }
```

---

## 四、前端页面结构

### 4.1 页面清单

```
lib/
├── main.dart
├── app.dart
├── config/
│   ├── theme.dart
│   ├── routes.dart
│   └── constants.dart
├── models/
│   ├── user.dart
│   ├── medication.dart
│   ├── task.dart
│   ├── medical_record.dart
│   └── progress.dart
├── services/
│   ├── api_service.dart
│   ├── auth_service.dart
│   ├── medication_service.dart
│   ├── task_service.dart
│   └── storage_service.dart
├── providers/
│   ├── user_provider.dart
│   ├── medication_provider.dart
│   ├── task_provider.dart
│   └── mode_provider.dart
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── sms_verify_screen.dart
│   ├── home/
│   │   ├── home_screen.dart
│   │   ├── progress_card.dart
│   │   ├── today_focus_card.dart
│   │   ├── task_list_card.dart
│   │   └── medication_card.dart
│   ├── medical/
│   │   ├── upload_screen.dart
│   │   ├── voice_record_screen.dart
│   │   ├── medical_detail_screen.dart
│   │   └── medical_list_screen.dart
│   ├── medication/
│   │   ├── medication_list_screen.dart
│   │   ├── add_medication_screen.dart
│   │   └── medication_detail_screen.dart
│   ├── task/
│   │   ├── task_list_screen.dart
│   │   └── add_task_screen.dart
│   ├── family/
│   │   ├── family_list_screen.dart
│   │   └── add_family_screen.dart
│   └── profile/
│       ├── profile_screen.dart
│       ├── settings_screen.dart
│       ├── history_screen.dart
│       └── mode_switch_screen.dart
└── widgets/
    ├── common/
    │   ├── loading.dart
    │   ├── empty.dart
    │   └── error.dart
    ├── cards/
    │   ├── medication_card.dart
    │   ├── task_card.dart
    │   └── progress_card.dart
    └── dialogs/
        ├── confirm_dialog.dart
        └── medication_reminder_dialog.dart
```

### 4.2 页面路由

| 路径 | 页面 | 说明 |
|------|------|------|
| / | 首页 | 进度、任务、用药概览 |
| /login | 登录页 | 手机号输入 |
| /sms | 验证码页 | 短信验证 |
| /medical/upload | 上传医嘱 | 图片/PDF上传 |
| /medical/voice | 语音录入 | 语音录制 |
| /medical/list | 医嘱列表 | 历史医嘱 |
| /medical/:id | 医嘱详情 | 解析结果展示 |
| /medication | 用药列表 | 全部药品 |
| /medication/add | 添加药品 | 新增药品 |
| /task | 任务列表 | 每日任务 |
| /task/add | 添加任务 | 新增任务 |
| /family | 亲友列表 | 家人管理 |
| /profile | 个人中心 | 账号管理 |

---

## 五、双模式 UI 差异

### 5.1 标准版
- 字体大小：14-16sp
- 卡片间距：12-16dp
- 按钮高度：48dp
- 完整功能菜单
- 多参数手动编辑

### 5.2 长辈模式
- 字体大小：20-24sp
- 卡片间距：20-24dp
- 按钮高度：64dp
- 高对比度配色 (#000000 / #FFFFFF)
- 简化菜单(仅核心功能)
- 大按钮交互
- 全局语音播报支持
- 一键完成/一键查看

---

## 六、实现阶段规划

### 阶段一：基础框架搭建
- [ ] Go后端项目结构搭建
- [ ] Flutter项目初始化
- [ ] 登录模块(发验证码+验证登录)
- [ ] 双模式框架基础

### 阶段二：核心功能实现
- [ ] 首页布局(进度条、任务、用药卡片)
- [ ] 每日任务CRUD
- [ ] 用药管理CRUD
- [ ] 医嘱上传(图片/PDF)
- [ ] 医嘱解析(模拟AI解析)

### 阶段三：扩展功能
- [ ] 语音录入医嘱
- [ ] 亲友绑定
- [ ] 历史记录
- [ ] 数据备份

### 阶段四：长辈模式优化
- [ ] 大字体适配
- [ ] 语音播报
- [ ] 简化交互

### 阶段五：部署上线
- [ ] 腾讯云部署脚本
- [ ] Flutter打包配置

---

## 七、项目约束

1. **数据安全**：密码哈希存储，敏感数据加密
2. **无付费功能**：纯免费工具类软件
3. **无广告**：界面简洁，无广告元素
4. **代码规范**：分层清晰，注释完整
