import SwiftUI

struct SacredChainView: View {
    let chainNumber: Int
    let pressureLevel: FocusManager.ChainPressureLevel
    @State private var pulseAnimation = false
    @State private var glowAnimation = false
    
    var body: some View {
        VStack(spacing: 16) {
            // 神圣光环效果
            ZStack {
                // 外层光环
                Circle()
                    .stroke(pressureGradient, lineWidth: 3)
                    .frame(width: 120, height: 120)
                    .opacity(glowAnimation ? 0.8 : 0.4)
                    .scaleEffect(glowAnimation ? 1.1 : 1.0)
                    .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: glowAnimation)
                
                // 中层装饰
                Circle()
                    .stroke(Color.white.opacity(0.3), lineWidth: 1)
                    .frame(width: 100, height: 100)
                
                // 链条编号
                VStack(spacing: 4) {
                    Text("链条")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    
                    Text("#\(chainNumber)")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(chainColor)
                        .scaleEffect(pulseAnimation ? 1.05 : 1.0)
                        .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: pulseAnimation)
                }
            }
            
            // 压力等级指示
            HStack(spacing: 4) {
                ForEach(0..<5, id: \.self) { index in
                    Circle()
                        .fill(index < pressureLevelValue ? pressureColor : Color.gray.opacity(0.3))
                        .frame(width: 8, height: 8)
                }
            }
            
            Text(pressureLevel.description)
                .font(.caption)
                .foregroundColor(pressureColor)
        }
        .onAppear {
            pulseAnimation = true
            glowAnimation = true
        }
    }
    
    private var chainColor: Color {
        switch chainNumber {
        case 0: return .orange
        case 1...3: return .green
        case 4...9: return .blue
        case 10...29: return .purple
        default: return .red
        }
    }
    
    private var pressureColor: Color {
        switch pressureLevel {
        case .none: return .gray
        case .low: return .green
        case .medium: return .yellow
        case .high: return .orange
        case .critical: return .red
        }
    }
    
    private var pressureGradient: LinearGradient {
        LinearGradient(
            colors: [pressureColor.opacity(0.8), pressureColor.opacity(0.3)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    private var pressureLevelValue: Int {
        switch pressureLevel {
        case .none: return 0
        case .low: return 1
        case .medium: return 2
        case .high: return 3
        case .critical: return 4
        }
    }
}

struct SacredProgressRing: View {
    let progress: Double
    let chainNumber: Int
    
    var body: some View {
        ZStack {
            // 背景圆环
            Circle()
                .stroke(Color.gray.opacity(0.2), lineWidth: 12)
            
            // 进度圆环
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    AngularGradient(
                        colors: [.blue, .purple, .blue],
                        center: .center,
                        startAngle: .degrees(-90),
                        endAngle: .degrees(270)
                    ),
                    style: StrokeStyle(lineWidth: 12, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 1), value: progress)
            
            // 中心内容
            VStack(spacing: 8) {
                Text("守护中")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("#\(chainNumber + 1)")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
            }
        }
        .frame(width: 180, height: 180)
    }
}