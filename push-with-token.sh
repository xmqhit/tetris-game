#!/bin/bash

# 俄罗斯方块 - GitHub Token 推送脚本
# 使用个人访问令牌进行安全推送

echo "🔐 使用 GitHub Token 推送项目"
echo "=============================="

# 获取用户输入
read -p "请输入您的 GitHub 用户名: " USERNAME
read -s -p "请输入您的 GitHub Token: " TOKEN
echo

if [ -z "$USERNAME" ] || [ -z "$TOKEN" ]; then
    echo "❌ 用户名和 Token 都不能为空"
    exit 1
fi

echo "📝 配置远程仓库..."

# 检查是否已有远程仓库
if git remote get-url origin 2>/dev/null; then
    echo "⚠️  检测到已有远程仓库，正在移除..."
    git remote remove origin
fi

# 使用 Token 添加远程仓库
git remote add origin https://$USERNAME:$TOKEN@github.com/$USERNAME/tetris-game.git

echo "✅ 远程仓库配置完成"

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
    echo "4. 在 'Releases' 中下载 APK"
    echo ""
    echo "🔍 监控地址:"
    echo "   构建状态: https://github.com/$USERNAME/tetris-game/actions"
    echo "   APK 下载: https://github.com/$USERNAME/tetris-game/releases"
    echo ""
    
    # 清理 Token 历史记录
    echo "🧹 清理 Token 配置..."
    git remote set-url origin https://github.com/$USERNAME/tetris-game.git
    echo "✅ Token 已从配置中移除（仅本次推送使用）"
    
else
    echo ""
    echo "❌ 推送失败"
    echo ""
    echo "可能的原因:"
    echo "1. Token 权限不足或已过期"
    echo "2. 仓库名称或用户名错误"
    echo "3. 网络连接问题"
    echo ""
    echo "解决方案:"
    echo "1. 检查 Token 是否有 'repo' 权限"
    echo "2. 确认仓库名为: tetris-game"
    echo "3. 验证用户名: $USERNAME"
fi

# 清理内存中的敏感信息
unset TOKEN
unset USERNAME