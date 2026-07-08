# 康复陪伴助手 - 启动配置说明

## 一、环境要求

### 必需环境
| 环境    | 版本要求 | 检查命令              |
| ------- | -------- | --------------------- |
| Go      | >= 1.21  | `go version`          |
| Flutter | >= 3.0   | `flutter --version`   |
| MySQL   | >= 5.7   | `mysql --version`     |
| Redis   | >= 6.0   | `redis-cli --version` |

### 可选工具
| 工具 | 用途     | 安装命令                                    |
| ---- | -------- | ------------------------------------------- |
| Air  | Go热重载 | `go install github.com/cosmtrek/air@latest` |

---

## 二、端口配置

| 服务    | 端口     | 说明            |
| ------- | -------- | --------------- |
| 后端API | **8086** | Golang HTTP服务 |
| 前端Web | **5056** | Flutter Web服务 |
| MySQL   | 3306     | 数据库服务      |
| Redis   | 6379     | 缓存服务        |

---

## 三、快速启动

### 方式一：一键启动（推荐）

双击运行根目录下的启动脚本：

```
start-all.bat          # 启动全部服务（后端+前端）
start-backend.bat      # 仅启动后端服务
start-frontend.bat     # 仅启动前端服务
start-backend-hot.bat  # 启动后端（热重载模式）
stop-all.bat           # 停止所有服务
```

### 方式二：VS Code F5启动

#### 快速配置（推荐）

运行配置安装脚本：

```bash
# 双击运行
setup-vscode.bat
```

此脚本会自动将 `vscode-config/` 目录下的配置文件复制到 `.vscode/` 目录。

#### 手动配置

如果自动配置失败，可手动复制：

1. 将 `vscode-config/launch.json` 复制到 `.vscode/launch.json`
2. 将 `vscode-config/tasks.json` 复制到 `.vscode/tasks.json`
3. 将 `vscode-config/settings.json` 复制到 `.vscode/settings.json`

#### 配置步骤

1. **创建launch.json**

在项目根目录创建 `.vscode/launch.json` 文件：

```json
{
    "version": "0.2.0",
    "configurations": [
        {
            "name": "🚀 启动全部服务",
            "type": "go",
            "request": "launch",
            "mode": "auto",
            "program": "${workspaceFolder}/backend/cmd/server",
            "env": {
                "SERVER_PORT": "8086",
                "DB_HOST": "localhost",
                "DB_PORT": "3306",
                "DB_USER": "root",
                "DB_PASSWORD": "password",
                "DB_NAME": "rehabilitation",
                "REDIS_HOST": "localhost",
                "REDIS_PORT": "6379"
            },
            "preLaunchTask": "启动前端服务"
        },
        {
            "name": "🔧 仅启动后端",
            "type": "go",
            "request": "launch",
            "mode": "auto",
            "program": "${workspaceFolder}/backend/cmd/server",
            "cwd": "${workspaceFolder}/backend",
            "env": {
                "SERVER_PORT": "8086"
            }
        },
        {
            "name": "🎨 仅启动前端",
            "type": "dart",
            "request": "launch",
            "program": "${workspaceFolder}/flutter/lib/main.dart",
            "cwd": "${workspaceFolder}/flutter",
            "args": ["--web-port=5056"]
        }
    ],
    "compounds": [
        {
            "name": "🚀 并行启动全部",
            "configurations": ["🔧 仅启动后端", "🎨 仅启动前端"],
            "stopAll": true
        }
    ]
}
```

2. **创建tasks.json**

在项目根目录创建 `.vscode/tasks.json` 文件：

```json
{
    "version": "2.0.0",
    "tasks": [
        {
            "label": "启动前端服务",
            "type": "shell",
            "command": "flutter",
            "args": ["run", "-d", "chrome", "--web-port=5056"],
            "options": { "cwd": "${workspaceFolder}/flutter" },
            "isBackground": true,
            "problemMatcher": {
                "owner": "dart",
                "background": {
                    "beginsPattern": "Launching",
                    "endsPattern": "Flutter run"
                }
            }
        }
    ]
}
```

3. **使用F5启动**

- 按 `F5` 键启动调试
- 或点击 VS Code 左侧"运行和调试"面板选择配置启动

### 方式三：命令行启动

#### 后端服务

```bash
cd backend

# 安装依赖
go mod tidy

# 设置环境变量（Windows PowerShell）
$env:SERVER_PORT="8086"
$env:DB_HOST="localhost"
$env:DB_PORT="3306"
$env:DB_USER="root"
$env:DB_PASSWORD="password"
$env:DB_NAME="rehabilitation"
$env:REDIS_HOST="localhost"
$env:REDIS_PORT="6379"

# 启动服务
go run cmd/server/main.go

# 或使用热重载
air -c .air.toml
```

#### 前端服务

```bash
cd flutter

# 安装依赖
flutter pub get

# 启动Web服务
flutter run -d chrome --web-port=5056 --web-hostname=localhost

# 启动App调试
flutter run
```

---

## 四、数据库配置

### 创建数据库

```sql
CREATE DATABASE rehabilitation CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

### 环境变量配置

| 变量名      | 默认值                                   | 说明         |
| ----------- | ---------------------------------------- | ------------ |
| SERVER_PORT | 8086                                     | 后端服务端口 |
| DB_HOST     | localhost                                | 数据库地址   |
| DB_PORT     | 3306                                     | 数据库端口   |
| DB_USER     | root                                     | 数据库用户名 |
| DB_PASSWORD | password                                 | 数据库密码   |
| DB_NAME     | rehabilitation                           | 数据库名称   |
| REDIS_HOST  | localhost                                | Redis地址    |
| REDIS_PORT  | 6379                                     | Redis端口    |
| JWT_SECRET  | rehabilitation-assistant-secret-key-2024 | JWT密钥      |

---

## 五、热重载配置

### 后端热重载（Air）

1. 安装Air工具：
```bash
go install github.com/cosmtrek/air@latest
```

2. 运行热重载脚本：
```bash
start-backend-hot.bat
```

3. 或手动启动：
```bash
cd backend
air -c .air.toml
```

### 前端热重载

Flutter Web 默认支持热重载，修改代码后按 `r` 键即可热重载。

---

## 六、访问地址

启动成功后，可通过以下地址访问：

| 服务     | 地址                         |
| -------- | ---------------------------- |
| 前端Web  | http://localhost:5056        |
| 后端API  | http://localhost:8086/api/v1 |
| 健康检查 | http://localhost:8086/health |

---

## 七、常见问题

### Q1: 端口被占用

```bash
# Windows查看端口占用
netstat -ano | findstr :8086
netstat -ano | findstr :5056

# 结束占用进程
taskkill /f /pid <进程ID>
```

### Q2: 数据库连接失败

1. 确认MySQL服务已启动
2. 检查数据库用户名密码是否正确
3. 确认数据库已创建

### Q3: Flutter Web无法启动

```bash
# 启用Web支持
flutter config --enable-web

# 清理缓存
flutter clean
flutter pub get
```

### Q4: Go依赖下载失败

```bash
# 设置Go代理
go env -w GOPROXY=https://goproxy.cn,direct
go mod tidy
```

---

## 八、开发建议

1. **首次运行**：先运行 `start-all.bat` 安装依赖并启动服务
2. **日常开发**：使用 `start-backend-hot.bat` 启动后端热重载
3. **调试模式**：使用 VS Code F5 调试功能
4. **生产部署**：运行构建脚本生成可执行文件

---

## 九、项目结构

```
demo6/
├── backend/                 # Go后端
│   ├── cmd/server/         # 服务入口
│   ├── config/             # 配置
│   ├── internal/           # 内部代码
│   │   ├── handler/        # HTTP处理器
│   │   ├── middleware/     # 中间件
│   │   ├── model/          # 数据模型
│   │   ├── repository/     # 数据访问
│   │   └── service/        # 业务逻辑
│   ├── pkg/                # 公共包
│   ├── .air.toml           # 热重载配置
│   └── go.mod
├── flutter/                # Flutter前端
│   ├── lib/                # 源代码
│   │   ├── config/         # 配置
│   │   ├── models/         # 数据模型
│   │   ├── providers/      # 状态管理
│   │   ├── screens/        # 页面
│   │   ├── services/       # API服务
│   │   └── widgets/        # 组件
│   └── pubspec.yaml
├── start-all.bat           # 一键启动
├── start-backend.bat       # 启动后端
├── start-frontend.bat      # 启动前端
├── start-backend-hot.bat   # 后端热重载
├── stop-all.bat            # 停止服务
├── SPEC.md                 # 技术规格文档
└── README_START.md         # 本文档
```
