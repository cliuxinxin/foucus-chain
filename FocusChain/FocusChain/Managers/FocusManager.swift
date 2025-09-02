import Foundation
import Combine
import CoreData
import UserNotifications

class FocusManager: ObservableObject {
    @Published var currentChain: Int = 0
    @Published var isFocusing: Bool = false
    @Published var focusTimeRemaining: TimeInterval = 0
    @Published var currentSession: FocusSession?
    @Published var chainPressureLevel: ChainPressureLevel = .none
    @Published var valueCompressionMessage: String = ""
    
    private var timer: Timer?
    private var pressureTimer: Timer?
    private let focusDuration: TimeInterval = 25 * 60 // 25分钟
    private let context: NSManagedObjectContext
    private let coldChainManager: ColdChainManager
    
    enum ChainPressureLevel {
        case none, low, medium, high, critical
        
        var multiplier: Double {
            switch self {
            case .none: return 1.0
            case .low: return 1.2
            case .medium: return 1.5
            case .high: return 2.0
            case .critical: return 3.0
            }
        }
        
        var description: String {
            switch self {
            case .none: return "无压力"
            case .low: return "轻微压力"
            case .medium: return "中等压力"
            case .high: return "高压力"
            case .critical: return "极限压力"
            }
        }
    }
    
    init(context: NSManagedObjectContext = PersistenceController.shared.container.viewContext) {
        self.context = context
        self.coldChainManager = ColdChainManager(context: context)
        loadCurrentChain()
        calculateChainPressure()
    }
    
    // CTDP链式时延协议核心功能
    private func calculateChainPressure() {
        chainPressureLevel = ChainPressureLevel.from(chainNumber: currentChain)
        updateValueCompressionMessage()
    }
    
    private func updateValueCompressionMessage() {
        if currentChain == 0 {
            valueCompressionMessage = "开始你的第一次神圣专注"
        } else {
            let totalValue = Int(Double(currentChain) * chainPressureLevel.multiplier)
            valueCompressionMessage = "放弃将损失 #\(currentChain) 链条（累计价值: \(totalValue)点）"
        }
    }
    
    func startFocusSession() {
        guard !isFocusing else { return }
        
        let session = FocusSession(context: context)
        session.id = UUID()
        session.startTime = Date()
        session.chainNumber = Int32(currentChain + 1)
        session.status = "active"
        
        currentSession = session
        isFocusing = true
        focusTimeRemaining = focusDuration
        
        // 安排专注完成通知
        NotificationManager.shared.scheduleFocusCompleteNotification(in: focusDuration)
        
        startTimer()
        startPressureUpdates()
        
        do {
            try context.save()
        } catch {
            print("保存会话失败: ", error)
        }
    }
    
    func completeFocusSession() {
        guard let session = currentSession, isFocusing else { return }
        
        session.endTime = Date()
        session.duration = focusDuration
        session.status = "completed"
        
        currentChain += 1
        calculateChainPressure()
        saveCurrentChain()
        stopTimer()
        stopPressureUpdates()
        isFocusing = false
        currentSession = nil
        
        // 发送成就通知
        NotificationManager.shared.scheduleChainCompletionNotification(chainNumber: currentChain)
        
        do {
            try context.save()
        } catch {
            print("完成会话失败: ", error)
        }
    }
    
    func abandonFocusSession() {
        guard let session = currentSession, isFocusing else { return }
        
        session.endTime = Date()
        session.duration = focusDuration - focusTimeRemaining
        session.status = "abandoned"
        
        // 触发冷链机制
        if currentChain > 0 {
            coldChainManager.handleChainBreak()
        }
        
        currentChain = 0
        calculateChainPressure()
        saveCurrentChain()
        stopTimer()
        stopPressureUpdates()
        isFocusing = false
        currentSession = nil
        
        // 取消所有待处理的通知
        NotificationManager.shared.cancelAllNotifications()
        
        do {
            try context.save()
        } catch {
            print("放弃会话失败: ", error)
        }
    }
    
    func createExceptionRule(exceptionType: String, isAllowed: Bool, notes: String? = nil) {
        let rule = ExceptionRule(context: context)
        rule.id = UUID()
        rule.exceptionType = exceptionType
        rule.isAllowed = isAllowed
        rule.createdAt = Date()
        rule.usedCount = 0
        
        // 如果当前有会话且创建了允许规则，记录例外类型
        if let session = currentSession, isAllowed {
            session.exceptionType = exceptionType
            session.notes = notes
        }
        
        do {
            try context.save()
        } catch {
            print("创建例外规则失败: ", error)
        }
    }
    
    func checkAndHandleException(exceptionType: String) -> ExceptionHandlingResult {
        // 检查是否已有该类型的例外规则
        let request: NSFetchRequest<ExceptionRule> = ExceptionRule.fetchRequest()
        request.predicate = NSPredicate(format: "exceptionType == %@", exceptionType)
        
        do {
            let rules = try context.fetch(request)
            if let rule = rules.first {
                // 增加使用次数
                rule.usedCount += 1
                try context.save()
                
                return rule.isAllowed ? .allowed : .denied
            }
        } catch {
            print("查询例外规则失败: ", error)
        }
        
        // 没有规则，需要用户决定
        return .needsDecision
    }
    
    enum ExceptionHandlingResult {
        case allowed
        case denied
        case needsDecision
    }
    
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            self.focusTimeRemaining -= 1
            
            if self.focusTimeRemaining <= 0 {
                self.completeFocusSession()
            }
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    // CTDP 压力反馈机制
    private func startPressureUpdates() {
        pressureTimer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.updateValueCompressionMessage()
        }
    }
    
    private func stopPressureUpdates() {
        pressureTimer?.invalidate()
        pressureTimer = nil
    }
    
    private func loadCurrentChain() {
        let request: NSFetchRequest<Chain> = Chain.fetchRequest()
        
        do {
            let chains = try context.fetch(request)
            if let chain = chains.first {
                currentChain = Int(chain.currentNumber)
                
                // 检查冷链恢复状态
                let recoveryResult = coldChainManager.checkColdChainRecovery()
                switch recoveryResult {
                case .recovered(let chainNumber):
                    currentChain = chainNumber
                    print("冷链恢复成功：#\(chainNumber)")
                case .expired(let originalChain):
                    print("冷链已过期，原链条 #\(originalChain) 永久丢失")
                case .inProgress(let original, let completed, let required, let remaining):
                    print("冷链恢复中：原链 #\(original)，已完成 \(completed)/\(required)，剩余 \(remaining) 天")
                case .noColdChain, .error:
                    break
                }
            } else {
                // 创建初始链条
                createInitialChain()
            }
        } catch {
            print("加载链条失败: ", error)
            createInitialChain()
        }
    }
    
    private func createInitialChain() {
        let chain = Chain(context: context)
        chain.id = UUID()
        chain.currentNumber = 0
        chain.highestNumber = 0
        chain.coldChainCount = 0
        chain.lastUpdated = Date()
        
        do {
            try context.save()
            currentChain = 0
        } catch {
            print("创建初始链条失败: ", error)
        }
    }
    
    private func saveCurrentChain() {
        let request: NSFetchRequest<Chain> = Chain.fetchRequest()
        
        do {
            let chains = try context.fetch(request)
            if let chain = chains.first {
                chain.currentNumber = Int32(currentChain)
                chain.highestNumber = max(chain.highestNumber, Int32(currentChain))
                chain.lastUpdated = Date()
                
                try context.save()
            }
        } catch {
            print("保存链条失败: ", error)
        }
    }
}

extension FocusManager.ChainPressureLevel {
    static func from(chainNumber: Int) -> FocusManager.ChainPressureLevel {
        switch chainNumber {
        case 0: return .none
        case 1...3: return .low
        case 4...9: return .medium
        case 10...29: return .high
        default: return .critical
        }
    }
}