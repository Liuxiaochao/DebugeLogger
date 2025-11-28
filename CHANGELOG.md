# 更新日志

所有重要的项目更改都将记录在此文件中。

## [1.3.0] - 2025-11-28

### 🐛 问题修复

- **修复 iOS 13 兼容性问题**：
  - 解决 `LazyVStack` 和 `ScrollViewReader` 导致无法在 iOS 13 编译运行的问题
  - 针对 iOS 13 提供降级方案：使用 `VStack` 和普通 `ScrollView`
  - iOS 14+ 保持完整功能（懒加载、自动滚动）

- **修复日志面板无法展开问题**：
  - 恢复使用标准的 `onTapGesture` 处理点击展开
  - 移除 `DragGesture` 的 `minimumDistance: 0` 设置，避免拦截点击事件
  - 确保拖拽和点击操作互不干扰，恢复原生手势行为

- **修复拖拽闪烁问题**：
  - 分离 `dragOffset` 和 `panelOffset`，避免位置跳变
  - 拖拽时禁用动画（`isDragging ? nil : .spring`）
  - 使用 `minimumDistance: 0` 提高拖拽响应性
  - 改进拖拽手势处理逻辑，确保流畅体验

### ✨ 新功能

- **UIKit 项目支持**：
  - 新增 `DebugLogger.UIKit.swift`
  - 提供 `DebugLoggerManager.shared.setup()` 快速集成方法
  - 实现点击穿透的 `UIWindow`，不影响原有交互
  - 支持 `AppDelegate` 和 `SceneDelegate`

- **智能日志滚动**：
  - iOS 14+ 支持自动滚动到底部
  - 用户滚动时自动暂停自动滚动
  - 新增"回到底部"悬浮按钮

### 🐛 问题修复

- **UIKit 点击穿透优化**：
  - 修复了在 UIKit 项目中日志面板可能遮挡原有界面交互的问题
  - 修复了在 UIKit 项目中面板无法展开和拖拽的问题
  - 实现 SwiftUI 面板 Frame 实时同步到 `PassThroughWindow`，实现精确点击判定
  - 自动检测滚动位置是否在底部
  - **在底部时**：新日志自动滚动到底部显示
  - **不在底部时**：显示"滚动到底部"按钮，点击后滚动
  - 考虑用户拖拽状态：拖拽面板时禁用自动滚动
  - 考虑用户滚动状态：用户手动滚动时显示按钮
  - 使用 `simultaneousGesture` 避免手势冲突
  - 平滑的按钮显示/隐藏动画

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

