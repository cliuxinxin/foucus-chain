import SwiftUI

@main
struct FocusChainApp: App {
    let persistenceController = PersistenceController.shared
    
    init() {
        // 请求通知权限
        NotificationManager.shared.requestAuthorization()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}