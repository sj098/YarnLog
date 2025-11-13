import SwiftUI
import SwiftData

@main
struct YarnLogApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [])
    }
}
