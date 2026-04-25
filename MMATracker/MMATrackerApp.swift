import SwiftUI
import SwiftData

@main
struct MMATrackerApp: App {
    @StateObject private var healthKit = HealthKitService.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(healthKit)
        }
        .modelContainer(for: [
            Athlete.self,
            WeeklyPlan.self,
            PlannedSession.self,
            LoggedSession.self
        ])
    }
}
