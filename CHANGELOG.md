# 更新日志

所有重要的项目更改都将记录在此文件中。

## [1.3.0] - 2025-11-28

### ✨ 新功能

- **原生 UIKit 实现**：
  - 新增 `DebugLoggerView.swift`，使用纯 UIKit (UITableView + UIView) 重写日志面板
  - 彻底移除对 SwiftUI 嵌入的依赖，消除所有手势冲突和布局兼容性问题
  - 性能更优，列表滚动更流畅，支持 iOS 13+ 所有环境
  - `DebugLoggerManager` 现直接管理原生 View，集成方式不变

- **UI 布局优化**：
  - 适配小屏幕设备，将时间/标签和内容分行显示
  - 增加日志条目间隔和分割线，提升可读性

- **智能边界修正**：
  - 面板展开或拖拽结束时，自动判断并修正位置
  - 考虑安全区域 (SafeArea)，避免被刘海屏或 Home Indicator 遮挡
  - 确保面板内容始终在屏幕可见范围内

- **智能 Window 跟随**：
  - UIKit 下 `DebugLoggerManager` 现在会自动监听 KeyWindow 变化
  - 当 KeyWindow 切换时，自动将默认日志面板迁移到新窗口
  - 自动过滤键盘等系统级窗口，确保日志面板始终附着在正确的应用窗口上

- **层级自动维护**：
  - 新增定时检查机制，确保日志面板始终处于窗口视图层级的最顶端，防止被新弹出的视图遮挡

- **UI 优化**：
  - UIKit 面板未展开时隐藏设置按钮，节省空间并保持界面简洁。展开时自动动画显示。

- **SwiftUI 日志面板增强**：
  - 同步 UIKit 版本的 UI 和逻辑
  - 优化 LogRowView 布局（双行显示 + 分割线）
  - 新增配置界面（最大日志数、高度占比）
  - 增加智能边界修正，防止面板拖出屏幕

- **配置功能**：
  - 新增配置按钮（齿轮图标），点击可在日志列表与配置界面间切换
  - 支持动态设置最大日志数量（默认 1000 条）
  - 支持动态调整展开后的屏幕占比（30%, 50%, 80%, 100%）

- **UIKit 项目支持**：
  - 提供 `DebugLoggerManager.shared.setup(in:)` 接口，支持添加到指定视图
  - 支持 `AppDelegate` 和 `SceneDelegate`
  - **灵活的实例管理**：
    - `setup(in:)`: 管理单例面板，支持在不同视图间移动（Re-parenting）
    - `create(in:)`: 新增工厂方法，支持创建多个独立的日志面板实例

- **智能日志滚动**：
  - iOS 14+ 支持自动滚动到底部
  - 用户滚动时自动暂停自动滚动
  - 新增"回到底部"悬浮按钮

### 🐛 问题修复

- **UIKit 集成架构重构**：
  - 废弃原有的 `UIWindow` 覆盖方案，改为更灵活的 `UIView` 嵌入方案
  - 新增 `setup(in: UIView?)` 接口，支持将面板添加到指定视图
  - 采用 **SwiftUI 内部手势 + UIKit 位置更新** 的混合方案，解决拖拽不灵敏和冲突问题
  - 实现双向通信，SwiftUI 负责内容渲染、大小计算和手势识别，UIKit 负责布局和位置更新
  - 完美解决遮挡 App 界面、无法拖拽、无法展开等兼容性问题
  - 兼容 iOS 13+ 纯代码和 Storyboard 项目

- **智能日志滚动优化**：

### 🔧 技术改进

- 添加 `ScrollOffsetPreferenceKey` 用于精确检测滚动位置
- 添加底部标记视图用于准确判断是否在底部
- 优化滚动逻辑，避免不必要的滚动操作
- 改进按钮交互体验和动画效果

---

## [1.2.0] - 2025-11-28

### 🔄 重构

- **统一代码源**: 删除 DebugeLogger 项目中的重复逻辑文件
  - 删除 `DebugeLogger/LogEntry.swift`
  - 删除 `DebugeLogger/LogManager.swift`
  - 删除 `DebugeLogger/DebugLogger.swift`
  - 删除 `DebugeLogger/DebugLoggerPanel.swift`
  
- **单一数据源**: 所有代码统一使用 `DebugLoggerKit` 文件夹
  - 避免代码重复和不一致
  - 更易于维护和更新
  - 示例项目更简洁清晰

### 📚 文档更新

- **新增** `XCODE_SETUP.md` - Xcode 项目配置说明
- **更新** README.md - 添加 Xcode 配置步骤

### 🐛 修复

- **iOS 13 兼容性**: ContentView.swift 使用 PreviewProvider 代替 #Preview 宏

### ✨ 优势

- ✅ 单一代码源，避免维护两份相同代码
- ✅ 更容易进行版本更新
- ✅ DebugLoggerKit 可完全独立分发
- ✅ 示例项目结构更清晰

---

## [1.1.0] - 2025-11-28

### 🎉 新增功能

- **DebugLoggerKit 独立文件夹**: 创建了独立的集成包，可直接拖拽到其他项目使用
- **拖拽集成方式**: 支持将整个 DebugLoggerKit 文件夹拖拽到 Xcode 项目中
- **iOS 13 支持**: 降低最低系统要求从 iOS 15.0 到 iOS 13.0

### 🐛 问题修复

- **修复拖拽闪烁**: 使用 `offset` 代替 `position` 实现拖拽，彻底解决闪烁问题
- **优化拖拽流畅度**: 改进拖拽算法，使用累加偏移量的方式
- **手势冲突**: 使用 `simultaneousGesture` 避免拖拽和点击手势冲突
- **点击误触**: 添加延迟重置 `isDragging` 状态，避免拖拽后立即触发点击

### ⚡ 性能优化

- **更流畅的动画**: 使用 `dampingFraction` 参数优化弹簧动画
- **更好的手势处理**: 改进手势识别逻辑

### 🔧 技术改进

- 使用 `@ObservedObject` 代替 `@StateObject` (iOS 13 兼容)
- 使用 `edgesIgnoringSafeArea` 代替 `ignoresSafeArea` (iOS 13 兼容)
- 使用 `onReceive` 代替 `onChange` (iOS 13 兼容)
- 使用传统 `PreviewProvider` 代替 `#Preview` 宏 (iOS 13 兼容)
- 添加 `@available(iOS 13.0, *)` 标记

### 📚 文档更新

- 更新所有文档中的系统要求说明
- 添加 DebugLoggerKit 集成指南
- 更新 README 添加拖拽集成方式
- 更新版本号到 1.1.0

### 📦 文件结构变化

新增文件：
- `DebugLoggerKit/` - 独立的集成包文件夹
  - `LogEntry.swift`
  - `LogManager.swift`
  - `DebugLoggerPanel.swift`
  - `DebugLogger.swift`
  - `README.md`

修改文件：
- `DebugeLogger/DebugLoggerPanel.swift` - 修复拖拽问题
- `README.md` - 更新系统要求和集成方式
- `QUICKSTART.md` - 更新系统要求
- `INTEGRATION_GUIDE.md` - 添加拖拽集成方式
- `PROJECT_SUMMARY.md` - 更新版本信息
- `使用说明.txt` - 更新功能说明

---

## [1.0.0] - 2025-11-28

### 🎉 首次发布

#### 核心功能

- ✅ 日志类型区分（信息/错误）
- ✅ 不同颜色标识（绿色/红色）
- ✅ 展开/折叠功能
- ✅ 悬浮拖拽
- ✅ 最大日志数量管理（默认1000条）
- ✅ 一键清空日志
- ✅ 自定义面板占屏幕百分比（默认50%）

#### API 设计

- ✅ `DLog()` - 普通日志打印
- ✅ `DLogError()` - 错误日志打印
- ✅ 支持多参数，类似系统 `print()`
- ✅ `DebugLogger.setMaxLogCount()` - 配置最大数量
- ✅ `DebugLogger.clearLogs()` - 清空日志
- ✅ `DebugLogger.logCount` - 获取日志数量

#### UI 特性

- ✅ 精确的时间戳（毫秒级）
- ✅ 自动滚动到最新日志
- ✅ 流畅的动画效果
- ✅ 响应式布局
- ✅ 黑色半透明背景
- ✅ 圆角和阴影设计

#### 文档

- ✅ README.md - 完整功能文档
- ✅ QUICKSTART.md - 快速上手指南
- ✅ INTEGRATION_GUIDE.md - 详细集成指南
- ✅ PROJECT_SUMMARY.md - 项目技术总结
- ✅ 使用说明.txt - 简明使用说明
- ✅ LICENSE - MIT 许可证

#### 技术栈

- Swift 5.9
- SwiftUI
- iOS 15.0+
- 单例模式
- 观察者模式
- 响应式编程

---

## 版本说明

版本号格式：`主版本号.次版本号.修订号`

- **主版本号**: 重大架构变更或不兼容的 API 变更
- **次版本号**: 新增功能，向后兼容
- **修订号**: Bug 修复和小改进

---

**维护者**: HYK-2  
**许可证**: MIT  
**项目地址**: DebugeLogger

