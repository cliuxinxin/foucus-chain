import Foundation
import Combine
import CoreData

class FocusManager: ObservableObject {
    @Published var currentChain: Int = 0
    @Published var isFocusing: Bool = false
    @Published var focusTimeRemaining: TimeInterval = 0
    @Published var currentSession: FocusSession?
    
    private var timer: Timer?
    private let focusDuration: TimeInterval = 25 * 60 // 25分钟
    private let context: NSManagedObjectContext
    
    init(context: NSManagedObjectContext = PersistenceController.shared.container.viewContext) {
        self.context = context
        loadCurrentChain()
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
        saveCurrentChain()
        stopTimer()
        isFocusing = false
        currentSession = nil
        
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
        
        currentChain = 0
        saveCurrentChain()
        stopTimer()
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
    
    func requestException(exceptionType: String) -> Bool {
        // 检查是否已有该类型的例外规则
        let request: NSFetchRequest<ExceptionRule> = ExceptionRule.fetchRequest()
        request.predicate = NSPredicate(format: "exceptionType == %@", exceptionType)
        
        do {
            let rules = try context.fetch(request)
            if let rule = rules.first {
                return rule.isAllowed
            }
        } catch {
            print("查询例外规则失败: ", error)
        }
        
        // 没有规则，需要用户决定
        return false
    }
    
    func createExceptionRule(exceptionType: String, isAllowed: Bool) {
        let rule = ExceptionRule(context: context)
        rule.id = UUID()
        rule.exceptionType = exceptionType
        rule.isAllowed = isAllowed
        rule.createdAt = Date()
        rule.usedCount = 0
        
        do {
            try context.save()
        } catch {
            print("创建例外规则失败: ", error)
        }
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
    
    private func loadCurrentChain() {
        let request: NSFetchRequest<Chain> = Chain.fetchRequest()
        
        do {
            let chains = try context.fetch(request)
            if let chain = chains.first {
                currentChain = Int(chain.currentNumber)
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