# 快速上手指南

## 📦 项目结构

```
DebugeLogger/
├── DebugeLogger/
│   ├── LogEntry.swift          # 日志数据模型（日志类型、时间戳等）
│   ├── LogManager.swift        # 日志管理器（单例模式，管理所有日志）
│   ├── DebugLoggerPanel.swift  # 日志面板UI（展开/折叠/拖拽）
│   ├── DebugLogger.swift       # 全局API接口（DLog/DLogError）
│   ├── ContentView.swift       # 使用示例
│   └── DebugeLoggerApp.swift   # 应用入口
├── README.md                   # 完整文档
├── INTEGRATION_GUIDE.md        # 集成指南
├── LICENSE                     # MIT许可证
└── .gitignore                  # Git忽略文件
```

## 🚀 三步上手

### 1️⃣ 复制核心文件

将这 4 个文件复制到你的项目：
- `LogEntry.swift`
- `LogManager.swift`
- `DebugLoggerPanel.swift`
- `DebugLogger.swift`

### 2️⃣ 添加日志面板

```swift
import SwiftUI

struct ContentView: View {
    var body: some View {
        ZStack {
            // 你的内容
            Text("Hello, World!")
            
            // 添加日志面板
            DebugLoggerPanel()
        }
    }
}
```

### 3️⃣ 开始打印日志

```swift
// 普通日志
DLog("用户登录成功")

// 错误日志
DLogError("网络连接失败")

// 多参数
DLog("数据加载完成", "数量:", 100)
```

## 🎯 核心功能

| 功能 | 说明 | 使用方法 |
|------|------|---------|
| **日志类型** | 区分信息(绿色)和错误(红色) | `DLog()` / `DLogError()` |
| **展开/折叠** | 点击小面板展开，点击↓收起 | 点击面板 |
| **拖拽** | 调整面板位置 | 拖拽标题栏 |
| **最大数量** | 限制日志条数，默认1000 | `DebugLogger.setMaxLogCount(500)` |
| **清空日志** | 一键删除所有日志 | 点击"清空"按钮 或 `DebugLogger.clearLogs()` |
| **自定义高度** | 设置占屏幕百分比，默认50% | `DebugLoggerPanel(heightPercentage: 0.3)` |

## 📝 API 速查

```swift
// 打印日志
DLog("消息")                          // 单个参数
DLog("用户:", user, "年龄:", age)     // 多个参数

// 错误日志
DLogError("错误:", error)

// 配置
DebugLogger.setMaxLogCount(500)      // 设置最大数量
DebugLogger.clearLogs()              // 清空日志
let count = DebugLogger.logCount     // 获取日志数量

// UI组件
DebugLoggerPanel()                   // 默认50%高度
DebugLoggerPanel(heightPercentage: 0.3)  // 自定义30%高度
```

## 💡 实用示例

### 网络请求

```swift
func fetchData() async {
    DLog("开始请求数据...")
    do {
        let data = try await api.fetch()
        DLog("请求成功, 数据量:", data.count)
    } catch {
        DLogError("请求失败:", error.localizedDescription)
    }
}
```

### 视图生命周期

```swift
struct MyView: View {
    var body: some View {
        Text("Hello")
            .onAppear { DLog("视图显示") }
            .onDisappear { DLog("视图隐藏") }
    }
}
```

### 调试按钮点击

```swift
Button("登录") {
    DLog("用户点击登录按钮")
    login()
}
```

## ⚙️ 推荐配置

在应用入口配置：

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

在主视图中添加：

```swift
struct ContentView: View {
    var body: some View {
        ZStack {
            YourMainView()
            
            #if DEBUG
            DebugLoggerPanel(heightPercentage: 0.5)
            #endif
        }
    }
}
```

## 🎨 界面操作

### 折叠状态（小面板）
- 📱 显示：`调试日志` + 日志数量
- 🖱️ **点击**：展开面板
- ✋ **拖拽**：移动位置

### 展开状态（大面板）
- 📋 显示：完整日志列表
- 🖱️ **点击 ↓**：折叠面板
- ✋ **拖拽标题栏**：移动位置
- 🗑️ **点击"清空"**：删除所有日志
- 📜 **自动滚动**：新日志自动显示

## 📚 更多文档

- 📖 [完整文档](README.md) - 详细的功能说明和API文档
- 🔧 [集成指南](INTEGRATION_GUIDE.md) - 详细的集成步骤和最佳实践

## ✅ 系统要求

- iOS 13.0+
- Swift 5.0+
- Xcode 11.0+

## 📄 许可证

MIT License - 可自由用于个人和商业项目

---

**现在就开始调试你的iOS应用吧！** 🎉

