import SwiftUI
import SwiftData

@main
struct YarnLogApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            YarnStash.self,
            Project.self,
            Pattern.self,
            ColorPalette.self
        ])
        
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            cloudKitDatabase: .automatic
        )
        
        do {
            let container = try ModelContainer(
                for: schema,
                configurations: [modelConfiguration]
            )
            print("✅ CloudKit enabled successfully!")
            return container
        } catch {
            print("❌ Failed to create ModelContainer: \(error)")
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
    
    var body: some Scene {
            WindowGroup {
                MainTabView()
                    .onAppear {
                        checkICloudStatus()
                    }
            }
            .modelContainer(sharedModelContainer)
        }
        
        private func checkICloudStatus() {
            if FileManager.default.ubiquityIdentityToken != nil {
                print("✅ User is signed into iCloud - sync enabled")
            } else {
                print("⚠️ User NOT signed into iCloud - local storage only")
            }
        }
    }
