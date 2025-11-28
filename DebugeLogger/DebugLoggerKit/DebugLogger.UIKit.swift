//
//  DebugLogger.UIKit.swift
//  DebugLoggerKit
//
//  Created by HYK-2 on 28/11/2025.
//

import UIKit
import SwiftUI

/// 用于 UIKit 项目的日志管理器
@available(iOS 13.0, *)
public class DebugLoggerManager {
    
    /// 单例
    public static let shared = DebugLoggerManager()
    
    private var hostingController: UIHostingController<DebugLoggerPanel>?
    private var isSetup = false
    
    private init() {}
    
    /// 在 UIKit 项目中启用日志面板
    /// - Parameter view: (可选) 指定要添加到的父视图。如果不传，将尝试添加到当前的 Key Window。
    public func setup(in view: UIView? = nil) {
        guard !isSetup else { return }
        
        DispatchQueue.main.async {
            self.setupPanel(in: view)
        }
        isSetup = true
    }
    
    /// 显示日志面板
    public func show() {
        hostingController?.view.isHidden = false
    }
    
    /// 隐藏日志面板
    public func hide() {
        hostingController?.view.isHidden = true
    }
    
    private func setupPanel(in targetView: UIView?) {
        // 1. 确定父视图
        // 优先使用传入的 view
        // 其次尝试查找 keyWindow (iOS 13+)
        let parentView: UIView? = targetView ?? {
            return UIApplication.shared.windows.first { $0.isKeyWindow }
        }()
        
        guard let container = parentView else {
            print("[DebugLogger] Error: No valid container view found.")
            return
        }
        
        // 2. 创建面板 (使用 UIKit 模式)
        // 监听大小变化以更新 Frame
        // 监听拖拽回调以更新位置
        let loggerView = DebugLoggerPanel(
            runMode: .uiKit,
            onSizeChange: { [weak self] size in
                self?.updateFrame(size: size)
            },
            onDrag: { [weak self] delta in
                self?.handleDrag(delta: delta)
            }
        )
        
        let hostingController = UIHostingController(rootView: loggerView)
        hostingController.view.backgroundColor = .clear
        // 关键配置：启用手动 Frame 布局，确保可以直接修改 frame/center
        hostingController.view.translatesAutoresizingMaskIntoConstraints = true
        // 显式启用交互
        hostingController.view.isUserInteractionEnabled = true
        self.hostingController = hostingController
        
        // 3. 添加到容器
        container.addSubview(hostingController.view)
        // 确保在最上层
        container.bringSubviewToFront(hostingController.view)
        
        // 4. 设置初始位置 (底部居中)
        // 先给一个大概的尺寸，稍后会被 updateFrame 修正
        hostingController.view.frame = CGRect(x: 0, y: 0, width: 200, height: 40)
        hostingController.view.center = CGPoint(
            x: container.bounds.midX,
            y: container.bounds.height - 80
        )
    }
    
    private func handleDrag(delta: CGSize) {
        guard let view = hostingController?.view, let superview = view.superview else { return }
        
        var newCenter = CGPoint(
            x: view.center.x + delta.width,
            y: view.center.y + delta.height
        )
        
        // 边界检查
        let halfWidth = view.bounds.width / 2
        let halfHeight = view.bounds.height / 2
        
        if newCenter.x < halfWidth { newCenter.x = halfWidth }
        if newCenter.x > superview.bounds.width - halfWidth { newCenter.x = superview.bounds.width - halfWidth }
        if newCenter.y < halfHeight { newCenter.y = halfHeight }
        if newCenter.y > superview.bounds.height - halfHeight { newCenter.y = superview.bounds.height - halfHeight }
        
        view.center = newCenter
    }
    
    private func updateFrame(size: CGSize) {
        guard let view = hostingController?.view else { return }
        
        // 只有当大小真的改变时才更新，避免循环布局
        if abs(view.frame.width - size.width) < 0.1 && abs(view.frame.height - size.height) < 0.1 { return }
        
        // 保持中心点更新大小
        let currentCenter = view.center
        view.frame.size = size
        view.center = currentCenter
        
        // 确保更新大小后不超出边界
        if let superview = view.superview {
            let halfWidth = size.width / 2
            let halfHeight = size.height / 2
            var newCenter = currentCenter
            
            if newCenter.x < halfWidth { newCenter.x = halfWidth }
            if newCenter.x > superview.bounds.width - halfWidth { newCenter.x = superview.bounds.width - halfWidth }
            if newCenter.y < halfHeight { newCenter.y = halfHeight }
            if newCenter.y > superview.bounds.height - halfHeight { newCenter.y = superview.bounds.height - halfHeight }
            
            if newCenter != currentCenter {
                view.center = newCenter
            }
        }
    }
}
