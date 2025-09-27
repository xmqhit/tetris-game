#!/bin/bash

# 俄罗斯方块 - GitHub 推送脚本
# 使用前请将 YOUR_USERNAME 替换为您的 GitHub 用户名

echo "🚀 推送俄罗斯方块项目到 GitHub"
echo "================================="

# 检查是否已设置用户名
read -p "请输入您的 GitHub 用户名: " USERNAME

if [ -z "$USERNAME" ]; then
    echo "❌ 用户名不能为空"
    exit 1
fi

echo "📝 设置远程仓库..."

# 检查是否已有远程仓库
if git remote get-url origin 2>/dev/null; then
    echo "⚠️  检测到已有远程仓库，正在移除..."
    git remote remove origin
fi

# 添加远程仓库
git remote add origin https://github.com/$USERNAME/tetris-game.git

echo "✅ 远程仓库设置完成: https://github.com/$USERNAME/tetris-game.git"

# 推送代码
echo "🔄 正在推送代码..."
git push -u origin main

if [ $? -eq 0 ]; then
    echo ""
    echo "🎉 推送成功！"
    echo ""
    echo "📱 接下来的步骤:"
    echo "1. 访问: https://github.com/$USERNAME/tetris-game"
    echo "2. 点击 'Actions' 选项卡查看构建进度"
    echo "3. 等待 5-10 分钟完成自动构建"
    echo "4. 在 'Actions' 或 'Releases' 中下载 APK"
    echo ""
    echo "🔍 构建状态监控:"
    echo "- 绿色 ✅: 构建成功"
    echo "- 黄色 🟡: 构建进行中" 
    echo "- 红色 ❌: 构建失败"
    echo ""
else
    echo ""
    echo "❌ 推送失败"
    echo ""
    echo "可能的原因:"
    echo "1. GitHub 用户名错误"
    echo "2. 仓库不存在或权限不足"
    echo "3. 网络连接问题"
    echo ""
    echo "解决方案:"
    echo "1. 确认用户名正确: $USERNAME"
    echo "2. 确认已创建 tetris-game 仓库"
    echo "3. 检查网络连接"
fi