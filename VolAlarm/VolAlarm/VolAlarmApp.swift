import SwiftUI
import SwiftData

@main
struct VolAlarmApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([Alarm.self])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    @State private var store = AlarmStore()

    var body: some Scene {
        WindowGroup {
            AlarmListView()
                .environment(store)
        }
        .modelContainer(sharedModelContainer)
    }
}
