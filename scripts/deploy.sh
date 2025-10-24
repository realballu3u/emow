#!/bin/bash

# 宠物语音陪伴应用 - 部署脚本
# 用于部署到私有服务器

set -e

# 配置变量
SERVER_USER="your_username"
SERVER_HOST="your-server.com"
SERVER_PATH="/var/www/pet-companion-voice"
LOCAL_DIST="./dist"

echo "🚀 开始部署宠物语音陪伴应用..."

# 检查构建文件是否存在
if [ ! -d "$LOCAL_DIST" ]; then
    echo "❌ 错误: 构建文件不存在，请先运行构建脚本"
    echo "运行: ./scripts/build.sh"
    exit 1
fi

# 检查服务器连接
echo "🔍 检查服务器连接..."
if ! ssh -o BatchMode=yes -o ConnectTimeout=5 $SERVER_USER@$SERVER_HOST exit &>/dev/null; then
    echo "❌ 错误: 无法连接到服务器 $SERVER_HOST"
    echo "请检查:"
    echo "  1. 服务器地址是否正确"
    echo "  2. SSH密钥是否配置"
    echo "  3. 网络连接是否正常"
    exit 1
fi

# 创建服务器目录
echo "📁 创建服务器目录..."
ssh $SERVER_USER@$SERVER_HOST "mkdir -p $SERVER_PATH"

# 备份现有文件（如果存在）
echo "💾 备份现有文件..."
ssh $SERVER_USER@$SERVER_HOST "if [ -d '$SERVER_PATH/dist' ]; then cp -r '$SERVER_PATH/dist' '$SERVER_PATH/dist.backup.$(date +%Y%m%d_%H%M%S)'; fi"

# 上传文件
echo "📤 上传文件到服务器..."
rsync -avz --delete $LOCAL_DIST/ $SERVER_USER@$SERVER_HOST:$SERVER_PATH/

# 设置文件权限
echo "🔐 设置文件权限..."
ssh $SERVER_USER@$SERVER_HOST "chown -R $SERVER_USER:$SERVER_USER $SERVER_PATH && chmod -R 755 $SERVER_PATH"

# 创建nginx配置示例
echo "⚙️ 创建nginx配置示例..."
cat > nginx.conf.example << 'EOF'
server {
    listen 80;
    server_name your-domain.com;
    root /var/www/pet-companion-voice;
    index index.html;

    # 开启gzip压缩
    gzip on;
    gzip_vary on;
    gzip_min_length 1024;
    gzip_types text/plain text/css text/xml text/javascript application/javascript application/xml+rss application/json;

    # 静态资源缓存
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }

    # SPA路由支持
    location / {
        try_files $uri $uri/ /index.html;
    }

    # 安全头
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header Referrer-Policy "no-referrer-when-downgrade" always;
}
EOF

echo "✅ 部署成功!"
echo ""
echo "🌐 应用已部署到: http://$SERVER_HOST"
echo ""
echo "📋 后续步骤:"
echo "  1. 配置nginx服务器"
echo "  2. 设置域名解析"
echo "  3. 配置SSL证书（可选）"
echo ""
echo "📄 nginx配置示例已保存到 nginx.conf.example"
echo "💡 提示: 请将示例配置复制到您的nginx配置中"