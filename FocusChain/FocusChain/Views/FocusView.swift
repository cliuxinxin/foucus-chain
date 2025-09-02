import SwiftUI

struct FocusView: View {
    @EnvironmentObject var focusManager: FocusManager
    @State private var showDelayOptions = false
    @State private var showExceptionDecision = false
    @State private var currentExceptionType = ""
    @State private var showExceptionInput = false
    @State private var exceptionInputText = ""
    
    var body: some View {
        VStack(spacing: 30) {
            // 神圣链条显示
            SacredChainView(
                chainNumber: focusManager.currentChain,
                pressureLevel: focusManager.chainPressureLevel
            )
            
            if focusManager.isFocusing {
                // 专注中界面
                FocusInProgressView(showExceptionInput: $showExceptionInput)
            } else {
                // 开始专注界面
                StartFocusView(showDelayOptions: $showDelayOptions)
            }
        }
        .padding()
        .sheet(isPresented: $showExceptionDecision) {
            ExceptionDecisionView(exceptionType: currentExceptionType)
        }
        .alert("输入干扰类型", isPresented: $showExceptionInput) {
            TextField("例如：接听电话、回复消息等", text: $exceptionInputText)
            Button("确定") {
                if !exceptionInputText.isEmpty {
                    handleExceptionInput(exceptionInputText)
                    exceptionInputText = ""
                }
            }
            Button("取消", role: .cancel) {
                exceptionInputText = ""
            }
        } message: {
            Text("请描述您遇到的干扰类型")
        }
    }
    
    func handleExceptionInput(_ exceptionType: String) {
        let result = focusManager.checkAndHandleException(exceptionType: exceptionType)
        
        switch result {
        case .allowed:
            // 已有允许规则，直接放行
            break
        case .denied:
            // 已有拒绝规则，终止链条
            focusManager.abandonFocusSession()
        case .needsDecision:
            // 需要用户决定
            currentExceptionType = exceptionType
            showExceptionDecision = true
        }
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
    @Binding var showExceptionInput: Bool
    
    var body: some View {
        VStack(spacing: 20) {
            // 神圣进度环
            SacredProgressRing(
                progress: 1.0 - (focusManager.focusTimeRemaining / (25 * 60)),
                chainNumber: focusManager.currentChain
            )
            
            // 剩余时间
            Text(timeString(from: focusManager.focusTimeRemaining))
                .font(.system(size: 24, weight: .medium, design: .monospaced))
            
            // 价值压缩反馈
            Text(focusManager.valueCompressionMessage)
                .font(.caption)
                .foregroundColor(.red)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            // 干扰按钮
            Button(action: { showExceptionInput = true }) {
                HStack {
                    Image(systemName: "exclamationmark.triangle")
                    Text("遇到干扰")
                }
                .font(.caption)
                .foregroundColor(.orange)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.orange, lineWidth: 1)
                )
            }
            
            Spacer().frame(height: 20)
            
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
    @State private var ritualAnimation = false
    
    var body: some View {
        VStack(spacing: 30) {
            // 仪式化的开始按钮
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    ritualAnimation = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    focusManager.startFocusSession()
                }
            }) {
                VStack(spacing: 12) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 30))
                        .foregroundColor(.white)
                        .scaleEffect(ritualAnimation ? 1.2 : 1.0)
                    
                    Text("开启神圣专注")
                        .font(.title2.weight(.bold))
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 25)
                .background(
                    LinearGradient(
                        colors: [.blue, .purple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(20)
                .shadow(color: .blue.opacity(0.3), radius: 10, x: 0, y: 5)
                .scaleEffect(ritualAnimation ? 0.95 : 1.0)
            }
            
            // 价值压缩提示
            if !focusManager.valueCompressionMessage.isEmpty {
                Text(focusManager.valueCompressionMessage)
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            Button(action: { showDelayOptions = true }) {
                HStack {
                    Image(systemName: "clock")
                    Text("延迟启动")
                }
                .font(.footnote)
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