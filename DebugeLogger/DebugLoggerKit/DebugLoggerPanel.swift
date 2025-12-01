//
//  DebugLoggerPanel.swift
//  DebugLoggerKit
//
//  Created by HYK-2 on 28/11/2025.
//

import SwiftUI

/// 日志面板UI组件
@available(iOS 13.0, *)
public struct DebugLoggerPanel: View {
    
    @ObservedObject private var logManager = LogManager.shared
    @State private var isExpanded: Bool = false
    @State private var panelOffset: CGSize = .zero
    @GestureState private var dragState = DragState.inactive
    @State private var isUserScrolling: Bool = false
    @State private var showScrollToBottomButton: Bool = false
    @State private var isShowingSettings: Bool = false
    @State private var currentHeightRatio: CGFloat = 0.5
    
    /// 拖拽状态枚举
    private enum DragState {
        case inactive
        case dragging(translation: CGSize)
        
        var translation: CGSize {
            switch self {
            case .inactive: return .zero
            case .dragging(let t): return t
            }
        }
        
        var isDragging: Bool {
            switch self {
            case .inactive: return false
            case .dragging: return true
            }
        }
    }
    
    private var isDragging: Bool { dragState.isDragging }
    private var dragOffset: CGSize { dragState.translation }
    
    /// 面板占屏幕的百分比（0.0-1.0），默认50%
    public var heightPercentage: CGFloat
    
    /// 运行模式
    public enum RunMode {
        case swiftUI // 独立运行模式，自带全屏容器、拖拽、定位
        case uiKit   // UIKit 集成模式，仅包含内容，依赖外部容器进行拖拽和定位
    }
    
    public var runMode: RunMode
    
    /// 面板大小变化回调（用于 UIKit 集成时的 Frame 更新）
    public var onSizeChange: ((CGSize) -> Void)?
    
    /// 拖拽回调（用于 UIKit 集成时的位置更新，返回增量）
    public var onDrag: ((CGSize) -> Void)?
    
    @State private var lastDragTranslation: CGSize = .zero
    
    /// 初始化
    /// - Parameter heightPercentage: 面板占屏幕的百分比，默认0.5（50%）
    /// - Parameter runMode: 运行模式，默认 .swiftUI
    /// - Parameter onSizeChange: 面板大小变化回调
    /// - Parameter onDrag: 拖拽回调
    public init(heightPercentage: CGFloat = 0.5, runMode: RunMode = .swiftUI, onSizeChange: ((CGSize) -> Void)? = nil, onDrag: ((CGSize) -> Void)? = nil) {
        let ratio = min(max(heightPercentage, 0.1), 0.9)
        self.heightPercentage = ratio
        self._currentHeightRatio = State(initialValue: ratio)
        self.runMode = runMode
        self.onSizeChange = onSizeChange
        self.onDrag = onDrag
    }
    
    public var body: some View {
        Group {
            if runMode == .swiftUI {
                swiftUIBody
            } else {
                uiKitBody
            }
        }
    }
    
    // MARK: - SwiftUI 模式（全屏容器）
    private var swiftUIBody: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                if isExpanded {
                    expandedPanel(geometry: geometry)
                        .frame(height: geometry.size.height * currentHeightRatio)
                } else {
                    collapsedPanel
                }
            }
            .background(Color.black.opacity(0.9))
            .cornerRadius(12)
            .shadow(radius: 10)
            .offset(x: panelOffset.width + dragOffset.width, 
                   y: panelOffset.height + dragOffset.height)
            .position(
                x: geometry.size.width / 2,
                y: isExpanded 
                    ? geometry.size.height - (geometry.size.height * currentHeightRatio / 2) - 20 
                    : geometry.size.height - 40
            )
            .animation(isDragging ? nil : .spring(response: 0.3, dampingFraction: 0.8), value: isExpanded)
            .animation(isDragging ? nil : .spring(response: 0.3, dampingFraction: 0.8), value: currentHeightRatio)
        }
        .edgesIgnoringSafeArea(.all)
    }
    
    // MARK: - UIKit 模式（纯内容）
    private var uiKitBody: some View {
        VStack(spacing: 0) {
            if isExpanded {
                // UIKit 模式下使用屏幕高度计算
                expandedPanel(geometry: nil)
                    .frame(height: UIScreen.main.bounds.height * currentHeightRatio)
            } else {
                collapsedPanel
            }
        }
        .background(Color.black.opacity(0.9))
        .cornerRadius(12)
        .shadow(radius: 10)
        .background(
            GeometryReader { geo in
                Color.clear
                    .preference(
                        key: ContentSizePreferenceKey.self,
                        value: geo.size
                    )
            }
        )
        .onPreferenceChange(ContentSizePreferenceKey.self) { size in
            DispatchQueue.main.async {
                self.onSizeChange?(size)
            }
        }
        // UIKit 模式下不需要内部拖拽手势，但为了防止手势冲突，可能需要明确让视图接收点击
        .contentShape(Rectangle()) 
    }
    
    // MARK: - UIKit 拖拽手势
    private var uiKitDragGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                let delta = CGSize(
                    width: value.translation.width - lastDragTranslation.width,
                    height: value.translation.height - lastDragTranslation.height
                )
                lastDragTranslation = value.translation
                DispatchQueue.main.async {
                    self.onDrag?(delta)
                }
            }
            .onEnded { _ in
                lastDragTranslation = .zero
            }
    }

    // MARK: - 折叠状态面板
    @ViewBuilder
    private var collapsedPanel: some View {
        let content = HStack {
            Image(systemName: "terminal.fill")
                .foregroundColor(.green)
            Text("调试日志")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
            Spacer()
            Text("\(logManager.logs.count)")
                .font(.system(size: 12))
                .foregroundColor(.gray)
            Image(systemName: "chevron.up")
                .foregroundColor(.white)
                .font(.system(size: 12))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .frame(width: 200)
        .contentShape(Rectangle())
        
        if runMode == .swiftUI {
            content
                .gesture(
                    DragGesture()
                        .updating($dragState) { value, state, _ in
                            state = .dragging(translation: value.translation)
                        }
                        .onEnded { value in
                            panelOffset = CGSize(
                                width: panelOffset.width + value.translation.width,
                                height: panelOffset.height + value.translation.height
                            )
                        }
                )
                .onTapGesture {
                    if !isDragging {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            isExpanded = true
                        }
                    }
                }
        } else {
            content
                .gesture(uiKitDragGesture)
                .onTapGesture {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        isExpanded = true
                    }
                }
        }
    }
    
    // MARK: - 展开状态面板
    private func expandedPanel(geometry: GeometryProxy?) -> some View {
        let width = geometry?.size.width ?? UIScreen.main.bounds.width
        
        return VStack(spacing: 0) {
            // 标题栏（可拖拽）
            titleBar
                .contentShape(Rectangle())
                .gesture(
                    runMode == .swiftUI ? 
                    DragGesture()
                        .updating($dragState) { value, state, _ in
                            state = .dragging(translation: value.translation)
                        }
                        .onEnded { value in
                            panelOffset = CGSize(
                                width: panelOffset.width + value.translation.width,
                                height: panelOffset.height + value.translation.height
                            )
                            if let geo = geometry {
                                correctPosition(geometry: geo)
                            }
                        }
                    : nil
                )
                // 在 UIKit 模式下单独应用手势，避免类型不匹配
                .simultaneousGesture(
                    runMode == .uiKit ? uiKitDragGesture : nil
                )
            
            if isShowingSettings {
                LoggerSettingsView(currentHeightRatio: $currentHeightRatio)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.black.opacity(0.8))
            } else {
                // 日志列表
                logList
                
                // 底部工具栏
                bottomToolbar
            }
        }
        .frame(width: width * 0.9)
    }
    
    // MARK: - 标题栏
    private var titleBar: some View {
        HStack {
            Image(systemName: "terminal.fill")
                .foregroundColor(.green)
            Text("调试日志")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
            Spacer()
            Text("\(logManager.logs.count)/\(logManager.maxLogCount)")
                .font(.system(size: 12))
                .foregroundColor(.gray)
            
            // 设置按钮
            Button(action: {
                withAnimation {
                    isShowingSettings.toggle()
                }
            }) {
                Image(systemName: "gearshape")
                    .foregroundColor(.white)
                    .font(.system(size: 14))
                    .padding(8)
            }
            
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    isExpanded = false
                    isShowingSettings = false
                }
            }) {
                Image(systemName: "chevron.down")
                    .foregroundColor(.white)
                    .font(.system(size: 14))
                    .padding(8)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.black.opacity(0.3))
    }
    
    // MARK: - 边界修正
    private func correctPosition(geometry: GeometryProxy) {
        // 计算面板尺寸
        let panelWidth = geometry.size.width * 0.9
        let panelHeight = isExpanded ? geometry.size.height * currentHeightRatio : 40
        
        // 初始位置（未偏移前）
        let initialX = geometry.size.width / 2
        // 注意：position 的 y 计算逻辑需与 body 中一致
        let initialY = isExpanded 
            ? geometry.size.height - (geometry.size.height * currentHeightRatio / 2) - 20 
            : geometry.size.height - 40
        
        // 当前中心点
        var currentX = initialX + panelOffset.width
        var currentY = initialY + panelOffset.height
        
        // 边界（考虑 Safe Area）
        let safeArea = geometry.safeAreaInsets
        let margin: CGFloat = 8
        
        // 计算允许的中心点范围
        let minX = safeArea.leading + margin + panelWidth / 2
        let maxX = geometry.size.width - safeArea.trailing - margin - panelWidth / 2
        
        // 对于 Y 轴，如果不完全在 Safe Area 内也至少要保证大部分可见
        // 这里限制顶部不低于 safeArea.top，底部不高于 safeArea.bottom
        let minY = safeArea.top + margin + panelHeight / 2
        let maxY = geometry.size.height - safeArea.bottom - margin - panelHeight / 2
        
        // 修正
        if currentX < minX { currentX = minX }
        if currentX > maxX { currentX = maxX }
        if currentY < minY { currentY = minY }
        if currentY > maxY { currentY = maxY }
        
        // 反推 offset
        let newOffsetX = currentX - initialX
        let newOffsetY = currentY - initialY
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            panelOffset = CGSize(width: newOffsetX, height: newOffsetY)
        }
    }
    
    // MARK: - 日志列表
    private var logList: some View {
        Group {
            if #available(iOS 14.0, *) {
                modernLogList
            } else {
                legacyLogList
            }
        }
    }
    
    @available(iOS 14.0, *)
    private var modernLogList: some View {
        ZStack(alignment: .bottomTrailing) {
            ScrollViewReader { proxy in
                ZStack(alignment: .bottomTrailing) {
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 4) {
                            ForEach(logManager.logs) { log in
                                LogRowView(log: log)
                                    .id(log.id)
                            }
                            
                            // 底部标记视图，用于检测是否在底部
                            Color.clear
                                .frame(height: 1)
                                .id("bottomMarker")
                        }
                        .padding(8)
                        .background(
                            GeometryReader { scrollGeometry in
                                Color.clear
                                    .preference(
                                        key: ScrollOffsetPreferenceKey.self,
                                        value: scrollGeometry.frame(in: .named("scroll")).minY
                                    )
                            }
                        )
                    }
                    .coordinateSpace(name: "scroll")
                    .onPreferenceChange(ScrollOffsetPreferenceKey.self) { offset in
                        // 检测是否在底部（容差20像素，考虑padding）
                        let isAtBottom = offset > -20
                        if !isUserScrolling {
                            showScrollToBottomButton = !isAtBottom
                        }
                    }
                    .simultaneousGesture(
                        DragGesture()
                            .onChanged { _ in
                                isUserScrolling = true
                                showScrollToBottomButton = true
                            }
                            .onEnded { _ in
                                // 延迟重置，给用户时间完成滚动
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                    isUserScrolling = false
                                }
                            }
                    )
                    .onReceive(logManager.$logs) { logs in
                        // 只有在用户没有滚动且不在拖拽状态时才自动滚动
                        if !isUserScrolling && !isDragging, let lastLog = logs.last {
                            // 延迟一点，确保视图已更新
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                if !isUserScrolling && !isDragging {
                                    withAnimation(.easeOut(duration: 0.2)) {
                                        proxy.scrollTo(lastLog.id, anchor: .bottom)
                                    }
                                    // 滚动后隐藏按钮
                                    showScrollToBottomButton = false
                                }
                            }
                        }
                    }
                    
                    // 滚动到底部按钮
                    if showScrollToBottomButton && !isDragging {
                        scrollToBottomButton(proxy: proxy)
                    }
                }
            }
        }
    }
    
    @available(iOS 14.0, *)
    private func scrollToBottomButton(proxy: ScrollViewProxy) -> some View {
        Button(action: {
            isUserScrolling = false
            if let lastLog = logManager.logs.last {
                withAnimation(.easeOut(duration: 0.3)) {
                    proxy.scrollTo(lastLog.id, anchor: .bottom)
                }
            }
            // 延迟隐藏按钮，确保滚动完成
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                showScrollToBottomButton = false
            }
        }) {
            HStack(spacing: 4) {
                Image(systemName: "arrow.down.circle.fill")
                    .font(.system(size: 16))
                Text("底部")
                    .font(.system(size: 12, weight: .semibold))
            }
            .foregroundColor(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.blue.opacity(0.8))
            .cornerRadius(20)
            .shadow(radius: 4)
        }
        .padding(16)
        .transition(.move(edge: .bottom).combined(with: .opacity))
        .animation(.spring(response: 0.3), value: showScrollToBottomButton)
    }
    
    private var legacyLogList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 4) {
                ForEach(logManager.logs) { log in
                    LogRowView(log: log)
                        .id(log.id)
                }
            }
            .padding(8)
        }
    }
    
    // MARK: - 底部工具栏
    private var bottomToolbar: some View {
        HStack {
            Spacer()
            Button(action: {
                withAnimation {
                    logManager.clear()
                    showScrollToBottomButton = false
                }
            }) {
                HStack(spacing: 4) {
                    Image(systemName: "trash")
                    Text("清空")
                }
                .font(.system(size: 13))
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.red.opacity(0.7))
                .cornerRadius(6)
            }
        }
        .padding(12)
        .background(Color.black.opacity(0.3))
    }
}

// MARK: - 滚动位置偏好键
@available(iOS 13.0, *)
struct ScrollOffsetPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

// MARK: - 内容大小偏好键
@available(iOS 13.0, *)
struct ContentSizePreferenceKey: PreferenceKey {
    static var defaultValue: CGSize = .zero
    static func reduce(value: inout CGSize, nextValue: () -> CGSize) {
        value = nextValue()
    }
}

// MARK: - 面板 Frame 偏好键 (Legacy, kept for reference if needed, but replaced by ContentSize for UIKit mode)
@available(iOS 13.0, *)
struct PanelFramePreferenceKey: PreferenceKey {
    static var defaultValue: CGRect = .zero
    static func reduce(value: inout CGRect, nextValue: () -> CGRect) {
        value = nextValue()
    }
}

// MARK: - 日志行视图
@available(iOS 13.0, *)
struct LogRowView: View {
    let log: LogEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            // 第一行：时间和类型
            HStack(spacing: 8) {
                Text(log.timeString)
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(.gray)
                
                Text(log.type.label)
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundColor(log.type.color)
            }
            
            // 第二行：消息内容
            Text(log.message)
                .font(.system(size: 12, design: .monospaced))
                .foregroundColor(.white)
                .fixedSize(horizontal: false, vertical: true)
                .lineLimit(nil)
            
            // 分割线
            Rectangle()
                .fill(Color.white.opacity(0.1))
                .frame(height: 0.5)
                .padding(.top, 4)
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 8)
        .background(
            RoundedRectangle(cornerRadius: 4)
                .fill(log.type == .error ? Color.red.opacity(0.1) : Color.clear)
        )
    }
}

// MARK: - 设置视图
@available(iOS 13.0, *)
struct LoggerSettingsView: View {
    @Binding var currentHeightRatio: CGFloat
    @ObservedObject private var logManager = LogManager.shared
    @State private var maxCountString: String = ""
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("设置")
                .font(.headline)
                .foregroundColor(.white)
                .padding(.top, 20)
            
            // 最大日志数设置
            VStack(alignment: .leading, spacing: 8) {
                Text("最大日志数")
                    .font(.system(size: 14))
                    .foregroundColor(.white)
                
                HStack {
                    TextField("数量", text: $maxCountString, onCommit: {
                        updateMaxCount()
                    })
                    .keyboardType(.numberPad)
                    .padding(8)
                    .background(Color(white: 0.2))
                    .cornerRadius(4)
                    .foregroundColor(.white)
                    
                    Button("应用") {
                        updateMaxCount()
                        UIApplication.shared.endEditing()
                    }
                    .font(.system(size: 14))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.blue.opacity(0.7))
                    .cornerRadius(4)
                    .foregroundColor(.white)
                }
            }
            
            // 高度占比设置
            VStack(alignment: .leading, spacing: 8) {
                Text("高度占比")
                    .font(.system(size: 14))
                    .foregroundColor(.white)
                
                Picker("高度占比", selection: $currentHeightRatio) {
                    Text("30%").tag(CGFloat(0.3))
                    Text("50%").tag(CGFloat(0.5))
                    Text("80%").tag(CGFloat(0.8))
                    Text("100%").tag(CGFloat(0.95))
                }
                .pickerStyle(SegmentedPickerStyle())
                .background(Color(white: 0.2))
                .cornerRadius(4)
            }
            
            Spacer()
        }
        .padding()
        .onAppear {
            maxCountString = "\(logManager.maxLogCount)"
        }
    }
    
    private func updateMaxCount() {
        if let count = Int(maxCountString) {
            logManager.maxLogCount = count
        } else {
            maxCountString = "\(logManager.maxLogCount)"
        }
    }
}

extension UIApplication {
    func endEditing() {
        sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}


// MARK: - 预览
#if DEBUG
@available(iOS 13.0, *)
struct DebugLoggerPanel_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            Color.blue.opacity(0.3)
                .edgesIgnoringSafeArea(.all)
            
            DebugLoggerPanel()
                .onAppear {
                    // 添加一些测试日志
                    LogManager.shared.info("应用启动成功")
                    LogManager.shared.info("初始化配置...")
                    LogManager.shared.error("网络连接失败")
                    LogManager.shared.info("正在重试...")
                    LogManager.shared.info("连接成功")
                }
        }
    }
}
#endif
