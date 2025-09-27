# 🎮 俄罗斯方块游戏

一个基于 Vue 3 和 Capacitor 构建的现代化俄罗斯方块游戏，支持 Web 和 Android 平台。

## ✨ 游戏特性

### 🎯 核心功能
- **经典俄罗斯方块**: 7种标准方块类型
- **五种难度等级**: 入门(2000ms) → 简单(1500ms) → 普通(1000ms) → 困难(600ms) → 极难(300ms)
- **智能下落系统**: 自动检测悬空空间并优化下落
- **流畅控制**: 支持键盘和触屏操作

### 🎨 视觉效果
- **现代化设计**: 渐变背景 + 毛玻璃效果
- **动态光效**: 呼吸动画和多层阴影
- **响应式布局**: 完美适配桌面和移动设备
- **立体方块**: 精美的渐变和高光效果

### 📱 移动端优化
- **触控友好**: 滑动控制 + 虚拟按钮
- **新手保护**: 防止新方块立即自动下落
- **性能优化**: 流畅的 60fps 游戏体验

## 🚀 快速开始

### 开发环境
```bash
# 安装依赖
npm install

# 启动开发服务器
npm run dev

# 访问 http://localhost:3000
```

### Web 部署
```bash
# 构建生产版本
npm run build

# 预览构建结果
npm run preview
```

### Android 应用
```bash
# 构建并同步到 Android
npm run build:mobile

# 打开 Android Studio
npm run android:open

# 直接运行到设备 (需要连接设备)
npm run android:dev
```

## 🎮 游戏控制

### 桌面端
- **←→**: 左右移动
- **↓**: 加速下落
- **↑**: 旋转方块
- **空格**: 暂停/继续

### 移动端
- **左右滑动**: 移动方块
- **向下滑动**: 快速下落
- **点击游戏板**: 旋转方块
- **虚拟按钮**: 完整控制

## 📁 项目结构

```
tetris-game/
├── src/
│   ├── components/
│   │   └── TetrisGame.vue    # 主游戏组件
│   ├── utils/
│   │   └── tetris.js         # 游戏逻辑
│   ├── App.vue               # 根组件
│   ├── main.js               # 入口文件
│   └── style.css             # 全局样式
├── android/                  # Android 项目
├── resources/               # 应用资源
│   └── icon.svg             # 应用图标
├── dist/                    # 构建输出
└── capacitor.config.json    # Capacitor 配置
```

## 🛠️ 技术栈

### 前端框架
- **Vue 3**: Composition API + 响应式设计
- **Vite**: 快速构建工具
- **CSS3**: 现代化样式和动画

### 移动端
- **Capacitor**: 跨平台应用框架
- **Android Studio**: Android 开发环境

### 游戏引擎
- **自研引擎**: 基于 Canvas 2D + Vue 响应式系统
- **高性能**: 优化的游戏循环和状态管理

## 🎯 游戏机制

### 难度系统
```javascript
const difficulties = [
  { level: 1, name: '入门', speed: 2000, desc: '超慢速度，轻松入门' },
  { level: 2, name: '简单', speed: 1500, desc: '慢速下落，适合新手' },
  { level: 3, name: '普通', speed: 1000, desc: '正常速度，平衡体验' },
  { level: 4, name: '困难', speed: 600, desc: '快速下落，挑战高手' },
  { level: 5, name: '极难', speed: 300, desc: '极速下落，专家模式' }
]
```

### 智能下落
- 新方块生成后 1 秒保护期
- 仅在下方悬空超过 2 格时触发
- 避免在顶部 3 行内自动下落
- 渐进式下降，一次最多 3 格

## 📦 构建和部署

### Web 应用
1. 运行 `npm run build`
2. 部署 `dist/` 目录到任意 Web 服务器

### Android 应用
1. 安装 [Android Studio](https://developer.android.com/studio)
2. 运行 `npm run android:open`
3. 在 Android Studio 中构建 APK

详细说明请查看 [Android 构建指南](./ANDROID_BUILD_GUIDE.md)

## 🎨 自定义配置

### 游戏参数
```javascript
// src/utils/tetris.js
export const BOARD_WIDTH = 10    // 游戏板宽度
export const BOARD_HEIGHT = 20   // 游戏板高度
export const CELL_SIZE = 30      // 方块大小
```

### 应用配置
```json
// capacitor.config.json
{
  "appId": "com.tetris.game",
  "appName": "俄罗斯方块",
  "webDir": "dist"
}
```

## 🐛 故障排除

### 常见问题
1. **构建失败**: 检查 Node.js 版本 (推荐 16+)
2. **Android 同步失败**: 确保 Java 环境正确配置
3. **游戏卡顿**: 检查浏览器硬件加速设置

### 开发者工具
```bash
# 清理构建缓存
npm run clean

# 重新安装依赖
npm run reinstall

# 验证 Android 构建
./build-check.sh
```

## 📄 许可证

MIT License - 详见 [LICENSE](./LICENSE) 文件

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

## 📧 联系方式

如有问题或建议，请通过以下方式联系：
- 创建 GitHub Issue
- 发送邮件至开发团队

---

**享受游戏时光！** 🎮✨