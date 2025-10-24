# 宠物语音陪伴应用 - 部署指南

## 🚀 快速开始

### 1. 本地构建

```bash
# 克隆项目
git clone <your-repo-url>
cd pet-companion-voice

# 安装依赖
npm install

# 配置环境变量
cp .env.example .env.production
# 编辑 .env.production，设置您的智谱AI API Token

# 构建项目
npm run deploy:local
# 或者
npm run build
```

### 2. 本地预览

```bash
# 预览构建结果
npm run preview

# 访问 http://localhost:4173
```

## 📦 部署方案

### 方案1: 静态文件服务器部署

#### 上传到云服务器
```bash
# 使用提供的部署脚本
npm run deploy:server

# 手动部署
# 1. 构建项目
npm run build

# 2. 上传dist文件夹到服务器
scp -r dist/* user@your-server:/var/www/pet-companion-voice/

# 3. 配置nginx
sudo nginx -t && sudo systemctl reload nginx
```

#### 部署到免费静态托管平台

| 平台 | 部署方式 | 费用 | 自定义域名 |
|------|----------|------|-------------|
| Netlify | 拖拽dist文件夹 | 免费 | ✅ |
| Vercel | 连接GitHub仓库 | 免费 | ✅ |
| GitHub Pages | gh-pages分支 | 免费 | ✅ |
| Firebase Hosting | Firebase CLI | 免费额度 | ✅ |

**Netlify部署示例:**
```bash
# 安装Netlify CLI
npm install -g netlify-cli

# 登录
netlify login

# 部署
netlify deploy --prod --dir=dist
```

### 方案2: Docker容器化部署

#### 使用Docker
```bash
# 构建镜像
docker build -t pet-companion-voice .

# 运行容器
docker run -d -p 8080:80 --name pet-voice pet-companion-voice

# 访问 http://localhost:8080
```

#### 使用Docker Compose
```bash
# 启动服务
docker-compose up -d

# 查看日志
docker-compose logs -f

# 停止服务
docker-compose down
```

### 方案3: Vercel部署

#### 配置Vercel
```bash
# 安装Vercel CLI
npm i -g vercel

# 部署
vercel --prod
```

#### Vercel配置
项目已包含 `vercel-deploy.json` 配置文件，包含：
- 自动构建配置
- 路由重定向
- 安全头设置
- 环境变量配置

### 方案4: 私有服务器完整部署

#### 服务器要求
- Ubuntu 20.04+ / CentOS 8+
- 2GB+ RAM
- 10GB+ 存储空间
- Node.js 18+
- Nginx

#### 部署步骤
```bash
# 1. 更新系统
sudo apt update && sudo apt upgrade -y

# 2. 安装Node.js
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt-get install -y nodejs

# 3. 安装Nginx
sudo apt install nginx -y
sudo systemctl start nginx
sudo systemctl enable nginx

# 4. 克隆项目
git clone <your-repo-url> /var/www/pet-companion-voice
cd /var/www/pet-companion-voice

# 5. 构建项目
npm install
npm run build

# 6. 配置Nginx
sudo cp nginx.conf.example /etc/nginx/sites-available/pet-companion-voice
sudo ln -s /etc/nginx/sites-available/pet-companion-voice /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx

# 7. 配置SSL（可选）
sudo apt install certbot python3-certbot-nginx -y
sudo certbot --nginx -d your-domain.com
```

## 🔧 环境配置

### 环境变量配置

创建 `.env.production` 文件：
```bash
# 智谱AI API配置
VITE_ZHIPU_API_TOKEN=your_production_api_token_here

# 应用配置
VITE_APP_TITLE=宠物语音陪伴
VITE_APP_DESCRIPTION=让您的声音时刻陪伴爱宠，温暖它们的每一天

# 部署配置
VITE_APP_BASE_URL=/
VITE_APP_VERSION=1.0.0
```

### API安全配置

1. **智谱AI API Token**:
   - 访问 [智谱AI控制台](https://open.bigmodel.cn/)
   - 创建应用并获取API Token
   - 配置到环境变量中

2. **CORS配置**:
   ```nginx
   add_header Access-Control-Allow-Origin "https://your-domain.com";
   add_header Access-Control-Allow-Methods "GET, POST, OPTIONS";
   add_header Access-Control-Allow-Headers "Content-Type, Authorization";
   ```

3. **HTTPS配置**:
   ```bash
   # 使用Let's Encrypt
   sudo certbot --nginx -d your-domain.com
   ```

## 🌐 域名配置

### DNS配置
```
Type: A Record
Name: @ (或 www)
Value: 服务器IP地址
TTL: 300
```

### 子域名配置
```
Type: CNAME
Name: app
Value: your-domain.com
TTL: 300
```

## 🔒 安全配置

### Nginx安全配置
```nginx
# 安全头
add_header X-Frame-Options "SAMEORIGIN" always;
add_header X-Content-Type-Options "nosniff" always;
add_header Referrer-Policy "no-referrer-when-downgrade" always;
add_header X-XSS-Protection "1; mode=block" always;

# 隐藏服务器信息
server_tokens off;

# 限制请求大小
client_max_body_size 10M;

# 限制请求频率
limit_req_zone $binary_remote_addr zone=api:10m rate=10r/s;
limit_req zone=api burst=20 nodelay;
```

### 防火墙配置
```bash
# Ubuntu UFW
sudo ufw allow 22/tcp
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw enable
```

## 📊 监控和日志

### 日志配置
```bash
# Nginx日志
sudo tail -f /var/log/nginx/access.log
sudo tail -f /var/log/nginx/error.log

# 应用日志（如果有）
pm2 logs pet-companion-voice
```

### 监控工具
- **Uptime监控**: UptimeRobot, Pingdom
- **性能监控**: Google Analytics, Hotjar
- **错误监控**: Sentry, Bugsnag

## 🚀 CI/CD自动化

### GitHub Actions
```yaml
name: Deploy
on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: actions/setup-node@v3
        with:
          node-version: '18'
      - run: npm ci
      - run: npm run build
      - name: Deploy to Vercel
        uses: amondnet/vercel-action@v20
        with:
          vercel-token: ${{ secrets.VERCEL_TOKEN }}
          vercel-org-id: ${{ secrets.ORG_ID }}
          vercel-project-id: ${{ secrets.PROJECT_ID }}
```

## 📱 移动端优化

### PWA配置
项目已包含PWA配置，支持：
- 离线访问
- 添加到主屏幕
- 推送通知（可选）

### 响应式设计
- 适配各种屏幕尺寸
- 移动端优化UI
- 触控友好的交互

## 🔧 故障排除

### 常见问题

1. **构建失败**
   ```bash
   # 清理缓存
   rm -rf node_modules dist
   npm install
   npm run build
   ```

2. **API调用失败**
   - 检查环境变量配置
   - 验证API Token有效性
   - 查看网络连接

3. **静态资源404**
   - 检查nginx配置
   - 验证文件路径
   - 重新部署

4. **HTTPS证书问题**
   ```bash
   # 重新申请证书
   sudo certbot --nginx -d your-domain.com --force-renewal
   ```

### 调试模式
```bash
# 开发模式调试
npm run dev

# 生产模式调试
npm run preview

# Docker日志
docker logs pet-companion-voice
```

## 📞 技术支持

### 联系方式
- 📧 Email: support@your-domain.com
- 💬 GitHub Issues: [项目Issues](https://github.com/your-repo/issues)
- 📖 文档: [项目Wiki](https://github.com/your-repo/wiki)

### 社区支持
- 💬 Discord: [邀请链接](https://discord.gg/your-invite)
- 📱 Telegram: [群组链接](https://t.me/your-group)

---

🎉 **恭喜！您的宠物语音陪伴应用已成功部署！**

现在您的远程同事可以通过配置的域名访问应用了！🐾✨