import SwiftUI
import Charts

struct StatsView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        entity: FocusSession.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \FocusSession.startTime, ascending: false)]
    ) var sessions: FetchedResults<FocusSession>
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 30) {
                    // 总体统计
                    OverallStatsView()
                    
                    // 最近7天趋势
                    WeeklyTrendChart()
                    
                    // 会话历史
                    SessionHistoryView()
                }
                .padding()
            }
            .navigationTitle("统计数据")
        }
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