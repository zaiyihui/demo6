$SERVER = "ubuntu@82.157.188.205"
$BACKEND_DIR = "/home/ubuntu/demo6/backend"
$FRONTEND_DIR = "/home/ubuntu/demo6/build/web"

Write-Host "`n=== 1. 上传后端代码 ===" -ForegroundColor Cyan
ssh ${SERVER} "mkdir -p ${BACKEND_DIR}"
scp -r D:\BC\xiangmu\demo6\backend\cmd "${SERVER}:${BACKEND_DIR}/"
scp -r D:\BC\xiangmu\demo6\backend\config "${SERVER}:${BACKEND_DIR}/"
scp -r D:\BC\xiangmu\demo6\backend\internal "${SERVER}:${BACKEND_DIR}/"
scp -r D:\BC\xiangmu\demo6\backend\pkg "${SERVER}:${BACKEND_DIR}/"
scp D:\BC\xiangmu\demo6\backend\go.mod D:\BC\xiangmu\demo6\backend\go.sum "${SERVER}:${BACKEND_DIR}/"

Write-Host "`n=== 2. 编译后端 ===" -ForegroundColor Cyan
ssh ${SERVER} "cd ${BACKEND_DIR} && go build -o demo6-server cmd/server/main.go"

Write-Host "`n=== 3. 创建数据目录 ===" -ForegroundColor Cyan
ssh ${SERVER} "mkdir -p ${BACKEND_DIR}/data"

Write-Host "`n=== 4. 创建 Supervisor 配置 ===" -ForegroundColor Cyan
$supervisorConfig = @"
[program:demo6-backend]
command=/home/ubuntu/demo6/backend/demo6-server
directory=/home/ubuntu/demo6/backend
user=ubuntu
autostart=true
autorestart=true
environment=PORT="8086",DB_DRIVER="sqlite",DB_PATH="/home/ubuntu/demo6/backend/data/app.db",JWT_SECRET="/zUPYQR2T/OFgRBFul5G3mVbN/MLv6I9eUNE3mwZUl0="
stderr_logfile=/var/log/demo6-backend.err.log
stdout_logfile=/var/log/demo6-backend.out.log
"@
[System.IO.File]::WriteAllText("demo6-backend.conf", $supervisorConfig)
scp demo6-backend.conf "${SERVER}:/tmp/"
ssh ${SERVER} "sudo cp /tmp/demo6-backend.conf /etc/supervisor/conf.d/"
Remove-Item demo6-backend.conf

Write-Host "`n=== 5. 启动后端服务 ===" -ForegroundColor Cyan
ssh ${SERVER} "sudo supervisorctl reread && sudo supervisorctl update && sudo supervisorctl start demo6-backend"

Write-Host "`n=== 6. 上传前端文件 ===" -ForegroundColor Cyan
ssh ${SERVER} "mkdir -p ${FRONTEND_DIR} && rm -rf ${FRONTEND_DIR}/*"
scp -r D:\BC\xiangmu\demo6\flutter\build\web\* "${SERVER}:${FRONTEND_DIR}/"

Write-Host "`n=== 7. 创建 Nginx 配置 ===" -ForegroundColor Cyan
$nginxConfig = @"
server {
    listen 5056;
    server_name _;

    root /home/ubuntu/demo6/build/web;
    index index.html;

    location / {
        try_files `$uri `$uri/ /index.html;
    }

    location /api/ {
        proxy_pass http://127.0.0.1:8086;
        proxy_http_version 1.1;
        proxy_set_header Upgrade `$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host `$host;
        proxy_set_header X-Real-IP `$remote_addr;
        proxy_set_header X-Forwarded-For `$proxy_add_x_forwarded_for;
    }
}
"@
[System.IO.File]::WriteAllText("demo6-nginx.conf", $nginxConfig)
scp demo6-nginx.conf "${SERVER}:/tmp/"
ssh ${SERVER} "sudo cp /tmp/demo6-nginx.conf /etc/nginx/sites-available/demo6 && sudo ln -sf /etc/nginx/sites-available/demo6 /etc/nginx/sites-enabled/demo6 && sudo nginx -t && sudo systemctl reload nginx"
Remove-Item demo6-nginx.conf

Write-Host "`n=== 8. 验证部署 ===" -ForegroundColor Cyan
ssh ${SERVER} "curl -s http://127.0.0.1:8086/health"
ssh ${SERVER} "curl -s http://127.0.0.1:5056 | head -20"

Write-Host "`n=== 部署完成！===" -ForegroundColor Green
Write-Host "请在腾讯云控制台防火墙中放行 5056 端口"
Write-Host "访问地址: http://82.157.188.205:5056"