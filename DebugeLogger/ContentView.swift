//
//  ContentView.swift
//  DebugeLogger
//
//  Created by HYK-2 on 27/11/2025.
//

import SwiftUI

struct ContentView: View {
    @State private var counter: Int = 0
    @State private var showError: Bool = false
    
    var body: some View {
        ZStack {
            // 主界面
            VStack(spacing: 20) {
                Image(systemName: "terminal.fill")
                    .imageScale(.large)
                    .foregroundStyle(.green)
                    .font(.system(size: 60))
                
                Text("调试日志面板示例")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("点击下方按钮查看日志效果")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                
                Divider()
                    .padding(.vertical)
                
                // 测试按钮
                VStack(spacing: 15) {
                    Button(action: {
                        counter += 1
                        DLog("这是一条普通日志", "计数器:", counter)
                    }) {
                        HStack {
                            Image(systemName: "info.circle.fill")
                            Text("打印普通日志")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                    
                    Button(action: {
                        DLogError("发生错误！", "错误代码:", Int.random(in: 1000...9999))
                    }) {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                            Text("打印错误日志")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                    
                    Button(action: {
                        // 批量添加日志
                        for i in 1...10 {
                            DLog("批量日志", "序号:", i)
                        }
                    }) {
                        HStack {
                            Image(systemName: "doc.text.fill")
                            Text("批量打印日志 (10条)")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                    
                    Button(action: {
                        DebugLogger.clearLogs()
                    }) {
                        HStack {
                            Image(systemName: "trash.fill")
                            Text("清空所有日志")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.orange)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                }
                .padding(.horizontal, 30)
                
                Spacer()
                
                // 日志统计信息
                HStack {
                    Text("当前日志数量:")
                        .foregroundColor(.gray)
                    Text("\(DebugLogger.logCount)")
                        .fontWeight(.bold)
                        .foregroundColor(.green)
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(8)
            }
            .padding()
            
            // 日志面板 - 悬浮在最上层
            DebugLoggerPanel(heightPercentage: 0.5)
        }
        .onAppear {
            // 应用启动时打印欢迎日志
            DLog("欢迎使用调试日志面板！")
            DLog("这是一个功能强大的调试工具")
            DLogError("这是一条错误日志示例")
            
            // 设置最大日志数量
            DebugLogger.setMaxLogCount(1000)
        }
    }
}

#if DEBUG
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
#endif
