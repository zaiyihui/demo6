@echo off
chcp 65001 >nul
echo ========================================
echo    停止所有服务
echo ========================================

echo [停止后端服务...]
taskkill /f /im "main.exe" 2>nul
taskkill /f /im "server.exe" 2>nul

echo [停止前端服务...]
taskkill /f /im "flutter.bat" 2>nul
taskkill /f /im "dart.exe" 2>nul

echo.
echo 所有服务已停止
pause
