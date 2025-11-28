# DebugLogger 集成指南

本文档说明如何将 DebugLogger 集成到你现有的 iOS 项目中。

## 🎯 集成步骤

### 步骤 1: 复制源文件

**方式一：拖拽整个文件夹（推荐）**

1. 在 Finder 中找到 `DebugLoggerKit` 文件夹
2. 将整个文件夹拖拽到你的 Xcode 项目中
3. 确保勾选 "Copy items if needed" 和 "Create groups"
4. 点击 "Finish"

**方式二：手动添加文件**

将 `DebugLoggerKit` 文件夹中的 4 个核心文件添加到你的项目：

```
DebugLoggerKit/
├── LogEntry.swift          # 日志数据模型
├── LogManager.swift        # 日志管理器
├── DebugLoggerPanel.swift  # 日志面板UI组件
├── DebugLogger.swift       # 全局API接口
└── DebugLogger.UIKit.swift # UIKit集成支持
```

**操作方法：**

1. 在 Xcode 中右键点击你的项目文件夹
2. 选择 "Add Files to [ProjectName]..."
3. 选中上述 4 个文件
4. 确保勾选 "Copy items if needed"
5. 点击 "Add"

### 步骤 2: 在主视图中添加日志面板

在你的应用入口或需要显示日志面板的视图中添加：

```swift
import SwiftUI

struct YourContentView: View {
    var body: some View {
        ZStack {
            // 你的原有内容
            VStack {
                Text("你的应用界面")
                // ... 其他视图
            }
            
            // 添加日志面板（悬浮在最上层）
            #if DEBUG
            DebugLoggerPanel(heightPercentage: 0.5)
            #endif
        }
    }
}
```

> 💡 **建议**: 使用 `#if DEBUG` 条件编译，确保只在调试模式下显示日志面板。

### 步骤 3: 开始使用日志功能

在你的代码中任意位置调用：

```swift
// 打印普通信息
DLog("用户登录成功")
DLog("数据加载完成, 数量:", items.count)

// 打印错误信息
DLogError("网络请求失败:", error.localizedDescription)
DLogError("解析错误")
```

## 🏗 UIKit 项目集成

对于旧的 UIKit 项目，我们提供了专门的 `DebugLoggerManager` 来简化集成。

### 1. 初始化

在 `AppDelegate.swift` 的 `didFinishLaunchingWithOptions` 方法中添加：

```swift
func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
    // ... 其他代码 ...
    
    // 初始化日志面板
    #if DEBUG
    if #available(iOS 13.0, *) {
        DebugLoggerManager.shared.setup()
    }
    #endif
    
    return true
}
```

如果你的项目使用了 `SceneDelegate`，也可以在 `scene(_:willConnectTo:options:)` 中初始化，并传入 `windowScene`：

```swift
func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
    guard let windowScene = (scene as? UIWindowScene) else { return }
    
    // ...
    
    #if DEBUG
    DebugLoggerManager.shared.setup(in: windowScene)
    #endif
}
```

### 2. 使用日志

在任何 ViewController 或类中：

```swift
class MyViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        DLog("视图加载完成")
    }
    
    @IBAction func buttonTapped(_ sender: Any) {
        DLogError("按钮被点击")
    }
}
```

### 3. 原理说明

`DebugLoggerManager` 会创建一个独立的、层级最高的 `UIWindow` (PassThroughWindow) 来显示日志面板。这个 Window 支持点击穿透，不会影响你原有 App 的交互。

## 🔧 配置选项

### 设置最大日志数量

在应用启动时配置：

```swift
@main
struct YourApp: App {
    init() {
        DebugLogger.setMaxLogCount(500) // 设置为500条
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
```

### 自定义面板高度

调整日志面板占屏幕的比例：

```swift
// 占屏幕 30%
DebugLoggerPanel(heightPercentage: 0.3)

// 占屏幕 60%
DebugLoggerPanel(heightPercentage: 0.6)

// 默认 50%
DebugLoggerPanel()
```

## 📱 完整示例

```swift
import SwiftUI

@main
struct MyApp: App {
    init() {
        // 配置日志
        DebugLogger.setMaxLogCount(1000)
        DLog("应用启动")
    }
    
    var body: some Scene {
        WindowGroup {
            MainView()
        }
    }
}

struct MainView: View {
    var body: some View {
        ZStack {
            NavigationView {
                VStack {
                    Text("我的应用")
                    Button("测试日志") {
                        DLog("按钮被点击")
                    }
                }
                .navigationTitle("首页")
            }
            
            // 集成日志面板
            #if DEBUG
            DebugLoggerPanel()
            #endif
        }
    }
}
```

## ⚙️ 高级用法

### 在网络请求中使用

```swift
class NetworkManager {
    func fetchData() async throws -> [Item] {
        DLog("开始网络请求...")
        
        do {
            let data = try await URLSession.shared.data(from: url)
            DLog("请求成功, 数据大小:", data.count, "bytes")
            return parseData(data)
        } catch {
            DLogError("网络请求失败:", error.localizedDescription)
            throw error
        }
    }
}
```

### 在视图生命周期中使用

```swift
struct ProfileView: View {
    var body: some View {
        Text("用户资料")
            .onAppear {
                DLog("ProfileView 显示")
            }
            .onDisappear {
                DLog("ProfileView 隐藏")
            }
    }
}
```

### 追踪数据变化

```swift
class UserViewModel: ObservableObject {
    @Published var username: String = "" {
        didSet {
            DLog("用户名变更:", oldValue, "->", username)
        }
    }
    
    @Published var isLoggedIn: Bool = false {
        didSet {
            if isLoggedIn {
                DLog("用户已登录")
            } else {
                DLog("用户已登出")
            }
        }
    }
}
```

## 🎨 UI 交互说明

### 折叠状态
- 点击小面板展开
- 拖拽可调整位置
- 显示当前日志数量

### 展开状态
- 点击向下箭头收起
- 拖拽标题栏可移动
- 查看完整日志列表
- 点击"清空"按钮删除所有日志
- 自动滚动到最新日志

## ⚠️ 注意事项

1. **只在 Debug 模式使用**: 建议使用 `#if DEBUG` 包裹日志面板，避免在 Release 版本中显示

2. **合理设置日志数量**: 根据实际需求设置 `maxLogCount`，避免占用过多内存

3. **日志内容清晰**: 写清晰明确的日志信息，便于调试

4. **线程安全**: LogManager 已处理多线程安全，可在任意线程调用

## 🐛 故障排除

### 问题: 日志面板不显示

**解决方法:**
- 确保 ZStack 中日志面板在最后添加（最上层）
- 检查是否在 Release 模式（如果使用了 `#if DEBUG`）

### 问题: 日志不更新

**解决方法:**
- 确保使用了 `@StateObject` 或 `@ObservedObject`
- 检查 LogManager 是否正常工作

### 问题: 拖拽不灵敏

**解决方法:**
- 展开状态下只在标题栏区域可拖拽
- 检查是否有其他手势冲突

## 📚 更多信息

查看 [README.md](README.md) 了解完整的 API 文档和功能说明。

## 💡 最佳实践

1. 在应用入口配置日志参数
2. 使用 DEBUG 条件编译
3. 为重要流程添加日志
4. 区分使用 DLog 和 DLogError
5. 及时清空旧日志

---

**祝你集成顺利！如有问题欢迎反馈。** 🚀

