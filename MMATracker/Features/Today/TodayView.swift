import SwiftUI
import SwiftData

struct TodayView: View {
    let athlete: Athlete

    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var healthKit: HealthKitService
    @Query(sort: \WeeklyPlan.weekStartDate, order: .reverse) private var plans: [WeeklyPlan]

    @State private var showingLogSheet = false

    var body: some View {
        NavigationStack {
            List {
                Section("Recovery") {
                    RecoveryCard(snapshot: healthKit.lastSnapshot, isAuthorized: healthKit.isAuthorized)
                }

                Section("Today") {
                    if let session = todaysSession {
                        SessionRow(session: session)
                        Button {
                            showingLogSheet = true
                        } label: {
                            Label("Log this session", systemImage: "checkmark.circle.fill")
                        }
                    } else {
                        ContentUnavailableView(
                            "No session planned",
                            systemImage: "calendar.badge.exclamationmark",
                            description: Text("Generate a weekly plan from the Plan tab.")
                        )
                    }
                }
            }
            .navigationTitle("Hey, \(athlete.name)")
            .task {
                await healthKit.refreshSnapshot()
            }
            .sheet(isPresented: $showingLogSheet) {
                if let session = todaysSession {
                    LogSessionSheet(prefill: session)
                }
            }
        }
    }

    private var currentPlan: WeeklyPlan? {
        let monday = PlanMapper.mondayOfCurrentWeek()
        return plans.first { Calendar.current.isDate($0.weekStartDate, inSameDayAs: monday) }
            ?? plans.first
    }

    private var todaysSession: PlannedSession? {
        guard let plan = currentPlan else { return nil }
        let weekday = Calendar.current.component(.weekday, from: .now)
        let mondayOffset = (weekday + 5) % 7 // Sun=1 → 6, Mon=2 → 0, …
        return plan.sessions.first { $0.dayOffset == mondayOffset }
    }
}

private struct RecoveryCard: View {
    let snapshot: RecoverySnapshot
    let isAuthorized: Bool

    var body: some View {
        if !isAuthorized {
            Label("Connect Apple Health to see recovery", systemImage: "heart.text.square")
                .foregroundStyle(.secondary)
        } else {
            VStack(alignment: .leading, spacing: 6) {
                Text(snapshot.humanSummary)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.vertical, 4)
        }
    }
}

private struct SessionRow: View {
    let session: PlannedSession

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: session.type.symbolName)
                .font(.title2)
                .foregroundStyle(session.type.tint)
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 2) {
                Text(session.type.displayName)
                    .font(.headline)
                Text(session.focus)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text("\(session.durationMin) min · RPE \(session.intensity)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

private struct LogSessionSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var healthKit: HealthKitService

    let prefill: PlannedSession

    @State private var rpe: Int = 6
    @State private var soreness: Int = 1
    @State private var duration: Int = 60
    @State private var notes: String = ""

    init(prefill: PlannedSession) {
        self.prefill = prefill
        _duration = State(initialValue: prefill.durationMin)
        _rpe = State(initialValue: prefill.intensity)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Session") {
                    Label(prefill.type.displayName, systemImage: prefill.type.symbolName)
                        .foregroundStyle(prefill.type.tint)
                    Text(prefill.focus)
                        .foregroundStyle(.secondary)
                }
                Section("How did it go?") {
                    Stepper("Duration: \(duration) min", value: $duration, in: 5...240, step: 5)
                    Stepper("RPE (1–10): \(rpe)", value: $rpe, in: 1...10)
                    Stepper("Soreness (0–5): \(soreness)", value: $soreness, in: 0...5)
                    TextField("Notes", text: $notes, axis: .vertical)
                        .lineLimit(2...5)
                }
            }
            .navigationTitle("Log session")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { Task { await save() } }
                }
            }
        }
    }

    private func save() async {
        let logged = LoggedSession(
            date: .now,
            type: prefill.type,
            discipline: prefill.discipline,
            durationMin: duration,
            rpe: rpe,
            soreness: soreness,
            notes: notes
        )
        if healthKit.isAuthorized {
            logged.healthKitWorkoutUUID = try? await healthKit.saveWorkout(logged)
        }
        modelContext.insert(logged)
        try? modelContext.save()
        dismiss()
    }
}
