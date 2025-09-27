# Android SDK 快速配置脚本

#!/bin/bash

echo "🔧 Android SDK 配置向导"
echo "====================="

# 检查常见的 Android SDK 位置
SDK_LOCATIONS=(
    "$HOME/Library/Android/sdk"
    "$HOME/Android/Sdk"
    "/usr/local/android-sdk"
    "/opt/android-sdk"
)

echo "📍 搜索 Android SDK..."

SDK_FOUND=""
for location in "${SDK_LOCATIONS[@]}"; do
    if [ -d "$location" ]; then
        echo "✅ 找到 SDK: $location"
        SDK_FOUND="$location"
        break
    fi
done

if [ -z "$SDK_FOUND" ]; then
    echo "❌ 未找到 Android SDK"
    echo ""
    echo "🛠️ 安装选项:"
    echo "1. 下载 Android Studio: https://developer.android.com/studio"
    echo "2. 或安装命令行工具: https://developer.android.com/studio#command-tools"
    echo ""
    echo "📱 推荐使用 Android Studio，它会自动配置所有必需组件"
    exit 1
fi

# 配置环境变量
echo "⚙️ 配置环境变量..."

# 创建 local.properties 文件
LOCAL_PROPERTIES="../android/local.properties"
echo "sdk.dir=$SDK_FOUND" > "$LOCAL_PROPERTIES"
echo "✅ 创建 local.properties: $LOCAL_PROPERTIES"

# 设置环境变量
export ANDROID_HOME="$SDK_FOUND"
export PATH="$PATH:$ANDROID_HOME/tools:$ANDROID_HOME/platform-tools"

echo "✅ 环境变量已设置:"
echo "   ANDROID_HOME=$ANDROID_HOME"

# 验证配置
if [ -f "$ANDROID_HOME/tools/bin/sdkmanager" ] || [ -f "$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" ]; then
    echo "✅ SDK 配置验证通过"
    echo ""
    echo "🚀 现在可以构建 APK:"
    echo "   cd ../android && ./gradlew assembleDebug"
else
    echo "⚠️ SDK 配置可能不完整，建议使用 Android Studio"
fi