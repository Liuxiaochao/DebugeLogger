# Xcode 项目配置说明

## 📋 项目结构调整说明

本项目已经过优化，现在使用统一的 **DebugLoggerKit** 作为代码源。

### 🔄 变更内容

**已删除的重复文件**：
- ❌ `DebugeLogger/LogEntry.swift`
- ❌ `DebugeLogger/LogManager.swift`
- ❌ `DebugeLogger/DebugLogger.swift`
- ❌ `DebugeLogger/DebugLoggerPanel.swift`

**统一使用**：
- ✅ `DebugLoggerKit/` 文件夹中的所有文件

## 🔧 Xcode 配置步骤

### 方法一：通过 Xcode 添加文件引用（推荐）

1. **打开 Xcode 项目**
   - 双击 `DebugeLogger.xcodeproj` 打开项目

2. **添加 DebugLoggerKit 文件夹引用**
   - 在 Xcode 左侧项目导航器中，右键点击 `DebugeLogger` 文件夹
   - 选择 "Add Files to DebugeLogger..."
   
3. **选择 DebugLoggerKit 文件夹**
   - 在弹出的文件选择器中，找到并选择 `DebugLoggerKit` 文件夹
   - **重要配置**：
     - ❌ **不要**勾选 "Copy items if needed"（避免重复）
     - ✅ **勾选** "Create groups"
     - ✅ **勾选** Target: DebugeLogger
   
4. **点击 "Add"**
   - DebugLoggerKit 文件夹会以蓝色文件夹图标显示在项目中
   - 这表示它是一个文件夹引用，指向实际的 DebugLoggerKit 目录

5. **验证**
   - 在项目导航器中应该能看到：
     ```
     DebugeLogger
     ├── DebugeLogger
     │   ├── DebugeLoggerApp.swift
     │   ├── ContentView.swift
     │   └── Assets.xcassets
     └── DebugLoggerKit (蓝色文件夹)
         ├── LogEntry.swift
         ├── LogManager.swift
         ├── DebugLoggerPanel.swift
         ├── DebugLogger.swift
         └── README.md
     ```

6. **构建项目**
   - 按 ⌘B 或选择 Product > Build
   - 确保没有编译错误

7. **运行项目**
   - 按 ⌘R 或点击运行按钮
   - 测试日志面板功能

### 方法二：手动编辑项目文件（高级）

如果方法一不起作用，可以手动编辑：

1. **关闭 Xcode**

2. **编辑 project.pbxproj**
   ```bash
   cd DebugeLogger.xcodeproj
   # 备份
   cp project.pbxproj project.pbxproj.backup
   # 编辑文件，添加 DebugLoggerKit 文件夹引用
   ```

3. **重新打开 Xcode**

## ✅ 验证步骤

### 1. 检查文件引用
- 在 Xcode 项目导航器中，应该能看到 DebugLoggerKit 文件夹
- 点击文件夹中的文件，应该能正常打开查看

### 2. 检查编译
```bash
cd /path/to/DebugeLogger
xcodebuild -project DebugeLogger.xcodeproj -scheme DebugeLogger build
```

### 3. 测试功能
- 运行项目
- 点击界面上的按钮
- 查看日志面板是否正常工作
- 测试拖拽功能
- 测试展开/折叠功能

## 🐛 常见问题

### Q1: 编译错误 "No such module"

**原因**: DebugLoggerKit 文件未正确添加到项目

**解决**:
1. 检查 DebugLoggerKit 文件夹是否在项目导航器中
2. 检查文件是否添加到 Target
3. 重新添加 DebugLoggerKit 文件夹引用

### Q2: 找不到 DLog 函数

**原因**: DebugLogger.swift 未被编译

**解决**:
1. 选中 DebugLogger.swift 文件
2. 在右侧 File Inspector 中，检查 "Target Membership"
3. 确保勾选了 DebugeLogger target

### Q3: 运行时崩溃

**原因**: 可能是文件引用路径问题

**解决**:
1. 清理项目：Product > Clean Build Folder (⇧⌘K)
2. 删除 DerivedData：
   ```bash
   rm -rf ~/Library/Developer/Xcode/DerivedData
   ```
3. 重新构建项目

### Q4: DebugLoggerKit 显示为红色

**原因**: 文件夹路径不正确

**解决**:
1. 在 Finder 中确认 DebugLoggerKit 文件夹确实存在于项目根目录
2. 在 Xcode 中删除 DebugLoggerKit 引用（不删除文件）
3. 重新按照方法一添加引用

## 📦 项目结构

```
DebugeLogger/
├── DebugeLogger.xcodeproj/          # Xcode 项目文件
├── DebugeLogger/                     # 示例项目代码
│   ├── DebugeLoggerApp.swift        # 应用入口
│   ├── ContentView.swift            # 示例界面
│   └── Assets.xcassets/             # 资源文件
│
├── DebugLoggerKit/                   # 核心组件（独立）
│   ├── LogEntry.swift               # 日志模型
│   ├── LogManager.swift             # 日志管理器
│   ├── DebugLoggerPanel.swift       # UI面板
│   ├── DebugLogger.swift            # API接口
│   └── README.md                    # 组件文档
│
└── 文档/
    ├── README.md
    ├── QUICKSTART.md
    └── ...
```

## 💡 使用建议

1. **开发调试**
   - 直接在 DebugLoggerKit 文件夹中修改代码
   - 修改会立即反映在示例项目中

2. **集成到其他项目**
   - 将整个 DebugLoggerKit 文件夹拖拽到其他项目
   - 勾选 "Copy items if needed"

3. **版本控制**
   - DebugLoggerKit 作为独立模块管理
   - 可以方便地更新和分发

## 📞 需要帮助？

如果遇到问题：
1. 检查 Xcode 版本（建议 11.0+）
2. 清理并重新构建项目
3. 查看 CHANGELOG.md 了解最新变更
4. 参考 QUICKSTART.md 快速上手指南

---

**配置完成后，享受流畅的调试体验吧！** 🎉

