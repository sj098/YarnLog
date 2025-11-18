import SwiftUI
import SwiftData

@main
struct YarnLogApp: App {
    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
        .modelContainer(for: [YarnStash.self, Project.self, Pattern.self, ColorPalette.self])
    }
}
