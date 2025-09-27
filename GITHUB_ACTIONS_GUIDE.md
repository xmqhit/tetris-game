# 🎮 俄罗斯方块 - GitHub Actions 自动构建指南

## 🚀 自动构建已配置完成！

本项目已配置了 GitHub Actions 自动构建，每次推送代码时会自动生成 Android APK。

## 📱 获取 APK 的步骤

### 1. 推送代码到 GitHub
```bash
# 在本地执行以下命令
git add .
git commit -m "🎮 俄罗斯方块游戏 - 首次发布"
git branch -M main
git remote add origin https://github.com/你的用户名/tetris-game.git
git push -u origin main
```

### 2. 等待自动构建
- 推送后，GitHub 会自动开始构建
- 构建过程约需 5-10 分钟
- 可在 GitHub 仓库的 `Actions` 页面查看进度

### 3. 下载 APK
**方法一: 从 Artifacts 下载**
1. 进入 GitHub 仓库
2. 点击 `Actions` 选项卡
3. 选择最新的构建任务
4. 下载 `tetris-game-debug-apk` 文件

**方法二: 从 Releases 下载**
1. 进入 GitHub 仓库
2. 点击 `Releases` 选项卡
3. 下载最新版本的 APK

## 🔧 自动构建特性

### ✅ 构建触发条件
- 推送到 `main` 或 `master` 分支
- 创建 Pull Request
- 手动触发 (在 Actions 页面)

### 📦 构建产物
- **调试版 APK**: 可直接安装测试
- **自动发布**: 推送到 main 分支时自动创建 Release
- **构建日志**: 详细的构建过程记录

### 🛠️ 构建环境
- **操作系统**: Ubuntu Latest
- **Node.js**: 18.x
- **Java**: OpenJDK 17
- **Android SDK**: API 33
- **构建工具**: Gradle

## 📋 使用说明

### 创建 GitHub 仓库
1. 登录 [GitHub](https://github.com)
2. 点击 "New repository"
3. 仓库名: `tetris-game`
4. 选择 "Public" (免费账户的 Actions 需要公开仓库)
5. 点击 "Create repository"

### 推送代码
```bash
# 如果还没有设置 Git 用户信息
git config --global user.name "你的用户名"
git config --global user.email "你的邮箱"

# 添加所有文件
git add .

# 提交
git commit -m "🎮 俄罗斯方块游戏 - 首次发布"

# 设置主分支
git branch -M main

# 添加远程仓库 (替换为你的 GitHub 仓库地址)
git remote add origin https://github.com/你的用户名/tetris-game.git

# 推送
git push -u origin main
```

## 🔍 监控构建

### 查看构建状态
1. 访问你的 GitHub 仓库
2. 点击 `Actions` 选项卡
3. 查看 "Build Android APK" 工作流

### 构建成功标志
- ✅ 绿色对勾: 构建成功
- ❌ 红色叉号: 构建失败
- 🟡 黄色圆点: 构建进行中

## 📱 安装 APK

### 在 Android 设备上
1. 下载 APK 文件到设备
2. 进入 `设置 → 安全 → 未知来源`，启用安装
3. 点击 APK 文件进行安装
4. 享受游戏！

## 🎯 游戏特性

- **五种难度**: 入门 → 简单 → 普通 → 困难 → 极难
- **智能下落**: 自动检测悬空并优化下落
- **触控优化**: 手势滑动 + 虚拟按钮
- **响应式**: 完美适配各种屏幕尺寸
- **离线游戏**: 无需网络连接

## 🆘 问题排除

### 构建失败?
1. 检查 Actions 页面的错误日志
2. 确认所有文件都已正确推送
3. 检查仓库是否为公开状态

### APK 无法安装?
1. 确认设备允许安装未知来源应用
2. 检查 Android 版本 (需要 5.0+)
3. 确认下载的 APK 文件完整

## 🔄 自动更新

每次推送新代码到 main 分支时:
1. 自动构建新的 APK
2. 自动创建新的 Release
3. 版本号自动递增

---

**🎉 现在您只需要推送代码，其余的交给 GitHub Actions！**