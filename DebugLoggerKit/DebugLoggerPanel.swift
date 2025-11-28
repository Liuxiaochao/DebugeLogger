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
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero
    @State private var isDragging: Bool = false
    
    /// 面板占屏幕的百分比（0.0-1.0），默认50%
    public var heightPercentage: CGFloat
    
    /// 初始化
    /// - Parameter heightPercentage: 面板占屏幕的百分比，默认0.5（50%）
    public init(heightPercentage: CGFloat = 0.5) {
        self.heightPercentage = min(max(heightPercentage, 0.1), 0.9)
    }
    
    public var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                if isExpanded {
                    // 展开状态 - 显示完整面板
                    expandedPanel(geometry: geometry)
                        .frame(height: geometry.size.height * heightPercentage)
                } else {
                    // 折叠状态 - 仅显示标题栏
                    collapsedPanel
                }
            }
            .background(Color.black.opacity(0.9))
            .cornerRadius(12)
            .shadow(radius: 10)
            .offset(x: offset.width, y: offset.height)
            .position(
                x: geometry.size.width / 2,
                y: isExpanded 
                    ? geometry.size.height - (geometry.size.height * heightPercentage / 2) - 20 
                    : geometry.size.height - 40
            )
            .animation(.spring(response: 0.3, dampingFraction: 0.8), value: isExpanded)
        }
        .edgesIgnoringSafeArea(.all)
    }
    
    // MARK: - 折叠状态面板
    private var collapsedPanel: some View {
        HStack {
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
        .simultaneousGesture(
            DragGesture()
                .onChanged { value in
                    isDragging = true
                    offset = CGSize(
                        width: lastOffset.width + value.translation.width,
                        height: lastOffset.height + value.translation.height
                    )
                }
                .onEnded { _ in
                    lastOffset = offset
                    // 延迟重置isDragging，避免立即触发点击
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        isDragging = false
                    }
                }
        )
        .onTapGesture {
            if !isDragging {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    isExpanded = true
                }
            }
        }
    }
    
    // MARK: - 展开状态面板
    private func expandedPanel(geometry: GeometryProxy) -> some View {
        VStack(spacing: 0) {
            // 标题栏（可拖拽）
            titleBar
                .contentShape(Rectangle())
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            isDragging = true
                            offset = CGSize(
                                width: lastOffset.width + value.translation.width,
                                height: lastOffset.height + value.translation.height
                            )
                        }
                        .onEnded { _ in
                            lastOffset = offset
                            isDragging = false
                        }
                )
            
            // 日志列表
            logList
            
            // 底部工具栏
            bottomToolbar
        }
        .frame(width: geometry.size.width * 0.9)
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
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    isExpanded = false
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
    
    // MARK: - 日志列表
    private var logList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 4) {
                    ForEach(logManager.logs) { log in
                        LogRowView(log: log)
                            .id(log.id)
                    }
                }
                .padding(8)
            }
            .onReceive(logManager.$logs) { logs in
                // 自动滚动到最新日志
                if let lastLog = logs.last {
                    withAnimation {
                        proxy.scrollTo(lastLog.id, anchor: .bottom)
                    }
                }
            }
        }
    }
    
    // MARK: - 底部工具栏
    private var bottomToolbar: some View {
        HStack {
            Spacer()
            Button(action: {
                withAnimation {
                    logManager.clear()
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

// MARK: - 日志行视图
@available(iOS 13.0, *)
struct LogRowView: View {
    let log: LogEntry
    
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            // 时间戳
            Text(log.timeString)
                .font(.system(size: 10, design: .monospaced))
                .foregroundColor(.gray)
                .frame(width: 80, alignment: .leading)
            
            // 日志类型标签
            Text(log.type.label)
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .foregroundColor(log.type.color)
                .frame(width: 60, alignment: .leading)
            
            // 日志消息
            Text(log.message)
                .font(.system(size: 11, design: .monospaced))
                .foregroundColor(.white)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 2)
        .padding(.horizontal, 8)
        .background(
            RoundedRectangle(cornerRadius: 4)
                .fill(log.type == .error ? Color.red.opacity(0.1) : Color.clear)
        )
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

