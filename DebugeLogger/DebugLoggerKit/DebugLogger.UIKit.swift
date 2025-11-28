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
    
    private var loggerView: DebugLoggerView?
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
        loggerView?.isHidden = false
    }
    
    /// 隐藏日志面板
    public func hide() {
        loggerView?.isHidden = true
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
        
        // 2. 创建纯 UIKit 面板
        let loggerView = DebugLoggerView(frame: CGRect(x: 0, y: 0, width: 200, height: 40))
        self.loggerView = loggerView
        
        // 3. 添加到容器
        container.addSubview(loggerView)
        container.bringSubviewToFront(loggerView)
        
        // 4. 设置初始位置 (底部居中)
        loggerView.center = CGPoint(
            x: container.bounds.midX,
            y: container.bounds.height - 80
        )
        
        print("[DebugLogger] Native UIKit Panel added to \(container)")
    }
}
