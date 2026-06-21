# 康复陪伴助手 Makefile
# Windows下使用: mingw32-make 或安装 make 工具

.PHONY: all install run run-backend run-frontend build clean test help

# 默认目标
all: install

# 安装所有依赖
install:
	@echo "安装后端依赖..."
	cd backend && go mod tidy
	@echo "安装前端依赖..."
	cd flutter && flutter pub get
	@echo "依赖安装完成!"

# 启动所有服务
run:
	@echo "启动所有服务..."
	start cmd /k "cd backend && set SERVER_PORT=8086 && go run cmd/server/main.go"
	@timeout /t 3 /nobreak >nul
	start cmd /k "cd flutter && flutter run -d chrome --web-port=5056"

# 仅启动后端
run-backend:
	@echo "启动后端服务 (端口: 8086)..."
	cd backend && set SERVER_PORT=8086 && go run cmd/server/main.go

# 仅启动前端
run-frontend:
	@echo "启动前端服务 (端口: 5056)..."
	cd flutter && flutter run -d chrome --web-port=5056

# 后端热重载
run-backend-hot:
	@echo "启动后端服务 (热重载模式)..."
	cd backend && air -c .air.toml

# 构建后端
build-backend:
	@echo "构建后端..."
	cd backend && go build -o server.exe cmd/server/main.go

# 构建前端
build-frontend:
	@echo "构建前端..."
	cd flutter && flutter build web

# 构建所有
build: build-backend build-frontend
	@echo "构建完成!"

# 清理
clean:
	@echo "清理构建文件..."
	del /q backend\server.exe 2>nul
	del /q backend\tmp\*.* 2>nul
	cd flutter && flutter clean

# 运行测试
test:
	@echo "运行后端测试..."
	cd backend && go test ./...
	@echo "运行前端测试..."
	cd flutter && flutter test

# 数据库初始化
db-init:
	@echo "初始化数据库..."
	mysql -u root -p < database/init.sql

# 帮助
help:
	@echo "可用命令:"
	@echo "  make install        - 安装所有依赖"
	@echo "  make run            - 启动所有服务"
	@echo "  make run-backend    - 仅启动后端服务"
	@echo "  make run-frontend   - 仅启动前端服务"
	@echo "  make run-backend-hot- 启动后端(热重载)"
	@echo "  make build          - 构建所有"
	@echo "  make build-backend  - 仅构建后端"
	@echo "  make build-frontend - 仅构建前端"
	@echo "  make clean          - 清理构建文件"
	@echo "  make test           - 运行测试"
	@echo "  make db-init        - 初始化数据库"
