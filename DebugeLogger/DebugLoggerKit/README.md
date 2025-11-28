# DebugLoggerKit

一个即拖即用的 iOS 调试日志面板组件。

## 📦 快速集成

### 集成方式

**将整个 `DebugLoggerKit` 文件夹拖拽到你的 Xcode 项目中即可！**

1. 在 Finder 中找到 `DebugLoggerKit` 文件夹
2. 拖拽整个文件夹到你的 Xcode 项目中
3. 在弹出的对话框中：
   - ✅ 勾选 "Copy items if needed"
   - ✅ 勾选 "Create groups"
   - ✅ 选择你的 Target
4. 点击 "Finish"

完成！现在就可以使用了。

## 🚀 快速开始

### 1. 添加日志面板

在你的视图中添加日志面板：

```swift
import SwiftUI

struct ContentView: View {
    var body: some View {
        ZStack {
            // 你的主界面
            YourMainView()
            
            // 添加日志面板（悬浮在最上层）
            DebugLoggerPanel()
        }
    }
}
```

### 2. 打印日志

在代码中任意位置调用：

```swift
// 普通日志
DLog("用户登录成功")
DLog("加载数据完成", "数量:", 100)

// 错误日志
DLogError("网络连接失败")
DLogError("错误代码:", 404)
```

## ✨ 功能特性

- ✅ **双色日志** - 信息（绿色）和错误（红色）
- ✅ **展开/折叠** - 点击切换面板状态
- ✅ **丝滑拖拽** - 流畅的拖拽体验，无闪烁
- ✅ **最大数量** - 默认1000条，可自定义
- ✅ **一键清空** - 快速清空所有日志
- ✅ **自定义高度** - 默认50%，可调整
- ✅ **简洁API** - 类似系统print()
- ✅ **多参数支持** - 支持任意数量参数
- ✅ **自动滚动** - 新日志自动显示
- ✅ **iOS 13+** - 支持 iOS 13.0 及以上版本

## 📝 API 文档

### 全局函数

```swift
// 打印普通日志
DLog("消息内容")
DLog("用户:", username, "ID:", userId)

// 打印错误日志
DLogError("错误信息")
DLogError("错误代码:", error.code)
```

### 配置方法

```swift
// 设置最大日志数量
DebugLogger.setMaxLogCount(500)

// 清空所有日志
DebugLogger.clearLogs()

// 获取日志数量
let count = DebugLogger.logCount
```

### UI 组件

```swift
// 默认配置（50%高度）
DebugLoggerPanel()

// 自定义高度（30%）
DebugLoggerPanel(heightPercentage: 0.3)

// 自定义高度（70%）
DebugLoggerPanel(heightPercentage: 0.7)
```

## 💡 推荐配置

### 仅在 DEBUG 模式使用

```swift
struct ContentView: View {
    var body: some View {
        ZStack {
            YourMainView()
            
            #if DEBUG
            DebugLoggerPanel()
            #endif
        }
    }
}
```

### 应用启动时配置

```swift
@main
struct MyApp: App {
    init() {
        #if DEBUG
        DebugLogger.setMaxLogCount(1000)
        DLog("应用启动")
        #endif
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
```

## 📱 使用示例

### 网络请求调试

```swift
func fetchUserData() async {
    DLog("开始请求用户数据...")
    
    do {
        let user = try await api.fetchUser()
        DLog("请求成功 - 用户:", user.name, "ID:", user.id)
    } catch {
        DLogError("请求失败:", error.localizedDescription)
    }
}
```

### 视图生命周期追踪

```swift
struct ProfileView: View {
    var body: some View {
        Text("用户资料")
            .onAppear {
                DLog("ProfileView 显示")
            }
            .onDisappear {
                DLog("ProfileView 消失")
            }
    }
}
```

### 按钮点击追踪

```swift
Button("登录") {
    DLog("用户点击登录按钮")
    performLogin()
}
```

## 🎨 界面操作

### 折叠状态（小面板）
- 🖱️ **点击** - 展开面板
- ✋ **拖拽** - 移动到任意位置
- 📊 显示当前日志数量

### 展开状态（大面板）
- 🖱️ **点击↓** - 折叠面板
- ✋ **拖拽标题栏** - 移动面板
- 🗑️ **点击清空** - 删除所有日志
- 📜 **自动滚动** - 新日志自动显示

## 📋 文件说明

```
DebugLoggerKit/
├── LogEntry.swift          # 日志数据模型
├── LogManager.swift        # 日志管理器（单例）
├── DebugLoggerPanel.swift  # 日志面板UI组件
├── DebugLogger.swift       # 全局API接口
└── README.md               # 本文档
```

## ⚙️ 系统要求

- iOS 13.0+
- Swift 5.0+
- Xcode 11.0+

## 🔧 更新日志

### Version 1.1.0
- ✅ 修复拖拽闪烁问题
- ✅ 优化拖拽流畅度
- ✅ 降低系统要求到 iOS 13
- ✅ 改进拖拽手势处理
- ✅ 使用 offset 代替 position

### Version 1.0.0
- ✅ 初始版本发布
- ✅ 支持日志类型区分
- ✅ 支持展开/折叠
- ✅ 支持拖拽功能

## ⚠️ 注意事项

1. **仅在 DEBUG 模式使用** - 建议使用 `#if DEBUG` 包裹
2. **合理设置日志数量** - 根据需求调整 maxLogCount
3. **不要打印敏感信息** - 日志内容会显示在界面上
4. **及时清空日志** - 避免占用过多内存

## 📚 技术特点

- 单例模式管理日志
- ObservableObject 实现响应式更新
- 线程安全（主线程更新）
- 内存自动管理
- 流畅的拖拽手势
- 优雅的动画效果

## 📄 许可证

MIT License - 可自由用于个人和商业项目

---

**开始愉快的调试之旅吧！** 🎉

