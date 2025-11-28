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
    
    private var window: PassThroughWindow?
    private var isSetup = false
    
    private init() {}
    
    /// 在 UIKit 项目中启用日志面板
    /// - Parameter windowScene: (可选)如果是 SceneDelegate 项目，传入 windowScene
    public func setup(in windowScene: UIWindowScene? = nil) {
        guard !isSetup else { return }
        
        DispatchQueue.main.async {
            self.setupWindow(in: windowScene)
        }
        isSetup = true
    }
    
    /// 显示日志面板
    public func show() {
        window?.isHidden = false
    }
    
    /// 隐藏日志面板
    public func hide() {
        window?.isHidden = true
    }
    
    private func setupWindow(in windowScene: UIWindowScene?) {
        // 创建 Window
        if let windowScene = windowScene {
            window = PassThroughWindow(windowScene: windowScene)
        } else {
            window = PassThroughWindow(frame: UIScreen.main.bounds)
        }
        
        // 创建面板，并传入 Frame 变化回调
        let loggerView = DebugLoggerPanel { [weak self] frame in
            self?.window?.hitFrame = frame
        }
        
        let hostingController = UIHostingController(rootView: loggerView)
        hostingController.view.backgroundColor = .clear
        
        window?.rootViewController = hostingController
        window?.windowLevel = .alert + 1
        window?.backgroundColor = .clear
        window?.makeKeyAndVisible()
    }
}

/// 支持点击穿透的 Window
@available(iOS 13.0, *)
private class PassThroughWindow: UIWindow {
    
    /// 面板当前的 Frame (全局坐标)
    var hitFrame: CGRect?
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        // 1. 优先检查点击点是否在面板的 Frame 内
        // 如果有 Frame 信息，且点击点不在 Frame 内，直接穿透
        if let hitFrame = hitFrame, !hitFrame.contains(point) {
            return nil
        }
        
        // 2. 如果在 Frame 内，继续正常的 hitTest 流程
        guard let hitView = super.hitTest(point, with: event) else { return nil }
        
        // 3. 双重保险：如果点击的是 rootViewController 的 view 本身（即空白区域），则穿透
        if hitView == rootViewController?.view {
            return nil
        }
        
        return hitView
    }
}

