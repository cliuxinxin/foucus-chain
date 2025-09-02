import SwiftUI

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var focusManager = FocusManager()
    
    var body: some View {
        TabView {
            FocusView()
                .tabItem {
                    Label("专注", systemImage: "timer")
                }
            
            StatsView()
                .tabItem {
                    Label("统计", systemImage: "chart.bar")
                }
            
            SettingsView()
                .tabItem {
                    Label("设置", systemImage: "gearshape")
                }
        }
        .environmentObject(focusManager)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}