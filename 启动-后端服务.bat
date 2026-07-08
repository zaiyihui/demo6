@echo off
chcp 65001 >nul
echo ========================================
echo    启动后端服务 (端口: 8086)
echo ========================================

:: 检查并释放端口
powershell -ExecutionPolicy Bypass -File "%~dp0端口检查与释放.ps1"

cd /d "%~dp0backend"

:: 设置环境变量
set SERVER_PORT=8086
set DB_HOST=localhost
set DB_PORT=3306
set DB_USER=root
set DB_PASSWORD=dong1234
set DB_NAME=rehabilitation
set REDIS_HOST=localhost
set REDIS_PORT=6379
set JWT_SECRET=rehabilitation-assistant-secret-key-2024

echo [配置信息]
echo   服务端口: %SERVER_PORT%
echo   数据库: %DB_HOST%:%DB_PORT%/%DB_NAME%
echo   Redis: %REDIS_HOST%:%REDIS_PORT%
echo.

:: 检查Go环境
where go >nul 2>nul
if %errorlevel% neq 0 (
    echo [错误] 未找到Go环境
    pause
    exit /b 1
)

echo [启动中...]
go run cmd/server/main.go

pause
