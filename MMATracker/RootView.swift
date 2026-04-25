import SwiftUI
import SwiftData

struct RootView: View {
    @Query private var athletes: [Athlete]

    var body: some View {
        if let athlete = athletes.first {
            MainTabView(athlete: athlete)
        } else {
            OnboardingView()
        }
    }
}

struct MainTabView: View {
    let athlete: Athlete

    var body: some View {
        TabView {
            TodayView(athlete: athlete)
                .tabItem { Label("Today", systemImage: "sun.max.fill") }

            PlanView(athlete: athlete)
                .tabItem { Label("Plan", systemImage: "calendar") }

            HistoryView()
                .tabItem { Label("History", systemImage: "clock.arrow.circlepath") }

            ProfileView(athlete: athlete)
                .tabItem { Label("Profile", systemImage: "person.crop.circle") }
        }
    }
}
