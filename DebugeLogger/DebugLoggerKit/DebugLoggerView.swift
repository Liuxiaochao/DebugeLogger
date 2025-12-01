//
//  DebugLoggerView.swift
//  DebugLoggerKit
//
//  Created by HYK-2 on 28/11/2025.
//

import UIKit
import Combine

@available(iOS 13.0, *)
public class DebugLoggerView: UIView, UITableViewDataSource, UITableViewDelegate {
    
    // MARK: - UI Components
    private let titleBar = UIView()
    private let titleLabel = UILabel()
    private let countLabel = UILabel()
    private let expandButton = UIButton(type: .system)
    
    private let tableView = UITableView()
    private let bottomBar = UIView()
    private let clearButton = UIButton(type: .system)
    
    // MARK: - State
    private var isExpanded: Bool = false
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Init
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupGestures()
        setupBindings()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    private func setupUI() {
        backgroundColor = UIColor.black.withAlphaComponent(0.9)
        layer.cornerRadius = 12
        layer.masksToBounds = true
        
        // Title Bar
        titleBar.translatesAutoresizingMaskIntoConstraints = false
        addSubview(titleBar)
        
        titleLabel.text = "📺 调试日志"
        titleLabel.textColor = .white
        titleLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleBar.addSubview(titleLabel)
        
        countLabel.textColor = .lightGray
        countLabel.font = .systemFont(ofSize: 12)
        countLabel.translatesAutoresizingMaskIntoConstraints = false
        titleBar.addSubview(countLabel)
        
        expandButton.setImage(UIImage(systemName: "chevron.up"), for: .normal)
        expandButton.tintColor = .white
        expandButton.translatesAutoresizingMaskIntoConstraints = false
        expandButton.addTarget(self, action: #selector(toggleExpand), for: .touchUpInside)
        titleBar.addSubview(expandButton)
        
        // TableView
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(LogCell.self, forCellReuseIdentifier: "LogCell")
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.isHidden = true
        addSubview(tableView)
        
        // Bottom Bar
        bottomBar.backgroundColor = UIColor.black.withAlphaComponent(0.3)
        bottomBar.translatesAutoresizingMaskIntoConstraints = false
        bottomBar.isHidden = true
        addSubview(bottomBar)
        
        clearButton.setTitle("🗑 清空", for: .normal)
        clearButton.setTitleColor(.white, for: .normal)
        clearButton.backgroundColor = UIColor.red.withAlphaComponent(0.7)
        clearButton.layer.cornerRadius = 6
        clearButton.titleLabel?.font = .systemFont(ofSize: 12)
        clearButton.contentEdgeInsets = UIEdgeInsets(top: 4, left: 8, bottom: 4, right: 8)
        clearButton.translatesAutoresizingMaskIntoConstraints = false
        clearButton.addTarget(self, action: #selector(clearLogs), for: .touchUpInside)
        bottomBar.addSubview(clearButton)
        
        // Layout
        NSLayoutConstraint.activate([
            // Title Bar
            titleBar.topAnchor.constraint(equalTo: topAnchor),
            titleBar.leadingAnchor.constraint(equalTo: leadingAnchor),
            titleBar.trailingAnchor.constraint(equalTo: trailingAnchor),
            titleBar.heightAnchor.constraint(equalToConstant: 40),
            
            titleLabel.leadingAnchor.constraint(equalTo: titleBar.leadingAnchor, constant: 12),
            titleLabel.centerYAnchor.constraint(equalTo: titleBar.centerYAnchor),
            
            expandButton.trailingAnchor.constraint(equalTo: titleBar.trailingAnchor, constant: -12),
            expandButton.centerYAnchor.constraint(equalTo: titleBar.centerYAnchor),
            expandButton.widthAnchor.constraint(equalToConstant: 30),
            expandButton.heightAnchor.constraint(equalToConstant: 30),
            
            countLabel.trailingAnchor.constraint(equalTo: expandButton.leadingAnchor, constant: -8),
            countLabel.centerYAnchor.constraint(equalTo: titleBar.centerYAnchor),
            
            // TableView
            tableView.topAnchor.constraint(equalTo: titleBar.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: bottomBar.topAnchor),
            
            // Bottom Bar
            bottomBar.leadingAnchor.constraint(equalTo: leadingAnchor),
            bottomBar.trailingAnchor.constraint(equalTo: trailingAnchor),
            bottomBar.bottomAnchor.constraint(equalTo: bottomAnchor),
            bottomBar.heightAnchor.constraint(equalToConstant: 44),
            
            clearButton.trailingAnchor.constraint(equalTo: bottomBar.trailingAnchor, constant: -12),
            clearButton.centerYAnchor.constraint(equalTo: bottomBar.centerYAnchor)
        ])
    }
    
    private func setupGestures() {
        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        addGestureRecognizer(pan)
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        titleBar.addGestureRecognizer(tap)
    }
    
    private func setupBindings() {
        LogManager.shared.$logs
            .receive(on: DispatchQueue.main)
            .sink { [weak self] logs in
                self?.updateLogs(logs)
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Actions
    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        guard let superview = superview else { return }
        let translation = gesture.translation(in: superview)
        center = CGPoint(x: center.x + translation.x, y: center.y + translation.y)
        gesture.setTranslation(.zero, in: superview)
        
        if gesture.state == .ended {
            // Boundary check
            let halfWidth = bounds.width / 2
            let halfHeight = bounds.height / 2
            var newCenter = center
            
            if newCenter.x < halfWidth { newCenter.x = halfWidth }
            if newCenter.x > superview.bounds.width - halfWidth { newCenter.x = superview.bounds.width - halfWidth }
            if newCenter.y < halfHeight { newCenter.y = halfHeight }
            if newCenter.y > superview.bounds.height - halfHeight { newCenter.y = superview.bounds.height - halfHeight }
            
            UIView.animate(withDuration: 0.3) {
                self.center = newCenter
            }
        }
    }
    
    @objc private func handleTap() {
        toggleExpand()
    }
    
    @objc private func toggleExpand() {
        isExpanded.toggle()
        
        let screenHeight = UIScreen.main.bounds.height
        let targetHeight = isExpanded ? screenHeight * 0.5 : 40
        let targetWidth = isExpanded ? UIScreen.main.bounds.width * 0.9 : 200
        
        // 如果已经有 Auto Layout 约束，应该更新约束而不是 frame。
        // 这里假设我们是 Frame 布局。
        
        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0, options: [], animations: {
            self.expandButton.transform = self.isExpanded ? CGAffineTransform(rotationAngle: .pi) : .identity
            
            self.tableView.isHidden = !self.isExpanded
            self.bottomBar.isHidden = !self.isExpanded
            
            self.bounds.size = CGSize(width: targetWidth, height: targetHeight)
            
            // 确保展开后仍在屏幕内
            if let superview = self.superview {
                 // 重新计算 center 保证不跑出去
                let halfWidth = targetWidth / 2
                let halfHeight = targetHeight / 2
                var newCenter = self.center
                
                if newCenter.x < halfWidth { newCenter.x = halfWidth }
                if newCenter.x > superview.bounds.width - halfWidth { newCenter.x = superview.bounds.width - halfWidth }
                if newCenter.y < halfHeight { newCenter.y = halfHeight }
                if newCenter.y > superview.bounds.height - halfHeight { newCenter.y = superview.bounds.height - halfHeight }
                
                self.center = newCenter
            }
            
        }, completion: nil)
    }
    
    @objc private func clearLogs() {
        LogManager.shared.clear()
    }
    
    private func updateLogs(_ logs: [LogEntry]) {
        countLabel.text = "\(logs.count)"
        tableView.reloadData()
        if isExpanded && logs.count > 0 {
            let indexPath = IndexPath(row: logs.count - 1, section: 0)
            // 确保在主线程且 tableView 可见时滚动
            if tableView.window != nil {
                tableView.scrollToRow(at: indexPath, at: .bottom, animated: true)
            }
        }
    }
    
    // MARK: - TableView DataSource
    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return LogManager.shared.logs.count
    }
    
    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "LogCell", for: indexPath) as! LogCell
        let log = LogManager.shared.logs[indexPath.row]
        cell.configure(with: log)
        return cell
    }
}

@available(iOS 13.0, *)
class LogCell: UITableViewCell {
    private let timeLabel = UILabel()
    private let typeLabel = UILabel()
    private let messageLabel = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none
        
        timeLabel.font = .monospacedSystemFont(ofSize: 10, weight: .regular)
        timeLabel.textColor = .gray
        timeLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(timeLabel)
        
        typeLabel.font = .monospacedSystemFont(ofSize: 10, weight: .bold)
        typeLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(typeLabel)
        
        messageLabel.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
        messageLabel.textColor = .white
        messageLabel.numberOfLines = 0
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(messageLabel)
        
        // 分割线，增加视觉区分
        let separator = UIView()
        separator.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        separator.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(separator)
        
        NSLayoutConstraint.activate([
            // 第一行：时间和类型
            timeLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            timeLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 8),
            
            typeLabel.centerYAnchor.constraint(equalTo: timeLabel.centerYAnchor),
            typeLabel.leadingAnchor.constraint(equalTo: timeLabel.trailingAnchor, constant: 8),
            
            // 第二行：消息内容
            messageLabel.topAnchor.constraint(equalTo: timeLabel.bottomAnchor, constant: 4),
            messageLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 8),
            messageLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8),
            messageLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12), // 底部增加留白
            
            // 分割线
            separator.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            separator.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            separator.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            separator.heightAnchor.constraint(equalToConstant: 0.5)
        ])
    }
    
    func configure(with log: LogEntry) {
        timeLabel.text = log.timeString
        typeLabel.text = log.type.label
        typeLabel.textColor = log.type == .info ? .green : .red
        messageLabel.text = log.message
        
        backgroundColor = log.type == .error ? UIColor.red.withAlphaComponent(0.1) : .clear
    }
}

