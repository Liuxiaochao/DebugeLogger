//
//  DebugLogger.swift
//  DebugLoggerKit
//
//  Created by HYK-2 on 28/11/2025.
//

import Foundation

/// 全局日志打印函数 - 信息级别
/// 使用方式类似系统的 print() 函数，支持多参数
/// - Parameters:
///   - items: 要打印的内容，可以是任意数量的参数
///   - separator: 参数之间的分隔符，默认为空格
public func DLog(_ items: Any..., separator: String = " ") {
    let message = items.map { "\($0)" }.joined(separator: separator)
    LogManager.shared.info(message)
    
    // 同时输出到系统控制台
    #if DEBUG
    print("[DLog]", message)
    #endif
}

/// 全局日志打印函数 - 错误级别
/// 使用方式类似系统的 print() 函数，支持多参数
/// - Parameters:
///   - items: 要打印的内容，可以是任意数量的参数
///   - separator: 参数之间的分隔符，默认为空格
public func DLogError(_ items: Any..., separator: String = " ") {
    let message = items.map { "\($0)" }.joined(separator: separator)
    LogManager.shared.error(message)
    
    // 同时输出到系统控制台
    #if DEBUG
    print("[DLogError]", message)
    #endif
}

// MARK: - 配置类方法
public enum DebugLogger {
    
    /// 设置最大日志数量
    /// - Parameter count: 最大日志条数
    public static func setMaxLogCount(_ count: Int) {
        LogManager.shared.maxLogCount = count
    }
    
    /// 清空所有日志
    public static func clearLogs() {
        LogManager.shared.clear()
    }
    
    /// 获取当前日志数量
    public static var logCount: Int {
        return LogManager.shared.logs.count
    }
}

