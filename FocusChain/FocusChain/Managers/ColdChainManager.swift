import Foundation
import CoreData

class ColdChainManager {
    private let context: NSManagedObjectContext
    
    init(context: NSManagedObjectContext = PersistenceController.shared.container.viewContext) {
        self.context = context
    }
    
    func handleChainBreak() {
        let request: NSFetchRequest<Chain> = Chain.fetchRequest()
        
        do {
            let chains = try context.fetch(request)
            if let chain = chains.first, chain.currentNumber > 0 {
                // 保存当前链条到冷链
                saveToColdChain(chainNumber: Int(chain.currentNumber))
                
                // 重置当前链条
                chain.currentNumber = 0
                chain.coldChainCount += 1
                chain.lastUpdated = Date()
                
                try context.save()
            }
        } catch {
            print("处理链条断裂失败: ", error)
        }
    }
    
    func checkColdChainRecovery() -> Bool {
        let request: NSFetchRequest<ColdChain> = ColdChain.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \ColdChain.createdAt, ascending: false)]
        request.fetchLimit = 1
        
        do {
            let coldChains = try context.fetch(request)
            guard let coldChain = coldChains.first else { return false }
            
            let calendar = Calendar.current
            let now = Date()
            let creationDate = coldChain.createdAt
            
            // 检查是否在恢复期内
            guard let recoveryDeadline = calendar.date(byAdding: .day, value: coldChain.recoveryDays, to: creationDate),
                  now <= recoveryDeadline else {
                // 超过恢复期，删除冷链记录
                context.delete(coldChain)
                try context.save()
                return false
            }
            
            // 检查是否完成足够的恢复会话
            let recoverySessions = getRecoverySessions(since: creationDate)
            if recoverySessions >= coldChain.requiredSessions {
                // 恢复成功
                restoreChain(from: coldChain)
                return true
            }
            
            return false
            
        } catch {
            print("检查冷链恢复失败: ", error)
            return false
        }
    }
    
    private func saveToColdChain(chainNumber: Int) {
        let coldChain = ColdChain(context: context)
        coldChain.id = UUID()
        coldChain.originalChainNumber = Int32(chainNumber)
        coldChain.createdAt = Date()
        coldChain.recoveryDays = 3 // 默认3天恢复期
        coldChain.requiredSessions = 2 // 默认需要2次成功会话
        
        do {
            try context.save()
        } catch {
            print("保存到冷链失败: ", error)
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
    
    private func restoreChain(from coldChain: ColdChain) {
        let request: NSFetchRequest<Chain> = Chain.fetchRequest()
        
        do {
            let chains = try context.fetch(request)
            if let chain = chains.first {
                chain.currentNumber = coldChain.originalChainNumber
                chain.lastUpdated = Date()
                
                // 删除冷链记录
                context.delete(coldChain)
                
                try context.save()
            }
        } catch {
            print("恢复链条失败: ", error)
        }
    }
}