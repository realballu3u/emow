# 🚀 快速部署指南

## ✅ 项目已准备就绪！

构建已完成，`dist/` 目录包含所有必要的文件。

## 📋 部署选项

### 1. 本地预览（推荐先测试）
```bash
npm run preview
# 访问 http://localhost:4173
```

### 2. 拖拽部署到免费平台

| 平台 | 操作步骤 |
|------|----------|
| **Netlify** | 拖拽 `dist` 文件夹到 [netlify.com](https://netlify.com) |
| **Vercel** | 运行 `npx vercel --prod` |
| **GitHub Pages** | 推送到 `gh-pages` 分支 |
| **Firebase** | 使用 Firebase Hosting 拖拽部署 |

### 3. 服务器部署
```bash
# 1. 上传dist文件夹到服务器
scp -r dist/* user@your-server:/var/www/pet-companion-voice/

# 2. 配置nginx（示例）
server {
    listen 80;
    server_name your-domain.com;
    root /var/www/pet-companion-voice;
    index index.html;

    location / {
        try_files $uri $uri/ /index.html;
    }
}
```

### 4. Docker部署
```bash
# 构建镜像
docker build -t pet-companion-voice .

# 运行容器
docker run -d -p 8080:80 pet-companion-voice
```

## ⚙️ 部署前配置

1. **配置API Token**：
   ```bash
   cp .env.example .env.production
   # 编辑 .env.production，设置您的智谱AI API Token
   ```

2. **更新应用标题**（可选）：
   ```bash
   # 在.env.production中设置
   VITE_APP_TITLE=您的应用名称
   ```

## 🌐 访问您的应用

部署完成后，您的应用将可以通过以下方式访问：

- **本地测试**: http://localhost:4173
- **自定义域名**: https://your-domain.com
- **Netlify**: https://your-app.netlify.app
- **Vercel**: https://your-app.vercel.app

## 🔧 环境变量配置

确保在生产环境中配置了正确的API Token：

```bash
VITE_ZHIPU_API_TOKEN=your_production_token_here
```

## ✅ 功能验证

部署后请验证以下功能：

1. ✅ 页面正常加载
2. ✅ 录音功能可用
3. ✅ 播放功能正常
4. ✅ 语音克隆功能可用（需API Token）
5. ✅ AI语音合成功能可用（需API Token）

## 🎉 恭喜！

您的宠物语音陪伴应用已成功准备部署！

选择最适合您需求的部署方式，让您的远程同事也能体验这个可爱的应用！🐾✨

---

## 📞 需要帮助？

- 📖 查看完整文档：[README-DEPLOYMENT.md](README-DEPLOYMENT.md)
- 🐛 报告问题：[GitHub Issues](https://github.com/your-repo/issues)
- 💬 技术支持：support@your-domain.com