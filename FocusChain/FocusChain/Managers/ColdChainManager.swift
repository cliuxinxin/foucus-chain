import Foundation
import CoreData

class ColdChainManager {
    private let context: NSManagedObjectContext
    
    init(context: NSManagedObjectContext = PersistenceController.shared.container.viewContext) {
        self.context = context
        // 初始化时检查冷链状态
        checkAllColdChainsStatus()
    }
    
    func handleChainBreak() {
        let request: NSFetchRequest<Chain> = Chain.fetchRequest()
        
        do {
            let chains = try context.fetch(request)
            if let chain = chains.first, chain.currentNumber > 0 {
                // 保存当前链条到冷链
                let coldChainNumber = saveToColdChain(chainNumber: Int(chain.currentNumber))
                
                // 重置当前链条
                chain.currentNumber = 0
                chain.coldChainCount += 1
                chain.lastUpdated = Date()
                
                try context.save()
                
                // 安排冷链提醒
                NotificationManager.shared.scheduleColdChainReminder()
                
                print("\u94fe\u6761 #\(coldChainNumber) \u5df2\u8fdb\u5165\u51b7\u94fe\u72b6\u6001")
            }
        } catch {
            print("处理链条断裂失败: ", error)
        }
    }
    
    func checkColdChainRecovery() -> ColdChainRecoveryResult {
        let request: NSFetchRequest<ColdChain> = ColdChain.fetchRequest()
        request.predicate = NSPredicate(format: "status == %@", "active")
        request.sortDescriptors = [NSSortDescriptor(keyPath: \ColdChain.createdAt, ascending: false)]
        request.fetchLimit = 1
        
        do {
            let coldChains = try context.fetch(request)
            guard let coldChain = coldChains.first else { 
                return .noColdChain 
            }
            
            let calendar = Calendar.current
            let now = Date()
            let creationDate = coldChain.createdAt
            
            // 检查是否在恢复期内
            guard let recoveryDeadline = calendar.date(byAdding: .day, value: Int(coldChain.recoveryDays), to: creationDate),
                  now <= recoveryDeadline else {
                // 超过恢复期，标记为过期
                coldChain.status = "expired"
                try context.save()
                return .expired(originalChain: Int(coldChain.originalChainNumber))
            }
            
            // 检查是否完成足够的恢复会话
            let recoverySessions = getRecoverySessions(since: creationDate)
            let remainingDays = calendar.dateComponents([.day], from: now, to: recoveryDeadline).day ?? 0
            
            if recoverySessions >= coldChain.requiredSessions {
                // 恢复成功
                let restoredChain = restoreChain(from: coldChain)
                return .recovered(chainNumber: restoredChain)
            }
            
            return .inProgress(
                originalChain: Int(coldChain.originalChainNumber),
                completedSessions: recoverySessions,
                requiredSessions: Int(coldChain.requiredSessions),
                remainingDays: remainingDays
            )
            
        } catch {
            print("检查冷链恢复失败: ", error)
            return .error
        }
    }
    
    enum ColdChainRecoveryResult {
        case noColdChain
        case inProgress(originalChain: Int, completedSessions: Int, requiredSessions: Int, remainingDays: Int)
        case recovered(chainNumber: Int)
        case expired(originalChain: Int)
        case error
    }
    
    private func saveToColdChain(chainNumber: Int) -> Int {
        let coldChain = ColdChain(context: context)
        coldChain.id = UUID()
        coldChain.originalChainNumber = Int32(chainNumber)
        coldChain.createdAt = Date()
        coldChain.recoveryDays = 3 // 默认3天恢复期
        coldChain.requiredSessions = 2 // 默认需要2次成功会话
        coldChain.status = "active"
        
        do {
            try context.save()
            return chainNumber
        } catch {
            print("保存到冷链失败: ", error)
            return 0
        }
    }
    
    private func checkAllColdChainsStatus() {
        let request: NSFetchRequest<ColdChain> = ColdChain.fetchRequest()
        request.predicate = NSPredicate(format: "status == %@", "active")
        
        do {
            let activeColdChains = try context.fetch(request)
            let calendar = Calendar.current
            let now = Date()
            
            for coldChain in activeColdChains {
                if let recoveryDeadline = calendar.date(byAdding: .day, value: Int(coldChain.recoveryDays), to: coldChain.createdAt),
                   now > recoveryDeadline {
                    // 过期的冷链
                    coldChain.status = "expired"
                }
            }
            
            if !activeColdChains.isEmpty {
                try context.save()
            }
        } catch {
            print("检查冷链状态失败: ", error)
        }
    }
    
    private func getRecoverySessions(since date: Date) -> Int {
        let request: NSFetchRequest<FocusSession> = FocusSession.fetchRequest()
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            NSPredicate(format: "status == %@", "completed"),
            NSPredicate(format: "startTime >= %@", date as NSDate)
        ])
        
        do {
            return try context.count(for: request)
        } catch {
            print("获取恢复会话失败: ", error)
            return 0
        }
    }
    
    private func restoreChain(from coldChain: ColdChain) -> Int {
        let request: NSFetchRequest<Chain> = Chain.fetchRequest()
        
        do {
            let chains = try context.fetch(request)
            if let chain = chains.first {
                let restoredNumber = Int(coldChain.originalChainNumber)
                chain.currentNumber = coldChain.originalChainNumber
                chain.lastUpdated = Date()
                
                // 标记冷链为已恢复
                coldChain.status = "recovered"
                
                try context.save()
                
                // 发送恢复成功通知
                NotificationManager.shared.scheduleColdChainRecoverySuccess(chainNumber: restoredNumber)
                
                print("\u51b7\u94fe\u6062\u590d\u6210\u529f\uff1a#\(restoredNumber)")
                return restoredNumber
            }
        } catch {
            print("恢复链条失败: ", error)
        }
        return 0
    }
}