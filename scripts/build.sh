#!/bin/bash

# 宠物语音陪伴应用 - 构建脚本
# 用于构建生产环境的静态文件

set -e

echo "🚀 开始构建宠物语音陪伴应用..."

# 检查环境变量
if [ ! -f ".env.production" ]; then
    echo "⚠️  警告: .env.production 文件不存在"
    echo "请复制 .env.example 到 .env.production 并配置您的API Token"
    echo "继续构建将使用默认配置..."
fi

# 检查Node.js和npm
if ! command -v node &> /dev/null; then
    echo "❌ 错误: Node.js 未安装"
    exit 1
fi

if ! command -v npm &> /dev/null; then
    echo "❌ 错误: npm 未安装"
    exit 1
fi

echo "📦 安装依赖..."
npm install

echo "🔧 类型检查..."
npm run build

if [ $? -eq 0 ]; then
    echo "✅ 构建成功!"
    echo "📁 构建文件位于 ./dist 目录"
    echo ""
    echo "📋 接下来您可以:"
    echo "  1. 本地预览: npm run preview"
    echo "  2. 部署到静态服务器"
    echo "  3. 上传到CDN或私有服务器"
else
    echo "❌ 构建失败!"
    exit 1
fi