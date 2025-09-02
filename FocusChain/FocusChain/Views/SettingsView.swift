import SwiftUI

struct SettingsView: View {
    @AppStorage("focusDuration") private var focusDuration = 25
    @AppStorage("enableColdChain") private var enableColdChain = true
    @AppStorage("coldChainRecoveryDays") private var coldChainRecoveryDays = 3
    @AppStorage("coldChainRecoverySessions") private var coldChainRecoverySessions = 2
    
    var body: some View {
        NavigationView {
            Form {
                Section("专注设置") {
                    Picker("专注时长", selection: $focusDuration) {
                        Text("25分钟").tag(25)
                        Text("30分钟").tag(30)
                        Text("45分钟").tag(45)
                        Text("60分钟").tag(60)
                    }
                }
                
                Section("冷链恢复设置") {
                    Toggle("启用冷链恢复", isOn: $enableColdChain)
                    
                    if enableColdChain {
                        Stepper("恢复天数: \(coldChainRecoveryDays)天", 
                               value: $coldChainRecoveryDays, in: 1...7)
                        
                        Stepper("需要完成次数: \(coldChainRecoverySessions)次", 
                               value: $coldChainRecoverySessions, in: 1...5)
                    }
                }
                
                Section("数据管理") {
                    Button("导出数据") {
                        exportData()
                    }
                    
                    Button("清除所有数据", role: .destructive) {
                        // 实现数据清除
                    }
                }
                
                Section("关于") {
                    HStack {
                        Text("版本")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                    
                    Link("用户协议", destination: URL(string: "https://example.com/terms")!)
                    Link("隐私政策", destination: URL(string: "https://example.com/privacy")!)
                }
            }
            .navigationTitle("设置")
        }
    }
    
    private func exportData() {
        // 实现数据导出功能
        print("导出数据功能待实现")
    }
}