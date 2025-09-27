# 俄罗斯方块 - 安卓应用打包指南

## 📱 应用信息
- **应用名称**: 俄罗斯方块
- **包名**: com.tetris.game
- **版本**: 1.0.0
- **平台**: Android

## 🛠️ 开发环境要求

### 必需软件
1. **Android Studio** (推荐最新版本)
   - 下载地址: https://developer.android.com/studio
   
2. **Java Development Kit (JDK) 17+**
   - 可以通过 Android Studio 安装

3. **Android SDK**
   - 通过 Android Studio SDK Manager 安装
   - 推荐 API Level 33 (Android 13) 或更高

## 📦 构建步骤

### 1. 准备构建环境
```bash
# 确保已安装依赖
npm install

# 构建 Web 应用
npm run build
```

### 2. 生成 APK (调试版本)
```bash
# 同步代码到 Android 项目
npx cap sync android

# 打开 Android Studio
npx cap open android
```

### 3. 在 Android Studio 中构建
1. 打开项目后，等待 Gradle 同步完成
2. 连接 Android 设备或启动模拟器
3. 点击 "Run" 按钮或按 Ctrl+R

### 4. 生成发布版 APK
1. 在 Android Studio 中：`Build → Generate Signed Bundle / APK`
2. 选择 "APK"
3. 创建或使用现有的签名密钥
4. 选择 "release" 构建类型
5. 点击 "Finish"

## 📱 快速脚本

我们已经为您配置了便捷的 npm 脚本：

```bash
# 构建并同步到 Android
npm run build:mobile

# 在设备上运行调试版本
npm run android:dev

# 打开 Android Studio
npm run android:open
```

## 🎮 应用特性

- **五种难度等级**: 入门、简单、普通、困难、极难
- **智能下落系统**: 自动检测悬空并优化下落
- **响应式设计**: 完美适配手机屏幕
- **触控优化**: 专为移动设备优化的触控体验
- **本地存储**: 无需网络连接即可游玩

## 🔧 配置文件

### capacitor.config.json
```json
{
  "appId": "com.tetris.game",
  "appName": "俄罗斯方块",
  "webDir": "dist",
  "server": {
    "androidScheme": "https"
  },
  "android": {
    "allowMixedContent": true,
    "captureInput": true
  }
}
```

## 📋 权限说明

应用只需要基本权限：
- **INTERNET**: 用于 Capacitor 框架 (离线游戏)
- **WAKE_LOCK**: 防止游戏时屏幕休眠

## ⚠️ 注意事项

1. **首次构建**: 可能需要下载大量依赖，请保持网络连接
2. **设备兼容性**: 支持 Android 5.0 (API 21) 及以上版本
3. **性能优化**: 应用已针对移动设备进行优化
4. **存储大小**: 最终 APK 大小约 5-10MB

## 🐛 故障排除

### 常见问题
1. **Gradle 构建失败**: 
   - 确保网络连接正常
   - 尝试在 Android Studio 中 `File → Invalidate Caches and Restart`

2. **设备无法运行**:
   - 检查开发者选项是否开启
   - 确认 USB 调试已启用

3. **应用闪退**:
   - 检查目标设备的 Android 版本兼容性
   - 查看 Android Studio 的 Logcat 输出

## 📧 技术支持

如果您在构建过程中遇到问题，可以：
1. 查看 Capacitor 官方文档: https://capacitorjs.com/docs
2. 检查 Android Studio 的构建日志
3. 确保所有依赖项都已正确安装

---

**祝您游戏愉快！🎮**