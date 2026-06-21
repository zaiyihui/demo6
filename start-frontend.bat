@echo off
chcp 65001 >nul
echo ========================================
echo    启动前端服务 (端口: 5056)
echo ========================================

cd /d "%~dp0flutter"

:: 检查Flutter环境
where flutter >nul 2>nul
if %errorlevel% neq 0 (
    echo [错误] 未找到Flutter环境
    pause
    exit /b 1
)

echo [配置信息]
echo   Web端口: 5056
echo   后端API: http://localhost:8086
echo.

echo [启动中...]
flutter run -d chrome --web-port=5056 --web-hostname=localhost

pause
