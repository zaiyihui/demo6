@echo off
chcp 65001 >nul
echo ========================================
echo    康复陪伴助手 - 启动脚本
echo    后端端口: 8086 ^| 前端端口: 5056
echo ========================================
echo.

:: 检查并释放端口
powershell -ExecutionPolicy Bypass -File "%~dp0端口检查与释放.ps1"

:: 检查Go环境
where go >nul 2>nul
if %errorlevel% neq 0 (
    echo [错误] 未找到Go环境，请先安装Go
    pause
    exit /b 1
)

:: 检查Flutter环境
where flutter >nul 2>nul
if %errorlevel% neq 0 (
    echo [错误] 未找到Flutter环境，请先安装Flutter
    pause
    exit /b 1
)

echo [1/4] 安装后端依赖...
cd /d "%~dp0backend"
go mod tidy
if %errorlevel% neq 0 (
    echo [错误] 后端依赖安装失败
    pause
    exit /b 1
)

echo.
echo [2/4] 安装前端依赖...
cd /d "%~dp0flutter"
flutter pub get
if %errorlevel% neq 0 (
    echo [错误] 前端依赖安装失败
    pause
    exit /b 1
)

echo.
echo [3/4] 启动后端服务 (端口: 8086)...
cd /d "%~dp0backend"
start "后端服务 - Go" cmd /k "set SERVER_PORT=8086 && set DB_HOST=localhost && set DB_PORT=3306 && set DB_USER=root && set DB_PASSWORD=dong1234 && set DB_NAME=rehabilitation && set REDIS_HOST=localhost && set REDIS_PORT=6379 && go run cmd/server/main.go"

:: 等待后端启动
timeout /t 3 /nobreak >nul

echo.
echo [4/4] 启动前端服务 (端口: 5056)...
cd /d "%~dp0flutter"
start "前端服务 - Flutter" cmd /k "flutter run -d chrome --web-port=5056 --web-hostname=localhost"

echo.
echo ========================================
echo    服务启动完成！
echo    后端API: http://localhost:8086
echo    前端Web: http://localhost:5056
echo ========================================
echo.
echo 按任意键退出此窗口（服务将继续运行）
pause >nul
