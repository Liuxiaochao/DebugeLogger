# DebugLogger

一个功能强大的 iOS 调试日志面板，使用 Swift 和 SwiftUI 开发，可轻松集成到任何 iOS 项目中。

![Swift](https://img.shields.io/badge/Swift-5.0+-orange.svg)
![Platform](https://img.shields.io/badge/platform-iOS%2013.0+-blue.svg)
![License](https://img.shields.io/badge/license-MIT-green.svg)

## ✨ 特性

- ✅ **双色日志区分** - 正常信息（绿色）和错误日志（红色）清晰标识
- ✅ **展开/折叠** - 支持面板展开和折叠，不遮挡主界面
- ✅ **丝滑拖拽** - 优化的拖拽体验，流畅无闪烁
- ✅ **日志数量管理** - 支持设置最大日志数量，默认 1000 条
- ✅ **一键清空** - 快速清空所有日志记录
- ✅ **自定义占比** - 支持设置面板占屏幕的百分比，默认 50%
- ✅ **简洁API** - 调用方式类似系统 `print()`，支持多参数
- ✅ **自动滚动** - 新日志自动滚动到可见区域
- ✅ **时间戳** - 每条日志带有精确的时间戳（毫秒级）
- ✅ **即拖即用** - DebugLoggerKit 文件夹可直接拖拽集成

## 📦 安装

### 方式一：拖拽 DebugLoggerKit 文件夹（推荐）

**最简单的集成方式！**

1. 在 Finder 中找到 `DebugLoggerKit` 文件夹
2. 将整个文件夹拖拽到你的 Xcode 项目中
3. 确保勾选 "Copy items if needed" 和 "Create groups"
4. 完成！

### 方式三：在 UIKit 项目中使用

1. 在 `AppDelegate` 或 `SceneDelegate` 中配置：

```swift
func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
    // ...
    
    #if DEBUG
    if #available(iOS 13.0, *) {
        DebugLoggerManager.shared.setup()
    }
    #endif
    
    return true
}
```

2. 像往常一样使用日志打印：
```swift
DLog("Hello from UIKit")
```

## 🚀 快速开始

### 0. Xcode 项目配置（示例项目）

如果你克隆了本项目并想运行示例，需要先在 Xcode 中添加 DebugLoggerKit 引用：

1. 打开 `DebugeLogger.xcodeproj`
2. 右键点击项目导航器中的 `DebugeLogger` 文件夹
3. 选择 "Add Files to DebugeLogger..."
4. 选择 `DebugLoggerKit` 文件夹
5. **不要**勾选 "Copy items if needed"
6. 勾选 "Create groups"
7. 点击 "Add"

详细步骤请查看 [XCODE_SETUP.md](XCODE_SETUP.md)

### 1. 添加日志面板到视图

在你的主视图中添加日志面板：

```swift
import SwiftUI

struct ContentView: View {
    var body: some View {
        ZStack {
            // 你的主界面内容
            YourMainView()
            
            // 添加日志面板（悬浮在最上层）
            DebugLoggerPanel(heightPercentage: 0.5)
        }
    }
}
```

### 2. 打印日志

使用简洁的全局函数打印日志：

```swift
// 打印普通信息日志
DLog("用户登录成功")
DLog("加载数据", "数量:", 100)
DLog("API响应时间:", 1.5, "秒")

// 打印错误日志
DLogError("网络连接失败")
DLogError("错误代码:", 404, "URL:", url)
```

### 3. 配置日志管理器

```swift
// 设置最大日志数量（默认 1000）
DebugLogger.setMaxLogCount(500)

// 清空所有日志
DebugLogger.clearLogs()

// 获取当前日志数量
let count = DebugLogger.logCount
```

## 📖 API 文档

### 全局函数

#### `DLog(_:separator:)`

打印普通信息日志，用法类似系统的 `print()`。

**参数：**
- `items`: 可变参数，要打印的内容
- `separator`: 分隔符，默认为空格

**示例：**
```swift
DLog("用户名:", username, "年龄:", age)
DLog("数据加载完成")
```

#### `DLogError(_:separator:)`

打印错误日志，用法类似系统的 `print()`。

**参数：**
- `items`: 可变参数，要打印的内容
- `separator`: 分隔符，默认为空格

**示例：**
```swift
DLogError("网络错误:", error.localizedDescription)
DLogError("解析失败")
```

### DebugLogger 配置

#### `setMaxLogCount(_:)`

设置最大日志数量。

**参数：**
- `count`: 最大日志条数

**示例：**
```swift
DebugLogger.setMaxLogCount(2000)
```

#### `clearLogs()`

清空所有日志。

**示例：**
```swift
DebugLogger.clearLogs()
```

#### `logCount`

获取当前日志数量（只读属性）。

**示例：**
```swift
let count = DebugLogger.logCount
print("当前有 \(count) 条日志")
```

### DebugLoggerPanel

日志面板UI组件。

#### 初始化

```swift
DebugLoggerPanel(heightPercentage: CGFloat = 0.5)
```

**参数：**
- `heightPercentage`: 面板占屏幕高度的百分比（0.1-0.9），默认 0.5（50%）

**示例：**
```swift
// 默认 50% 高度
DebugLoggerPanel()

// 自定义 30% 高度
DebugLoggerPanel(heightPercentage: 0.3)

// 自定义 70% 高度
DebugLoggerPanel(heightPercentage: 0.7)
```

## 🎨 使用场景

### 场景 1: 调试网络请求

```swift
func fetchUserData() {
    DLog("开始获取用户数据...")
    
    NetworkService.shared.fetchUser { result in
        switch result {
        case .success(let user):
            DLog("获取用户成功:", user.name, "ID:", user.id)
        case .failure(let error):
            DLogError("获取用户失败:", error.localizedDescription)
        }
    }
}
```

### 场景 2: 追踪应用生命周期

```swift
@main
struct MyApp: App {
    init() {
        DLog("应用初始化")
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    DLog("主视图显示")
                }
                .onDisappear {
                    DLog("主视图消失")
                }
        }
    }
}
```

### 场景 3: 调试数据处理

```swift
func processData(_ items: [Item]) {
    DLog("开始处理数据, 数量:", items.count)
    
    for (index, item) in items.enumerated() {
        if item.isValid {
            DLog("处理第", index + 1, "项:", item.name)
        } else {
            DLogError("数据无效:", item.name, "索引:", index)
        }
    }
    
    DLog("数据处理完成")
}
```

## 💡 最佳实践

1. **仅在 Debug 模式使用**
   ```swift
   #if DEBUG
   DebugLoggerPanel()
   #endif
   ```

2. **合理设置最大日志数量**
   ```swift
   // 根据需求调整，避免占用过多内存
   DebugLogger.setMaxLogCount(500)
   ```

3. **清晰的日志信息**
   ```swift
   // ✅ 好的做法
   DLog("网络请求成功 - URL:", url, "耗时:", duration, "ms")
   
   // ❌ 不推荐
   DLog("success")
   ```

4. **区分日志级别**
   ```swift
   // 使用 DLog 记录正常流程
   DLog("用户点击了按钮")
   
   // 使用 DLogError 记录错误和异常
   DLogError("登录失败:", error)
   ```

## 🎯 高级功能

### 自定义日志管理器

如果需要更高级的功能，可以直接使用 `LogManager`：

```swift
// 获取单例
let manager = LogManager.shared

// 直接添加日志
manager.info("这是一条信息")
manager.error("这是一条错误")

// 访问日志列表
let logs = manager.logs

// 设置最大数量
manager.maxLogCount = 2000

// 清空日志
manager.clear()
```

## 📝 注意事项

1. 日志面板会自动处理多线程安全问题
2. 新日志会自动滚动到可见区域
3. 超过最大数量时，会自动删除最早的日志
4. 拖拽功能仅在标题栏区域有效（展开状态）
5. 在 Release 模式下，可以选择性地移除日志功能

## 🛠 系统要求

- iOS 13.0+
- Swift 5.0+
- Xcode 11.0+

## 📄 许可证

MIT License

## 👨‍💻 作者

Created by HYK-2

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

## 📞 联系方式

如有问题或建议，欢迎联系。

---

**祝你调试愉快！ 🎉**

