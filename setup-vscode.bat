@echo off
chcp 65001 >nul
echo ========================================
echo    配置 VS Code F5 启动功能
echo ========================================
echo.

:: 创建.vscode目录
if not exist ".vscode" mkdir .vscode

:: 复制配置文件
echo [1/4] 复制 launch.json...
copy /y "vscode-config\launch.json" ".vscode\launch.json" >nul

echo [2/4] 复制 tasks.json...
copy /y "vscode-config\tasks.json" ".vscode\tasks.json" >nul

echo [3/4] 复制 settings.json...
copy /y "vscode-config\settings.json" ".vscode\settings.json" >nul

echo [4/4] 复制 extensions.json...
copy /y "vscode-config\extensions.json" ".vscode\extensions.json" >nul

echo.
echo ========================================
echo    VS Code 配置完成！
echo ========================================
echo.
echo 使用方法：
echo   1. 按 F5 键启动调试
echo   2. 或点击 VS Code 左侧"运行和调试"面板
echo   3. 选择配置后点击绿色播放按钮
echo.
echo 可用配置：
echo   🚀 启动全部服务 (后端+前端)
echo   🔧 仅启动后端服务 (Go)
echo   🎨 仅启动前端服务 (Flutter Web)
echo   📱 Flutter App (设备调试)
echo.
pause
