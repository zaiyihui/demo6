@echo off
chcp 65001 >nul
echo ========================================
echo    启动后端服务 (热重载模式)
echo    端口: 8086
echo ========================================

cd /d "%~dp0backend"

:: 设置环境变量
set SERVER_PORT=8086
set DB_HOST=localhost
set DB_PORT=3306
set DB_USER=root
set DB_PASSWORD=password
set DB_NAME=rehabilitation
set REDIS_HOST=localhost
set REDIS_PORT=6379
set JWT_SECRET=rehabilitation-assistant-secret-key-2024

:: 检查Air是否安装
where air >nul 2>nul
if %errorlevel% neq 0 (
    echo [提示] Air未安装，正在安装...
    echo [提示] 安装命令: go install github.com/cosmtrek/air@latest
    go install github.com/cosmtrek/air@latest
)

echo.
echo [热重载模式] 修改代码后自动重启
echo.

air -c .air.toml

pause
