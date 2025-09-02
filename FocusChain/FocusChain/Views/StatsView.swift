import SwiftUI
import Charts

struct StatsView: View {
    @StateObject private var statsManager = StatsManager()
    @State private var selectedTab = 0
    
    var body: some View {
        NavigationView {
            VStack {
                // 选项卡
                Picker("视图", selection: $selectedTab) {
                    Text("统计").tag(0)
                    Text("成就").tag(1)
                }
                .pickerStyle(.segmented)
                .padding()
                
                if selectedTab == 0 {
                    StatsTabView(statsManager: statsManager)
                } else {
                    AchievementsTabView(achievements: statsManager.achievements)
                }
            }
            .navigationTitle("数据中心")
            .onAppear {
                statsManager.refreshStats()
            }
        }
    }
}

struct StatsTabView: View {
    @ObservedObject var statsManager: StatsManager
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // 专注指数
                FocusIndexCard(focusIndex: statsManager.focusIndex)
                
                // 本周统计
                WeeklyStatsCard(weeklyStats: statsManager.weeklyStats)
                
                // 每日趋势图
                DailyTrendChart(dailyCompletions: statsManager.weeklyStats.dailyCompletions)
            }
            .padding()
        }
    }
}

struct FocusIndexCard: View {
    let focusIndex: Double
    
    var body: some View {
        VStack(spacing: 16) {
            Text("专注指数")
                .font(.headline)
                .foregroundColor(.secondary)
            
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.3), lineWidth: 12)
                
                Circle()
                    .trim(from: 0, to: focusIndex / 100)
                    .stroke(
                        LinearGradient(
                            colors: indexColors,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(lineWidth: 12, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 1), value: focusIndex)
                
                VStack {
                    Text("\(Int(focusIndex))")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                    
                    Text(indexDescription)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .frame(width: 150, height: 150)
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(16)
    }
    
    private var indexColors: [Color] {
        switch focusIndex {
        case 0..<30: return [.red, .orange]
        case 30..<60: return [.orange, .yellow]
        case 60..<80: return [.yellow, .green]
        default: return [.green, .blue]
        }
    }
    
    private var indexDescription: String {
        switch focusIndex {
        case 0..<30: return "初学者"
        case 30..<60: return "进步中"
        case 60..<80: return "熟练者"
        default: return "专注大师"
        }
    }
}

struct WeeklyStatsCard: View {
    let weeklyStats: WeeklyStats
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("本周数据")
                .font(.headline)
                .foregroundColor(.secondary)
            
            HStack {
                StatItem(title: "总会话", value: "\(weeklyStats.totalSessions)")
                StatItem(title: "完成数", value: "\(weeklyStats.completedSessions)")
                StatItem(title: "总时长", value: timeString(from: weeklyStats.totalFocusTime))
                StatItem(title: "连续天数", value: "\(weeklyStats.currentStreak)")
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(16)
    }
    
    private func timeString(from timeInterval: TimeInterval) -> String {
        let hours = Int(timeInterval) / 3600
        let minutes = (Int(timeInterval) % 3600) / 60
        if hours > 0 {
            return "\(hours)小时\(minutes)分"
        } else {
            return "\(minutes)分钟"
        }
    }
}

struct StatItem: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(.primary)
            
            Text(title)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct DailyTrendChart: View {
    let dailyCompletions: [Int]
    
    private let weekdays = ["日", "一", "二", "三", "四", "五", "六"]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("本周趋势")
                .font(.headline)
                .foregroundColor(.secondary)
            
            HStack(spacing: 8) {
                ForEach(0..<7, id: \.self) { index in
                    VStack(spacing: 8) {
                        Text(weekdays[index])
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        
                        Rectangle()
                            .fill(dailyCompletions[index] > 0 ? Color.blue : Color.gray.opacity(0.3))
                            .frame(width: 30, height: CGFloat(max(dailyCompletions[index] * 10, 4)))
                            .cornerRadius(4)
                            .animation(.easeInOut(duration: 0.5), value: dailyCompletions[index])
                        
                        Text("\(dailyCompletions[index])")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(16)
    }
}

struct AchievementsTabView: View {
    let achievements: [Achievement]
    @State private var selectedCategory: AchievementCategory? = nil
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 分类筛选
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        CategoryButton(title: "全部", isSelected: selectedCategory == nil) {
                            selectedCategory = nil
                        }
                        
                        ForEach(AchievementCategory.allCases, id: \.self) { category in
                            CategoryButton(title: category.rawValue, isSelected: selectedCategory == category) {
                                selectedCategory = category
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                
                // 成就列表
                LazyVStack(spacing: 12) {
                    ForEach(filteredAchievements, id: \.id) { achievement in
                        AchievementCard(achievement: achievement)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
    
    private var filteredAchievements: [Achievement] {
        if let category = selectedCategory {
            return achievements.filter { $0.category == category }
        }
        return achievements
    }
}

struct CategoryButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.footnote.weight(.medium))
                .foregroundColor(isSelected ? .white : .primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.blue : Color.gray.opacity(0.1))
                .cornerRadius(20)
        }
    }
}

struct AchievementCard: View {
    @ObservedObject var achievement: Achievement
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: achievement.iconName)
                .font(.system(size: 24))
                .foregroundColor(achievement.isUnlocked ? .yellow : .gray)
                .frame(width: 40, height: 40)
                .background(achievement.isUnlocked ? Color.yellow.opacity(0.2) : Color.gray.opacity(0.1))
                .cornerRadius(20)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(achievement.title)
                    .font(.headline)
                    .foregroundColor(achievement.isUnlocked ? .primary : .secondary)
                
                Text(achievement.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if let date = achievement.unlockedDate {
                    Text("解锁于: \(date, format: .dateTime.day().month())")
                        .font(.caption2)
                        .foregroundColor(.green)
                }
            }
            
            Spacer()
            
            if achievement.isUnlocked {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
                    .font(.title2)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(12)
        .opacity(achievement.isUnlocked ? 1.0 : 0.6)
    }
}

struct OverallStatsView: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("总体统计")
                .font(.headline)
                .foregroundColor(.secondary)
            
            HStack {
                StatCard(title: "总专注时间", value: totalFocusTime(), unit: "分钟")
                StatCard(title: "完成会话", value: completedSessions(), unit: "次")
            }
            
            HStack {
                StatCard(title: "最高链条", value: highestChain(), unit: "链")
                StatCard(title: "成功率", value: successRate(), unit: "%")
            }
        }
    }
    
    private func totalFocusTime() -> String {
        let request: NSFetchRequest<FocusSession> = FocusSession.fetchRequest()
        request.predicate = NSPredicate(format: "status == %@", "completed")
        
        do {
            let sessions = try viewContext.fetch(request)
            let totalMinutes = sessions.reduce(0) { $0 + Int($1.duration) } / 60
            return "\(totalMinutes)"
        } catch {
            return "0"
        }
    }
    
    private func completedSessions() -> String {
        let request: NSFetchRequest<FocusSession> = FocusSession.fetchRequest()
        request.predicate = NSPredicate(format: "status == %@", "completed")
        
        do {
            let count = try viewContext.count(for: request)
            return "\(count)"
        } catch {
            return "0"
        }
    }
    
    private func highestChain() -> String {
        let request: NSFetchRequest<FocusSession> = FocusSession.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \FocusSession.chainNumber, ascending: false)]
        request.fetchLimit = 1
        
        do {
            let sessions = try viewContext.fetch(request)
            return sessions.first?.chainNumber.description ?? "0"
        } catch {
            return "0"
        }
    }
    
    private func successRate() -> String {
        let completedRequest: NSFetchRequest<FocusSession> = FocusSession.fetchRequest()
        completedRequest.predicate = NSPredicate(format: "status == %@", "completed")
        
        let totalRequest: NSFetchRequest<FocusSession> = FocusSession.fetchRequest()
        
        do {
            let completedCount = try viewContext.count(for: completedRequest)
            let totalCount = try viewContext.count(for: totalRequest)
            
            guard totalCount > 0 else { return "0" }
            let rate = Double(completedCount) / Double(totalCount) * 100
            return String(format: "%.1f", rate)
        } catch {
            return "0"
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let unit: String
    
    var body: some View {
        VStack(alignment: .center) {
            Text(value)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(.primary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(unit)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
}

struct WeeklyTrendChart: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("最近7天趋势")
                .font(.headline)
                .foregroundColor(.secondary)
            
            Chart {
                ForEach(last7DaysData(), id: \.date) { data in
                    BarMark(
                        x: .value("日期", data.date, unit: .day),
                        y: .value("专注时间", data.minutes)
                    )
                    .foregroundStyle(Color.blue.gradient)
                }
            }
            .frame(height: 200)
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) { value in
                    AxisGridLine()
                    AxisTick()
                    AxisValueLabel {
                        if let date = value.as(Date.self) {
                            Text(date, format: .dateTime.day())
                        }
                    }
                }
            }
        }
    }
    
    private func last7DaysData() -> [DailyData] {
        var data: [DailyData] = []
        let calendar = Calendar.current
        let now = Date()
        
        for dayOffset in 0..<7 {
            guard let date = calendar.date(byAdding: .day, value: -dayOffset, to: now) else { continue }
            
            let startOfDay = calendar.startOfDay(for: date)
            let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
            
            let request: NSFetchRequest<FocusSession> = FocusSession.fetchRequest()
            request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
                NSPredicate(format: "status == %@", "completed"),
                NSPredicate(format: "startTime >= %@", startOfDay as NSDate),
                NSPredicate(format: "startTime < %@", endOfDay as NSDate)
            ])
            
            do {
                let sessions = try viewContext.fetch(request)
                let totalMinutes = sessions.reduce(0) { $0 + Int($1.duration) } / 60
                data.append(DailyData(date: startOfDay, minutes: totalMinutes))
            } catch {
                data.append(DailyData(date: startOfDay, minutes: 0))
            }
        }
        
        return data.reversed()
    }
}

struct DailyData {
    let date: Date
    let minutes: Int
}

struct SessionHistoryView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        entity: FocusSession.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \FocusSession.startTime, ascending: false)],
        predicate: NSPredicate(format: "status != %@", "active")
    ) var sessions: FetchedResults<FocusSession>
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("最近会话")
                .font(.headline)
                .foregroundColor(.secondary)
            
            if sessions.isEmpty {
                Text("暂无专注记录")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(sessions.prefix(10), id: \.id) { session in
                        SessionRow(session: session)
                    }
                }
            }
        }
    }
}

struct SessionRow: View {
    let session: FocusSession
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text("链条 #\(session.chainNumber)")
                    .font(.subheadline.weight(.medium))
                
                if let startTime = session.startTime {
                    Text(startTime, style: .date)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            Text("\(Int(session.duration / 60))分钟")
                .font(.subheadline)
                .foregroundColor(session.status == "completed" ? .green : .red)
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(8)
    }
}