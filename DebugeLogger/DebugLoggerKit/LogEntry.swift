//
//  LogEntry.swift
//  DebugLoggerKit
//
//  Created by HYK-2 on 28/11/2025.
//

import Foundation
import SwiftUI

/// 日志类型枚举
public enum LogType {
    case info    // 普通信息
    case error   // 错误信息
    
    /// 获取日志类型对应的颜色
    var color: Color {
        switch self {
        case .info:
            return .green
        case .error:
            return .red
        }
    }
    
    /// 获取日志类型对应的标签
    var label: String {
        switch self {
        case .info:
            return "[INFO]"
        case .error:
            return "[ERROR]"
        }
    }
}

/// 日志条目数据模型
public struct LogEntry: Identifiable {
    public let id: UUID
    public let type: LogType
    public let message: String
    public let timestamp: Date
    
    init(type: LogType, message: String) {
        self.id = UUID()
        self.type = type
        self.message = message
        self.timestamp = Date()
    }
    
    /// 格式化的时间字符串
    var timeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss.SSS"
        return formatter.string(from: timestamp)
    }
    
    /// 完整的日志文本
    var fullText: String {
        return "\(timeString) \(type.label) \(message)"
    }
}

