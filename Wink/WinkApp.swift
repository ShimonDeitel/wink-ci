import SwiftUI

@main
struct WinkApp: App {
    @StateObject private var store = WinkStore()
    @StateObject private var purchases = PurchaseManager()
    @AppStorage("wink_haptics_enabled") private var hapticsEnabled: Bool = true

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(store)
                .environmentObject(purchases)
                .preferredColorScheme(.dark)
                .onAppear {
                    Haptics.enabled = hapticsEnabled
                }
        }
    }
}
