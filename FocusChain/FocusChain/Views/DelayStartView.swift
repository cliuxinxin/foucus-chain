import SwiftUI

struct DelayStartView: View {
    @EnvironmentObject var focusManager: FocusManager
    @StateObject private var delayManager = DelayedStartManager()
    @Environment(\.dismiss) var dismiss
    
    let delayOptions = [5, 10, 15, 30, 60] // 分钟
    @State private var selectedDelay = 15
    @State private var isCommitting = false
    @State private var showCommitmentView = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                if let activeDelay = delayManager.activeDelay {
                    // 正在延迟中
                    ActiveDelayView(delayManager: delayManager)
                } else {
                    // 设置延迟
                    DelaySetupView(
                        selectedDelay: $selectedDelay,
                        delayOptions: delayOptions,
                        onCommit: commitToDelay
                    )
                }
            }
            .padding()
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
        .sheet(isPresented: $showCommitmentView) {
            CommitmentView(
                delayMinutes: selectedDelay,
                onCommit: { startDelayedSession() },
                onCancel: { showCommitmentView = false }
            )
        }
    }
    
    private func commitToDelay() {
        showCommitmentView = true
    }
    
    private func startDelayedSession() {
        isCommitting = true
        
        delayManager.scheduleDelayedStart(delayMinutes: selectedDelay) {
            // 延迟完成后自动开始专注
            DispatchQueue.main.async {
                focusManager.startFocusSession()
            }
        }
        
        showCommitmentView = false
        isCommitting = false
    }
}

struct DelaySetupView: View {
    @Binding var selectedDelay: Int
    let delayOptions: [Int]
    let onCommit: () -> Void
    
    var body: some View {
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
            
            VStack(spacing: 12) {
                Text("将在 \(selectedDelay) 分钟后提醒您开始专注")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                
                Text("💭 延迟启动可以帮助您更好地准备，但请确保在约定时间开始")
                    .font(.footnote)
                    .foregroundColor(.orange)
                    .padding()
                    .background(Color.orange.opacity(0.1))
                    .cornerRadius(12)
            }
            
            Button(action: onCommit) {
                Text("承诺延迟启动")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.blue)
                    .cornerRadius(12)
            }
            .padding(.horizontal)
        }
    }
}

struct ActiveDelayView: View {
    @ObservedObject var delayManager: DelayedStartManager
    
    var body: some View {
        VStack(spacing: 30) {
            Image(systemName: "hourglass")
                .font(.system(size: 60))
                .foregroundColor(.blue)
            
            Text("延迟中...")
                .font(.title2.bold())
            
            VStack(spacing: 8) {
                Text("剩余时间")
                    .font(.headline)
                    .foregroundColor(.secondary)
                
                Text(timeString(from: delayManager.remainingTime))
                    .font(.system(size: 48, weight: .bold, design: .monospaced))
                    .foregroundColor(.blue)
            }
            
            Text("请做好准备，时间到了就立即开始专注")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button(action: delayManager.cancelCurrentDelay) {
                Text("取消延迟")
                    .foregroundColor(.red)
            }
        }
    }
    
    private func timeString(from timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct CommitmentView: View {
    let delayMinutes: Int
    let onCommit: () -> Void
    let onCancel: () -> Void
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                Image(systemName: "hand.raised.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.orange)
                
                Text("承诺确认")
                    .font(.title.bold())
                
                VStack(spacing: 16) {
                    Text("您正在承课在 \(delayMinutes) 分钟后开始专注")
                        .font(.headline)
                        .multilineTextAlignment(.center)
                    
                    Text("这是一个神圣的承诺。将利用未来偏好错觉来帮助您降低拖延。")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding()
                .background(Color.blue.opacity(0.1))
                .cornerRadius(12)
                
                Spacer()
                
                VStack(spacing: 16) {
                    Button(action: onCommit) {
                        Text("确认承诺")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.blue)
                            .cornerRadius(12)
                    }
                    
                    Button(action: onCancel) {
                        Text("取消")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding()
            .navigationTitle("承诺确认")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    

}