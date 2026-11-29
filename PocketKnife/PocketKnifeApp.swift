import SwiftUI

@main
struct PocketKnifeApp: App {
    @StateObject private var store = ProjectStore()

    var body: some Scene {
        WindowGroup {
            MainScreen()
                .environmentObject(store)
                .preferredColorScheme(.dark)
        }
    }
}
