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
        let loggerView = DebugLoggerPanel(runMode: .uiKit) { [weak self] size in
            self?.updateFrame(size: size)
        }
        
        let hostingController = UIHostingController(rootView: loggerView)
        hostingController.view.backgroundColor = .clear
        self.hostingController = hostingController
        
        // 3. 添加到容器
        container.addSubview(hostingController.view)
        
        // 4. 设置初始位置 (底部居中)
        // 先给一个大概的尺寸，稍后会被 updateFrame 修正
        hostingController.view.frame = CGRect(x: 0, y: 0, width: 200, height: 40)
        hostingController.view.center = CGPoint(
            x: container.bounds.midX,
            y: container.bounds.height - 80
        )
        
        // 5. 添加拖拽手势
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        hostingController.view.addGestureRecognizer(panGesture)
    }
    
    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        guard let view = gesture.view, let superview = view.superview else { return }
        
        let translation = gesture.translation(in: superview)
        
        // 计算新中心点
        var newCenter = CGPoint(
            x: view.center.x + translation.x,
            y: view.center.y + translation.y
        )
        
        // 更新视图位置
        view.center = newCenter
        gesture.setTranslation(.zero, in: superview)
        
        // 手势结束时进行边界修正（吸附效果可选，这里只做边界限制）
        if gesture.state == .ended {
            let halfWidth = view.bounds.width / 2
            let halfHeight = view.bounds.height / 2
            
            // 限制 X 轴
            if newCenter.x < halfWidth { newCenter.x = halfWidth }
            if newCenter.x > superview.bounds.width - halfWidth { newCenter.x = superview.bounds.width - halfWidth }
            
            // 限制 Y 轴
            if newCenter.y < halfHeight { newCenter.y = halfHeight }
            if newCenter.y > superview.bounds.height - halfHeight { newCenter.y = superview.bounds.height - halfHeight }
            
            if newCenter != view.center {
                UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0, options: .curveEaseOut, animations: {
                    view.center = newCenter
                }, completion: nil)
            }
        }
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
