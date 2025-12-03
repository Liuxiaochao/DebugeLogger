//
//  DebugLogger.UIKit.swift
//  DebugLoggerKit
//
//  Created by HYK-2 on 28/11/2025.
//

import UIKit

/// 用于 UIKit 项目的日志管理器
@available(iOS 13.0, *)
public class DebugLoggerManager {
    
    /// 单例
    public static let shared = DebugLoggerManager()
    
    /// 默认的单例日志面板
    public private(set) var defaultPanel: DebugLoggerView?
    
    private var keepToFrontTimer: Timer?
    
    private init() {
        setupWindowObserver()
        startKeepToFrontTimer()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
        keepToFrontTimer?.invalidate()
    }
    
    private func setupWindowObserver() {
        NotificationCenter.default.addObserver(self, selector: #selector(windowDidBecomeKey(_:)), name: UIWindow.didBecomeKeyNotification, object: nil)
    }
    
    private func startKeepToFrontTimer() {
        keepToFrontTimer?.invalidate()
        // 每 2.0 秒检查一次，确保面板在最上层
        keepToFrontTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            self?.checkAndBringToFront()
        }
    }
    
    private func checkAndBringToFront() {
        guard let panel = defaultPanel, let superview = panel.superview else { return }
        
        // 只有当面板是依附在 Window 上，且未隐藏时，才强制最前
        // 如果依附在普通 View 上，遵循普通 View 的层级规则，尽量不干扰
        if !(superview is UIWindow) || panel.isHidden {
            return
        }
        
        if superview.subviews.last != panel {
            superview.bringSubviewToFront(panel)
        }
    }
    
    @objc private func windowDidBecomeKey(_ notification: Notification) {
        guard let newKeyWindow = notification.object as? UIWindow else { return }
        
        // 过滤系统窗口（如键盘窗口）
        let windowType = String(describing: type(of: newKeyWindow))
        if windowType.contains("UIRemoteKeyboardWindow") || windowType.contains("UITextEffectsWindow") {
            return
        }
        
        // 确保在主线程执行
        DispatchQueue.main.async { [weak self] in
            self?.moveDefaultPanel(to: newKeyWindow)
        }
    }
    
    private func moveDefaultPanel(to window: UIWindow) {
        guard let panel = defaultPanel else { return }
        
        // 仅当面板当前没有父视图，或者父视图是 UIWindow 时才自动迁移
        // 如果用户将其添加到了特定的 View 中（非 Window），则不自动迁移
        if let superview = panel.superview, !(superview is UIWindow) {
            return
        }
        
        if panel.superview == window {
            window.bringSubviewToFront(panel)
            return
        }
        
        panel.removeFromSuperview()
        window.addSubview(panel)
        window.bringSubviewToFront(panel)
        
        // 简单的位置修正，确保不会跑出屏幕
        let safeArea = window.safeAreaInsets
        let maxY = window.bounds.height - safeArea.bottom - 8 - panel.bounds.height/2
        
        // 如果面板之前没有设置过位置，或者位置明显不对，重置到底部
        if panel.center == .zero {
            panel.center = CGPoint(x: window.bounds.midX, y: window.bounds.height - 80)
        } else {
            // 保持 Y 轴在安全范围内
            if panel.center.y > maxY {
                panel.center.y = maxY
            }
            // 保持 X 轴在范围内
            if panel.center.x > window.bounds.width {
                panel.center.x = window.bounds.width - panel.bounds.width/2
            }
        }
        
        print("[DebugLogger] Auto-moved panel to new key window: \(window)")
    }
    
    /// 在 UIKit 项目中启用默认日志面板（单例模式）
    /// 如果面板已存在，可以选择将其移动到新的视图中
    /// - Parameter view: (可选) 指定要添加到的父视图。如果不传，且面板尚未创建，将尝试添加到当前的 Key Window。如果面板已存在且 view 为 nil，则不做任何操作。
    public func setup(in view: UIView? = nil) {
        DispatchQueue.main.async {
            self.setupDefaultPanel(in: view)
        }
    }
    
    /// 创建一个新的日志面板实例（多实例模式）
    /// - Parameter view: 指定要添加到的父视图
    /// - Returns: 创建的日志面板实例
    @discardableResult
    public func create(in view: UIView) -> DebugLoggerView {
        let panel = DebugLoggerView(frame: CGRect(x: 0, y: 0, width: 200, height: 40))
        view.addSubview(panel)
        view.bringSubviewToFront(panel)
        
        // 初始位置：底部居中
        panel.center = CGPoint(x: view.bounds.midX, y: view.bounds.height - 80)
        
        print("[DebugLogger] New panel instance created and added to \(view)")
        return panel
    }
    
    /// 显示默认日志面板
    public func show() {
        defaultPanel?.isHidden = false
    }
    
    /// 隐藏默认日志面板
    public func hide() {
        defaultPanel?.isHidden = true
    }
    
    private func setupDefaultPanel(in targetView: UIView?) {
        // 1. 如果已经存在默认面板
        if let panel = defaultPanel {
            // 如果指定了新的父视图，移动过去
            if let newParent = targetView, panel.superview != newParent {
                panel.removeFromSuperview()
                newParent.addSubview(panel)
                newParent.bringSubviewToFront(panel)
                // 重置位置到新视图的底部居中
                panel.center = CGPoint(x: newParent.bounds.midX, y: newParent.bounds.height - 80)
                print("[DebugLogger] Default panel moved to \(newParent)")
            } else {
                // 如果没指定新视图，或者已经在该视图上，只确保它在最上层
                panel.superview?.bringSubviewToFront(panel)
                panel.isHidden = false
            }
            return
        }
        
        // 2. 创建新面板
        // 确定父视图
        let parentView: UIView? = targetView ?? {
            return UIApplication.shared.windows.first { $0.isKeyWindow }
        }()
        
        guard let container = parentView else {
            print("[DebugLogger] Error: No valid container view found.")
            return
        }
        
        let panel = DebugLoggerView(frame: CGRect(x: 0, y: 0, width: 200, height: 40))
        self.defaultPanel = panel
        
        container.addSubview(panel)
        container.bringSubviewToFront(panel)
        
        panel.center = CGPoint(x: container.bounds.midX, y: container.bounds.height - 80)
        
        print("[DebugLogger] Default panel created and added to \(container)")
    }
}
