//
//  LogManager.swift
//  DebugLoggerKit
//
//  Created by HYK-2 on 28/11/2025.
//

import Foundation
import Combine

/// 日志管理器 - 使用单例模式管理所有日志
public class LogManager: ObservableObject {
    
    /// 单例实例
    public static let shared = LogManager()
    
    /// 日志列表
    @Published public private(set) var logs: [LogEntry] = []
    
    /// 最大日志数量，默认1000条
    @Published public var maxLogCount: Int = 1000 {
        didSet {
            trimLogsIfNeeded()
        }
    }
    
    /// 私有初始化方法，确保单例模式
    private init() {}
    
    /// 添加信息日志
    /// - Parameter message: 日志消息
    public func info(_ message: String) {
        addLog(type: .info, message: message)
    }
    
    /// 添加错误日志
    /// - Parameter message: 日志消息
    public func error(_ message: String) {
        addLog(type: .error, message: message)
    }
    
    /// 添加日志
    /// - Parameters:
    ///   - type: 日志类型
    ///   - message: 日志消息
    private func addLog(type: LogType, message: String) {
        let entry = LogEntry(type: type, message: message)
        
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.logs.append(entry)
            self.trimLogsIfNeeded()
        }
    }
    
    /// 清空所有日志
    public func clear() {
        DispatchQueue.main.async { [weak self] in
            self?.logs.removeAll()
        }
    }
    
    /// 如果日志数量超过最大值，删除最早的日志
    private func trimLogsIfNeeded() {
        if logs.count > maxLogCount {
            let removeCount = logs.count - maxLogCount
            logs.removeFirst(removeCount)
        }
    }
}

