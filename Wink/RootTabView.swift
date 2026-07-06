import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            WinkHomeView()
                .tabItem {
                    Label("Vault", systemImage: "lock.fill")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
        .tint(WKTheme.coral)
        .onAppear {
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor(WKTheme.surface)
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}

#Preview {
    RootTabView()
        .environmentObject(WinkStore())
        .environmentObject(PurchaseManager())
}
