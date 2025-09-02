import UserNotifications
import Foundation

class NotificationManager {
    static let shared = NotificationManager()
    
    private init() {}
    
    func requestAuthorization() {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("通知授权失败: ", error)
            }
        }
    }
    
    func scheduleFocusCompleteNotification(in timeInterval: TimeInterval) {
        let content = UNMutableNotificationContent()
        content.title = "专注完成"
        content.body = "您的专注时间已结束，恭喜完成本次专注！"
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: timeInterval, repeats: false)
        let request = UNNotificationRequest(identifier: "focusComplete", content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("安排专注完成通知失败: ", error)
            }
        }
    }
    
    func scheduleDelayedStartNotification(in minutes: Int) {
        let content = UNMutableNotificationContent()
        content.title = "专注时间到"
        content.body = "您设置的延迟启动时间已到，请开始专注"
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(minutes * 60), repeats: false)
        let request = UNNotificationRequest(identifier: "delayedStart", content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("安排延迟启动通知失败: ", error)
            }
        }
    }
    
    func scheduleColdChainReminder() {
        let content = UNMutableNotificationContent()
        content.title = "冷链恢复提醒"
        content.body = "您的专注链条已进入冷链，请在3天内完成2次专注来恢复链条"
        content.sound = .default
        
        // 明天同一时间提醒
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 24 * 60 * 60, repeats: false)
        let request = UNNotificationRequest(identifier: "coldChainReminder", content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("安排冷链提醒失败: ", error)
            }
        }
    }
    
    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}