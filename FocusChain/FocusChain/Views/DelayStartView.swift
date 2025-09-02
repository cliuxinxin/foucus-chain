import SwiftUI

struct DelayStartView: View {
    @EnvironmentObject var focusManager: FocusManager
    @Environment(\.dismiss) var dismiss
    
    let delayOptions = [5, 10, 15, 30, 60] // 分钟
    @State private var selectedDelay = 15
    @State private var isStarting = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                Text("选择延迟启动时间")
                    .font(.title2)
                    .padding(.top)
                
                Picker("延迟时间", selection: $selectedDelay) {
                    ForEach(delayOptions, id: \.self) { minutes in
                        Text("\(minutes) 分钟").tag(minutes)
                    }
                }
                .pickerStyle(.wheel)
                .frame(height: 150)
                
                Text("将在 \(selectedDelay) 分钟后提醒您开始专注")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                
                Button(action: startDelayedFocus) {
                    if isStarting {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Text("设置延迟启动")
                            .font(.headline)
                    }
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.blue)
                .cornerRadius(12)
                .disabled(isStarting)
                .padding(.horizontal)
            }
            .navigationTitle("延迟启动")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func startDelayedFocus() {
        isStarting = true
        
        // 设置本地通知
        let content = UNMutableNotificationContent()
        content.title = "专注时间到"
        content.body = "您设置的延迟启动时间已到，请开始专注"
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(selectedDelay * 60), repeats: false)
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            DispatchQueue.main.async {
                if let error = error {
                    print("通知设置失败: ", error)
                }
                dismiss()
                isStarting = false
            }
        }
    }
}