import SwiftUI

struct FocusView: View {
    @EnvironmentObject var focusManager: FocusManager
    @State private var showDelayOptions = false
    @State private var showExceptionAlert = false
    @State private var exceptionType = ""
    
    var body: some View {
        VStack(spacing: 30) {
            // 链条编号显示
            ChainIndicator(chainNumber: focusManager.currentChain)
            
            if focusManager.isFocusing {
                // 专注中界面
                FocusInProgressView()
            } else {
                // 开始专注界面
                StartFocusView(showDelayOptions: $showDelayOptions)
            }
        }
        .padding()
        .alert("遇到干扰", isPresented: $showExceptionAlert) {
            TextField("干扰类型", text: $exceptionType)
            Button("放行", action: handleExceptionAllow)
            Button("终止链条", role: .destructive, action: focusManager.abandonFocusSession)
            Button("取消", role: .cancel) {}
        } message: {
            Text("请描述遇到的干扰类型。选择'放行'将创建例外规则，未来同类干扰将自动放行。")
        }
    }
    
    private func handleExceptionAllow() {
        guard !exceptionType.isEmpty else { return }
        
        focusManager.createExceptionRule(exceptionType: exceptionType, isAllowed: true)
        // 这里可以暂停计时器，等用户处理完干扰后继续
        exceptionType = ""
    }
}

struct ChainIndicator: View {
    let chainNumber: Int
    
    var body: some View {
        VStack {
            Text("当前链条")
                .font(.headline)
                .foregroundColor(.secondary)
            
            Text("#\(chainNumber)")
                .font(.system(size: 48, weight: .bold, design: .rounded))
                .foregroundColor(chainNumber > 0 ? .green : .orange)
                .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 2)
        }
    }
}

struct FocusInProgressView: View {
    @EnvironmentObject var focusManager: FocusManager
    
    var body: some View {
        VStack(spacing: 20) {
            // 进度环
            ProgressCircle(progress: 1.0 - (focusManager.focusTimeRemaining / (25 * 60)))
            
            // 剩余时间
            Text(timeString(from: focusManager.focusTimeRemaining))
                .font(.system(size: 24, weight: .medium, design: .monospaced))
            
            // 警告提示
            Text("若此刻放弃，链条 #\(focusManager.currentChain + 1) 将清零")
                .font(.caption)
                .foregroundColor(.red)
                .multilineTextAlignment(.center)
            
            // 放弃按钮
            Button(action: focusManager.abandonFocusSession) {
                Text("放弃专注")
                    .foregroundColor(.white)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 12)
                    .background(Color.red)
                    .cornerRadius(25)
            }
        }
    }
    
    private func timeString(from timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct StartFocusView: View {
    @EnvironmentObject var focusManager: FocusManager
    @Binding var showDelayOptions: Bool
    
    var body: some View {
        VStack(spacing: 20) {
            Button(action: focusManager.startFocusSession) {
                Text("开始专注")
                    .font(.title2.weight(.bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
                    .background(Color.blue)
                    .cornerRadius(15)
            }
            
            Button(action: { showDelayOptions = true }) {
                Text("延迟启动")
                    .foregroundColor(.secondary)
            }
        }
        .sheet(isPresented: $showDelayOptions) {
            DelayStartView()
        }
    }
}

struct ProgressCircle: View {
    let progress: Double
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.gray.opacity(0.3), lineWidth: 10)
            
            Circle()
                .trim(from: 0, to: progress)
                .stroke(Color.blue, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut, value: progress)
        }
        .frame(width: 200, height: 200)
    }
}