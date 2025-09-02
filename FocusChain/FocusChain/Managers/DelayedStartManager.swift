import Foundation
import CoreData
import UserNotifications

class DelayedStartManager: ObservableObject {
    @Published var activeDelay: DelayedStart?
    @Published var remainingTime: TimeInterval = 0
    
    private let context: NSManagedObjectContext
    private var timer: Timer?
    
    init(context: NSManagedObjectContext = PersistenceController.shared.container.viewContext) {
        self.context = context
        checkActiveDelayedStart()
    }
    
    func scheduleDelayedStart(delayMinutes: Int, completion: @escaping () -> Void) {
        // 取消之前的延迟启动
        cancelCurrentDelay()
        
        let delayedStart = DelayedStart(context: context)
        delayedStart.id = UUID()
        delayedStart.delayMinutes = Int32(delayMinutes)
        delayedStart.createdAt = Date()
        delayedStart.scheduledTime = Date().addingTimeInterval(TimeInterval(delayMinutes * 60))
        delayedStart.status = "pending"
        delayedStart.wasStarted = false
        
        activeDelay = delayedStart
        remainingTime = TimeInterval(delayMinutes * 60)
        
        do {
            try context.save()
            
            // 设置本地通知
            scheduleDelayNotification(in: delayMinutes, delayId: delayedStart.id.uuidString)
            
            // 开始倒计时
            startCountdown()
            
            print("延迟启动已设置：\(delayMinutes)分钟后开始")
        } catch {
            print("保存延迟启动失败: \(error)")
        }
    }
    
    func cancelCurrentDelay() {
        if let delay = activeDelay {
            delay.status = "cancelled"
            
            do {
                try context.save()
            } catch {
                print("取消延迟启动失败: \(error)")
            }
            
            // 取消通知
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [delay.id.uuidString])
        }
        
        stopCountdown()
        activeDelay = nil
        remainingTime = 0
    }
    
    func handleDelayCompletion() {
        guard let delay = activeDelay else { return }
        
        delay.status = "executed"
        delay.wasStarted = true
        
        do {
            try context.save()
        } catch {
            print("完成延迟启动失败: \(error)")
        }
        
        stopCountdown()
        activeDelay = nil
        remainingTime = 0
        
        // 触发专注开始（通过通知中心或回调）
        NotificationCenter.default.post(name: .delayedStartTriggered, object: nil)
    }
    
    private func checkActiveDelayedStart() {
        let request: NSFetchRequest<DelayedStart> = DelayedStart.fetchRequest()
        request.predicate = NSPredicate(format: "status == %@", "pending")
        request.sortDescriptors = [NSSortDescriptor(keyPath: \DelayedStart.scheduledTime, ascending: false)]
        request.fetchLimit = 1
        
        do {
            let delays = try context.fetch(request)
            if let delay = delays.first {
                let now = Date()
                
                if delay.scheduledTime <= now {
                    // 延迟时间已到
                    handleDelayCompletion()
                } else {
                    // 仍在延迟中
                    activeDelay = delay
                    remainingTime = delay.scheduledTime.timeIntervalSince(now)
                    startCountdown()
                }
            }
        } catch {
            print("检查活跃延迟启动失败: \(error)")
        }
    }
    
    private func startCountdown() {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            self.remainingTime -= 1
            
            if self.remainingTime <= 0 {
                self.handleDelayCompletion()
            }
        }
    }
    
    private func stopCountdown() {
        timer?.invalidate()
        timer = nil
    }
    
    private func scheduleDelayNotification(in minutes: Int, delayId: String) {
        let content = UNMutableNotificationContent()
        content.title = "⏰ 专注时间到"
        content.body = "您设置的延迟启动时间已到，现在开始神圣专注吧！"
        content.sound = .default
        content.userInfo = ["delayId": delayId]
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(minutes * 60), repeats: false)
        let request = UNNotificationRequest(identifier: delayId, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("安排延迟启动通知失败: \(error)")
            }
        }
    }
}

extension Notification.Name {
    static let delayedStartTriggered = Notification.Name("delayedStartTriggered")
}