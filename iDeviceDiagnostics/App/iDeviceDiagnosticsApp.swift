import SwiftUI

@main
struct iDeviceDiagnosticsApp: App {
    @StateObject private var store = ResultStore()
    @StateObject private var language = LanguageStore.shared
    @StateObject private var run = RunAllSession()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(store)
                .environmentObject(language)
                .environmentObject(run)
        }
    }
}
