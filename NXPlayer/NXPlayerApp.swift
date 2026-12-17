import SwiftUI

@main
struct NXPlayerApp: App {
    @StateObject private var store = MediaStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .preferredColorScheme(.dark)
        }
    }
}
