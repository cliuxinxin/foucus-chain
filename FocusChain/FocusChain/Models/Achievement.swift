import Foundation

class Achievement: ObservableObject, Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let iconName: String
    let category: AchievementCategory
    let requirement: AchievementRequirement
    @Published var isUnlocked: Bool = false
    @Published var unlockedDate: Date?
    
    init(title: String, description: String, iconName: String, category: AchievementCategory, requirement: AchievementRequirement) {
        self.title = title
        self.description = description
        self.iconName = iconName
        self.category = category
        self.requirement = requirement
    }
    
    func checkUnlock(stats: [String: Any]) -> Bool {
        return requirement.isMet(stats: stats)
    }
    
    func unlock() {
        isUnlocked = true
        unlockedDate = Date()
        saveToUserDefaults()
    }
    
    private func saveToUserDefaults() {
        UserDefaults.standard.set(true, forKey: "achievement_\(id.uuidString)")
        if let date = unlockedDate {
            UserDefaults.standard.set(date, forKey: "achievement_date_\(id.uuidString)")
        }
    }
    
    private func loadFromUserDefaults() {
        isUnlocked = UserDefaults.standard.bool(forKey: "achievement_\(id.uuidString)")
        unlockedDate = UserDefaults.standard.object(forKey: "achievement_date_\(id.uuidString)") as? Date
    }
    
    static func getAllAchievements() -> [Achievement] {
        let achievements = [
            // 链条成就
            Achievement(
                title: "初出茅庐",
                description: "完成第一次专注",
                iconName: "star.fill",
                category: .chain,
                requirement: .completedSessions(1)
            ),
            Achievement(
                title: "链条守护者",
                description: "连续完成10次专注",
                iconName: "link",
                category: .chain,
                requirement: .maxChain(10)
            ),
            Achievement(
                title: "专注大师",
                description: "连续完成30次专注",
                iconName: "crown.fill",
                category: .chain,
                requirement: .maxChain(30)
            ),
            Achievement(
                title: "传奇链条",
                description: "连续完成100次专注",
                iconName: "diamond.fill",
                category: .chain,
                requirement: .maxChain(100)
            ),
            
            // 时间成就
            Achievement(
                title: "时间管理新手",
                description: "累计专注1小时",
                iconName: "clock.fill",
                category: .time,
                requirement: .totalFocusTime(3600)
            ),
            Achievement(
                title: "专注战士",
                description: "累计专注10小时",
                iconName: "timer",
                category: .time,
                requirement: .totalFocusTime(36000)
            ),
            Achievement(
                title: "时间大师",
                description: "累计专注100小时",
                iconName: "hourglass.fill",
                category: .time,
                requirement: .totalFocusTime(360000)
            ),
            
            // 坚持成就
            Achievement(
                title: "每日坚持",
                description: "连续7天完成专注",
                iconName: "calendar",
                category: .persistence,
                requirement: .dailyStreak(7)
            ),
            Achievement(
                title: "月度冠军",
                description: "连续30天完成专注",
                iconName: "trophy.fill",
                category: .persistence,
                requirement: .dailyStreak(30)
            ),
            
            // 特殊成就
            Achievement(
                title: "冷链拯救者",
                description: "成功恢复一次冷链",
                iconName: "heart.fill",
                category: .special,
                requirement: .coldChainRecovery(1)
            ),
            Achievement(
                title: "完美主义者",
                description: "100次专注无一放弃",
                iconName: "checkmark.seal.fill",
                category: .special,
                requirement: .perfectCompletion(100)
            )
        ]
        
        // 从UserDefaults加载解锁状态
        for achievement in achievements {
            achievement.loadFromUserDefaults()
        }
        
        return achievements
    }
}

enum AchievementCategory: String, CaseIterable {
    case chain = "链条"
    case time = "时间"
    case persistence = "坚持"
    case special = "特殊"
}

enum AchievementRequirement {
    case completedSessions(Int)
    case maxChain(Int)
    case totalFocusTime(TimeInterval)
    case dailyStreak(Int)
    case coldChainRecovery(Int)
    case perfectCompletion(Int)
    
    func isMet(stats: [String: Any]) -> Bool {
        switch self {
        case .completedSessions(let required):
            return (stats["completedSessions"] as? Int ?? 0) >= required
            
        case .maxChain(let required):
            return (stats["maxChain"] as? Int ?? 0) >= required
            
        case .totalFocusTime(let required):
            return (stats["totalFocusTime"] as? TimeInterval ?? 0) >= required
            
        case .dailyStreak(let required):
            return (stats["dailyStreak"] as? Int ?? 0) >= required
            
        case .coldChainRecovery(let required):
            return (stats["coldChainRecoveries"] as? Int ?? 0) >= required
            
        case .perfectCompletion(let required):
            let completed = stats["completedSessions"] as? Int ?? 0
            let total = stats["totalSessions"] as? Int ?? 0
            return completed >= required && completed == total
        }
    }
}