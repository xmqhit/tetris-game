#!/bin/bash

# 俄罗斯方块 - 快速打包脚本

echo "🎮 俄罗斯方块 - 快速打包"
echo "======================="

# 设置错误时退出
set -e

# 检查环境
echo "📋 检查构建环境..."

if ! command -v npm &> /dev/null; then
    echo "❌ npm 未找到，请安装 Node.js"
    exit 1
fi

if ! command -v java &> /dev/null; then
    echo "❌ Java 未找到，请安装 JDK"
    exit 1
fi

echo "✅ 环境检查通过"

# 构建 Web 应用
echo "🔨 构建 Web 应用..."
npm run build

if [ $? -ne 0 ]; then
    echo "❌ Web 构建失败"
    exit 1
fi

echo "✅ Web 应用构建完成"

# 同步到 Android
echo "📱 同步到 Android 项目..."
npx cap sync android

if [ $? -ne 0 ]; then
    echo "❌ Android 同步失败"
    exit 1
fi

echo "✅ Android 同步完成"

# 检查 gradlew 权限
if [ ! -x "android/gradlew" ]; then
    echo "🔧 修复 gradlew 权限..."
    chmod +x android/gradlew
fi

# 构建 APK
echo "🏗️  开始构建 APK (这可能需要几分钟)..."
cd android

# 设置 ANDROID_HOME (如果存在)
if [ -d "$HOME/Library/Android/sdk" ]; then
    export ANDROID_HOME="$HOME/Library/Android/sdk"
    export PATH="$PATH:$ANDROID_HOME/tools:$ANDROID_HOME/platform-tools"
fi

# 尝试构建
echo "⏳ 正在构建调试版 APK..."
./gradlew assembleDebug --no-daemon --warning-mode=all

if [ $? -eq 0 ]; then
    echo ""
    echo "🎉 构建成功！"
    echo ""
    
    # 查找 APK 文件
    APK_PATH=$(find . -name "*.apk" -type f | head -1)
    
    if [ -n "$APK_PATH" ]; then
        echo "📱 APK 文件位置:"
        echo "   $APK_PATH"
        echo ""
        
        # 获取文件大小
        APK_SIZE=$(du -h "$APK_PATH" | cut -f1)
        echo "📊 APK 大小: $APK_SIZE"
        echo ""
        
        # 复制到项目根目录方便查找
        cp "$APK_PATH" "../tetris-game-debug.apk"
        echo "📋 APK 已复制到: tetris-game-debug.apk"
        echo ""
        
        echo "🔧 安装说明:"
        echo "1. 将 APK 传输到 Android 设备"
        echo "2. 在设备上启用'未知来源'安装"
        echo "3. 点击 APK 文件进行安装"
        echo ""
        
    else
        echo "⚠️  APK 文件未找到，但构建可能成功"
        echo "   请检查 android/app/build/outputs/apk/ 目录"
    fi
    
else
    echo ""
    echo "❌ 构建失败"
    echo ""
    echo "🔧 可能的解决方案:"
    echo "1. 安装 Android Studio 和 Android SDK"
    echo "2. 设置 ANDROID_HOME 环境变量"
    echo "3. 使用 Android Studio 打开项目进行构建"
    echo ""
    echo "📖 详细指南请查看: ANDROID_BUILD_GUIDE.md"
    
    exit 1
fi