#!/bin/bash

# 俄罗斯方块安卓构建验证脚本

echo "🎮 俄罗斯方块 - 安卓构建验证"
echo "================================"

# 检查必要文件
echo "📁 检查项目文件..."

if [ ! -f "capacitor.config.json" ]; then
    echo "❌ 缺少 capacitor.config.json"
    exit 1
fi

if [ ! -d "android" ]; then
    echo "❌ 缺少 android 目录"
    exit 1
fi

if [ ! -d "dist" ]; then
    echo "⚠️  缺少 dist 目录，正在构建..."
    npm run build
fi

echo "✅ 基础文件检查完成"

# 检查依赖
echo "📦 检查依赖..."
if ! command -v npx &> /dev/null; then
    echo "❌ 未找到 npm/npx，请安装 Node.js"
    exit 1
fi

echo "✅ 依赖检查完成"

# 同步到 Android
echo "🔄 同步到 Android 项目..."
npx cap sync android

if [ $? -eq 0 ]; then
    echo "✅ 同步成功"
else
    echo "❌ 同步失败"
    exit 1
fi

# 检查 Android 资源
echo "📱 检查 Android 资源..."
if [ -f "android/app/src/main/assets/public/index.html" ]; then
    echo "✅ Web 资源已正确同步"
else
    echo "❌ Web 资源同步失败"
    exit 1
fi

echo ""
echo "🎉 构建验证完成！"
echo ""
echo "📱 下一步操作："
echo "1. 安装 Android Studio: https://developer.android.com/studio"
echo "2. 运行: npm run android:open"
echo "3. 在 Android Studio 中点击 'Run' 按钮"
echo ""
echo "或者运行快速构建："
echo "npm run android:dev (需要连接设备)"
echo ""
echo "📋 应用信息："
echo "- 应用名: 俄罗斯方块"
echo "- 包名: com.tetris.game"
echo "- 版本: 1.0.0"