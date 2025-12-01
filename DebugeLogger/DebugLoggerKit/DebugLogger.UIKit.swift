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
    
    private init() {}
    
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
