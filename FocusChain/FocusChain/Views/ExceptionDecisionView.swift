import SwiftUI

struct ExceptionDecisionView: View {
    @EnvironmentObject var focusManager: FocusManager
    @Environment(\.dismiss) var dismiss
    
    let exceptionType: String
    @State private var userNotes: String = ""
    @State private var isDeciding = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                // 标题和警告
                VStack(spacing: 16) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.orange)
                    
                    Text("遇到干扰")
                        .font(.title.bold())
                    
                    Text("\"\(exceptionType)\"")
                        .font(.headline)
                        .foregroundColor(.secondary)
                        .padding(.horizontal)
                        .padding(.vertical, 8)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                }
                
                // 当前链条状态
                VStack(spacing: 8) {
                    Text("当前链条状态")
                        .font(.headline)
                    
                    Text("#\(focusManager.currentChain + 1)")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(.blue)
                    
                    Text(focusManager.valueCompressionMessage)
                        .font(.caption)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                }
                
                // 判例机制说明
                VStack(alignment: .leading, spacing: 12) {
                    Text("下必为例判例机制")
                        .font(.headline)
                    
                    Text("• 选择'放行'：该类型干扰将成为永久例外规则")
                    Text("• 选择'终止'：立即中断专注，链条清零")
                    Text("• 此决策将影响未来所有专注任务")
                }
                .font(.footnote)
                .foregroundColor(.secondary)
                .padding()
                .background(Color.blue.opacity(0.1))
                .cornerRadius(12)
                
                Spacer()
                
                // 决策按钮
                VStack(spacing: 16) {
                    Button(action: allowException) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                            Text("放行 - 创建例外规则")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.green)
                        .cornerRadius(12)
                    }
                    .disabled(isDeciding)
                    
                    Button(action: terminateChain) {
                        HStack {
                            Image(systemName: "xmark.circle.fill")
                            Text("终止链条")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.red)
                        .cornerRadius(12)
                    }
                    .disabled(isDeciding)
                }
            }
            .padding()
            .navigationTitle("判例决策")
            .navigationBarTitleDisplayMode(.inline)
        }
        .interactiveDismissDisabled(true)
    }
    
    private func allowException() {
        isDeciding = true
        
        focusManager.createExceptionRule(
            exceptionType: exceptionType,
            isAllowed: true,
            notes: userNotes.isEmpty ? nil : userNotes
        )
        
        dismiss()
    }
    
    private func terminateChain() {
        isDeciding = true
        focusManager.abandonFocusSession()
        dismiss()
    }
}