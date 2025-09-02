import Foundation
import CoreData

class StatsManager: ObservableObject {
    @Published var weeklyStats: WeeklyStats = WeeklyStats()
    @Published var achievements: [Achievement] = []
    @Published var focusIndex: Double = 0.0
    
    private let context: NSManagedObjectContext
    
    init(context: NSManagedObjectContext = PersistenceController.shared.container.viewContext) {
        self.context = context
        loadStats()
        loadAchievements()
        calculateFocusIndex()
    }
    
    func refreshStats() {
        loadStats()
        calculateFocusIndex()
        checkNewAchievements()
    }
    
    private func loadStats() {
        let calendar = Calendar.current
        let now = Date()
        let startOfWeek = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
        
        let request: NSFetchRequest<FocusSession> = FocusSession.fetchRequest()
        request.predicate = NSPredicate(format: "startTime >= %@", startOfWeek as NSDate)
        
        do {
            let sessions = try context.fetch(request)
            weeklyStats = WeeklyStats(from: sessions, calendar: calendar, startOfWeek: startOfWeek)
        } catch {
            print("加载统计失败: \(error)")
        }
    }
    
    private func calculateFocusIndex() {
        let request: NSFetchRequest<FocusSession> = FocusSession.fetchRequest()
        let thirtyDaysAgo = Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date()
        request.predicate = NSPredicate(format: "startTime >= %@", thirtyDaysAgo as NSDate)
        
        do {
            let sessions = try context.fetch(request)
            focusIndex = calculateIndex(from: sessions)
        } catch {
            print("计算专注指数失败: \(error)")
        }
    }
    
    private func calculateIndex(from sessions: [FocusSession]) -> Double {
        guard !sessions.isEmpty else { return 0.0 }
        
        let completedSessions = sessions.filter { $0.status == "completed" }
        let completionRate = Double(completedSessions.count) / Double(sessions.count)
        
        let averageDuration = completedSessions.reduce(0.0) { $0 + $1.duration } / Double(max(completedSessions.count, 1))
        let durationScore = min(averageDuration / (25 * 60), 1.0) // 25分钟为满分
        
        let chainLengths = getChainLengths()
        let consistencyScore = calculateConsistencyScore(chainLengths: chainLengths)
        
        return (completionRate * 0.4 + durationScore * 0.3 + consistencyScore * 0.3) * 100
    }
    
    private func getChainLengths() -> [Int] {
        // 获取历史链条长度
        let request: NSFetchRequest<FocusSession> = FocusSession.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \FocusSession.startTime, ascending: true)]
        
        do {
            let sessions = try context.fetch(request)
            return extractChainLengths(from: sessions)
        } catch {
            return []
        }
    }
    
    private func extractChainLengths(from sessions: [FocusSession]) -> [Int] {
        var chains: [Int] = []
        var currentChain = 0
        
        for session in sessions {
            if session.status == "completed" {
                currentChain += 1
            } else if session.status == "abandoned" && currentChain > 0 {
                chains.append(currentChain)
                currentChain = 0
            }
        }
        
        if currentChain > 0 {
            chains.append(currentChain)
        }
        
        return chains
    }
    
    private func calculateConsistencyScore(chainLengths: [Int]) -> Double {
        guard !chainLengths.isEmpty else { return 0.0 }
        
        let maxChain = chainLengths.max() ?? 0
        let averageChain = chainLengths.reduce(0, +) / chainLengths.count
        
        // 综合考虑最长链条和平均链条长度
        return min(Double(maxChain) * 0.6 + Double(averageChain) * 0.4, 100.0) / 100.0
    }
    
    private func loadAchievements() {
        achievements = Achievement.getAllAchievements()
    }
    
    private func checkNewAchievements() {
        let currentStats = getCurrentStats()
        
        for achievement in achievements {
            if !achievement.isUnlocked && achievement.checkUnlock(stats: currentStats) {
                achievement.unlock()
                // 发送成就解锁通知
                NotificationCenter.default.post(
                    name: .achievementUnlocked,
                    object: achievement
                )
            }
        }
    }
    
    private func getCurrentStats() -> [String: Any] {
        let request: NSFetchRequest<FocusSession> = FocusSession.fetchRequest()
        
        do {
            let allSessions = try context.fetch(request)
            let completedSessions = allSessions.filter { $0.status == "completed" }
            let chainLengths = extractChainLengths(from: allSessions)
            
            return [
                "totalSessions": allSessions.count,
                "completedSessions": completedSessions.count,
                "maxChain": chainLengths.max() ?? 0,
                "totalFocusTime": completedSessions.reduce(0.0) { $0 + $1.duration }
            ]
        } catch {
            return [:]
        }
    }
}

struct WeeklyStats {
    var dailyCompletions: [Int] = Array(repeating: 0, count: 7)
    var totalSessions: Int = 0
    var completedSessions: Int = 0
    var totalFocusTime: TimeInterval = 0
    var currentStreak: Int = 0
    
    init() {}
    
    init(from sessions: [FocusSession], calendar: Calendar, startOfWeek: Date) {
        totalSessions = sessions.count
        completedSessions = sessions.filter { $0.status == "completed" }.count
        totalFocusTime = sessions.filter { $0.status == "completed" }.reduce(0) { $0 + $1.duration }
        
        // 计算每日完成数
        for session in sessions.filter({ $0.status == "completed" }) {
            let dayIndex = calendar.component(.weekday, from: session.startTime) - 1
            if dayIndex >= 0 && dayIndex < 7 {
                dailyCompletions[dayIndex] += 1
            }
        }
        
        // 计算当前连续天数
        currentStreak = calculateCurrentStreak(completions: dailyCompletions)
    }
    
    private func calculateCurrentStreak(completions: [Int]) -> Int {
        var streak = 0
        let today = Calendar.current.component(.weekday, from: Date()) - 1
        
        for i in (0...today).reversed() {
            if completions[i] > 0 {
                streak += 1
            } else {
                break
            }
        }
        
        return streak
    }
}

extension Notification.Name {
    static let achievementUnlocked = Notification.Name("achievementUnlocked")
}