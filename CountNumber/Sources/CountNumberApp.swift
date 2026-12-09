import SwiftUI

@main
struct CountNumberApp: App {
    @StateObject private var store = ShoppingStore()
    @StateObject private var settings = SettingsStore()

    var body: some Scene {
        WindowGroup {
            TabView {
                BatchListView()
                    .tabItem { Label("清单", systemImage: "list.bullet.rectangle") }
                SummaryView()
                    .tabItem { Label("汇总", systemImage: "chart.pie") }
                SettingsView()
                    .tabItem { Label("设置", systemImage: "gearshape") }
            }
            .environmentObject(store)
            .environmentObject(settings)
        }
    }
}
