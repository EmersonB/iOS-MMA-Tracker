import SwiftUI
import SwiftData

struct PlanView: View {
    let athlete: Athlete

    @Environment(\.modelContext) private var modelContext
    @Query(sort: \WeeklyPlan.weekStartDate, order: .reverse) private var plans: [WeeklyPlan]

    @State private var showingGenerate = false

    var body: some View {
        NavigationStack {
            Group {
                if let plan = currentPlan {
                    List {
                        Section("This week") {
                            Text(plan.rationale)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Text("Generated \(plan.generatedAt, style: .relative) ago")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        ForEach(0..<7, id: \.self) { offset in
                            Section(dayName(offset: offset)) {
                                let sessions = plan.sessions.filter { $0.dayOffset == offset }
                                if sessions.isEmpty {
                                    Text("Rest")
                                        .foregroundStyle(.secondary)
                                } else {
                                    ForEach(sessions) { session in
                                        PlannedSessionRow(session: session)
                                    }
                                }
                            }
                        }
                    }
                } else {
                    ContentUnavailableView {
                        Label("No plan yet", systemImage: "calendar.badge.plus")
                    } description: {
                        Text("Generate your first weekly plan to get started.")
                    }
                }
            }
            .navigationTitle("Plan")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingGenerate = true
                    } label: {
                        Label("Generate", systemImage: "sparkles")
                    }
                }
            }
            .sheet(isPresented: $showingGenerate) {
                GeneratePlanSheet(athlete: athlete)
            }
        }
    }

    private var currentPlan: WeeklyPlan? {
        let monday = PlanMapper.mondayOfCurrentWeek()
        return plans.first { Calendar.current.isDate($0.weekStartDate, inSameDayAs: monday) }
            ?? plans.first
    }

    private func dayName(offset: Int) -> String {
        let names = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]
        return names[max(0, min(6, offset))]
    }
}

struct PlannedSessionRow: View {
    let session: PlannedSession

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: session.type.symbolName)
                .foregroundStyle(session.type.tint)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(session.type.displayName)
                    .font(.headline)
                Text(session.focus)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(session.durationMin) min")
                    .font(.caption)
                Text("RPE \(session.intensity)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
