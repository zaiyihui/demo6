# 康复陪伴助手 - 功能架构文档

## 一、功能模块总览

```
康复陪伴助手
├── 首页 (Home)
│   ├── 6大核心功能入口
│   ├── 康复进度概览
│   └── 今日用药提醒
├── 用药管理 (Medication)
│   ├── 用药列表
│   ├── 添加用药
│   └── 用药提醒
└── 我的 (Profile)
    ├── 个人信息
    ├── 家人管理
    └── 系统设置
```

## 二、核心功能模块

### 1. 康复计划模块
**入口**: 首页 → 康复计划
**功能**:
- 手术记录管理（添加/编辑/删除）
- 康复进度记录
- 个性化康复计划生成
- 康复时间线展示

**相关文件**:
- `lib/screens/health/health_management_screen.dart`
- `lib/models/surgery.dart`
- `lib/models/recovery.dart`
- `lib/providers/surgery_provider.dart`
- `lib/providers/recovery_provider.dart`

### 2. 禁忌查询模块
**入口**: 首页 → 禁忌查询
**功能**:
- 饮食禁忌查询
- 运动禁忌查询
- 用药禁忌查询
- 生活注意事项

**相关文件**:
- `lib/screens/home/home_screen.dart` (_TabooInfoSheet)

### 3. 并发症自查模块
**入口**: 首页 → 并发症自查
**功能**:
- 症状选择（按严重程度分类）
- 自查结果分析
- 就医建议

**相关文件**:
- `lib/screens/home/home_screen.dart` (ComplicationCheckScreen)

### 4. 用药提醒模块
**入口**: 首页 → 用药提醒 / 底部导航 → 用药
**功能**:
- 今日用药列表
- 添加/编辑用药记录
- 用药提醒设置
- 服药确认

**相关文件**:
- `lib/screens/medication/medication_list_screen.dart`
- `lib/screens/medication/add_medication_screen.dart`
- `lib/providers/medication_provider.dart`

### 5. 情绪陪伴模块
**入口**: 首页 → 情绪陪伴
**功能**:
- 情绪状态记录
- 康复心理建议
- 放松音乐推荐
- 心理援助热线

**相关文件**:
- `lib/screens/home/home_screen.dart` (EmotionalSupportScreen)

### 6. 进度追踪模块
**入口**: 首页 → 进度追踪
**功能**:
- 康复进度可视化
- 数据统计
- 历史记录查看

**相关文件**:
- `lib/screens/health/health_management_screen.dart`
- `lib/widgets/cards/progress_card.dart`

## 三、辅助功能模块

### 1. 账号系统
**功能**:
- 手机验证码登录
- 账号密码登录
- 用户注册
- 内测账号系统

**相关文件**:
- `lib/screens/auth/login_screen.dart`
- `lib/services/auth_service.dart`
- `lib/providers/user_provider.dart`

### 2. 双模式切换
**功能**:
- 标准模式
- 长辈模式（大字体、高对比度）
- 模式状态保存

**相关文件**:
- `lib/providers/mode_provider.dart`
- `lib/config/theme.dart`
- `lib/screens/profile/profile_screen.dart`

### 3. 家人管理
**功能**:
- 添加家人
- 绑定亲友账号
- 共享康复进度

**相关文件**:
- `lib/screens/family/family_list_screen.dart`
- `lib/models/family.dart`

### 4. 医嘱管理
**功能**:
- 医嘱上传（图片/PDF）
- 医嘱解析
- 医嘱记录管理

**相关文件**:
- `lib/screens/medical/upload_screen.dart`
- `lib/screens/medical/medical_list_screen.dart`
- `lib/screens/medical/medical_detail_screen.dart`

## 四、服务层架构

### API 服务
```
lib/services/
├── api_service.dart          # 基础 API 服务
├── auth_service.dart         # 认证服务
├── user_service.dart         # 用户服务
├── medication_service.dart   # 用药服务
├── medical_service.dart      # 医嘱服务
├── task_service.dart         # 任务服务
├── family_service.dart       # 家人服务
├── surgery_service.dart      # 手术记录服务
├── recovery_service.dart     # 康复进度服务
├── input_service.dart        # 多功能录入服务
└── voice_service.dart        # 语音服务
```

### 状态管理
```
lib/providers/
├── user_provider.dart        # 用户状态
├── mode_provider.dart        # 模式状态
├── medication_provider.dart  # 用药状态
├── medical_provider.dart     # 医嘱状态
├── task_provider.dart        # 任务状态
├── surgery_provider.dart     # 手术记录状态
└── recovery_provider.dart    # 康复进度状态
```

## 五、数据模型

```
lib/models/
├── user.dart           # 用户模型
├── medication.dart     # 用药模型
├── medical_record.dart # 医嘱记录模型
├── task.dart           # 任务模型
├── family.dart         # 家人模型
├── surgery.dart        # 手术记录模型
├── recovery.dart       # 康复进度模型
└── progress.dart       # 进度模型
```

## 六、后端 API 端点

### 认证相关
| 端点 | 方法 | 说明 |
|------|------|------|
| `/api/v1/auth/send_sms` | POST | 发送验证码 |
| `/api/v1/auth/login` | POST | 验证码登录 |
| `/api/v1/auth/password_login` | POST | 密码登录 |
| `/api/v1/auth/register` | POST | 用户注册 |

### 用户相关
| 端点 | 方法 | 说明 |
|------|------|------|
| `/api/v1/user/profile` | GET/PUT | 用户信息 |
| `/api/v1/user/mode` | PUT | 切换模式 |

### 用药相关
| 端点 | 方法 | 说明 |
|------|------|------|
| `/api/v1/medications` | GET/POST | 用药列表/添加 |
| `/api/v1/medications/today` | GET | 今日用药 |
| `/api/v1/medications/:id/take` | POST | 确认服药 |

### 医嘱相关
| 端点 | 方法 | 说明 |
|------|------|------|
| `/api/v1/medical/upload` | POST | 上传医嘱 |
| `/api/v1/medical/records` | GET | 医嘱列表 |

### 手术/康复相关
| 端点 | 方法 | 说明 |
|------|------|------|
| `/api/v1/surgery` | GET/POST | 手术记录 |
| `/api/v1/recovery` | GET/POST | 康复进度 |

## 七、测试账号

### 内测账号
| 账号 | 密码 | 说明 |
|------|------|------|
| test1 ~ test10 | Test1234 | 内测账号 |

### 公开内测账号
| 账号 | 密码 | 说明 |
|------|------|------|
| demo1, demo2 | Demo1234 | 公开内测账号 |

## 八、端口配置

| 服务 | 端口 |
|------|------|
| 前端 Web | 5056 |
| 后端 API | 8086 |
| MySQL | 3306 |
| Redis | 6379 |
