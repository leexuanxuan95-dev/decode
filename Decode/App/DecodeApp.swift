import SwiftUI

@main
struct DecodeApp: App {
    @StateObject private var app = AppStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(app)
                .tint(DecodeTheme.translation)
                .task { await app.refreshEntitlements() }
        }
    }
}
