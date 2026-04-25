import SwiftUI
import SwiftData
import FoundationModels

struct GeneratePlanSheet: View {
    let athlete: Athlete

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var healthKit: HealthKitService

    @State private var phase: Phase = .idle
    private let generator = PlanGenerator()

    enum Phase: Equatable {
        case idle
        case generating
        case ready(GenerableWeeklyPlan)
        case error(String)
    }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("New plan")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { dismiss() }
                    }
                    if case .ready(let preview) = phase {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Save") { save(preview) }
                        }
                    }
                }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch phase {
        case .idle:
            idleView
        case .generating:
            VStack(spacing: 16) {
                ProgressView()
                Text("Generating with on-device AI…")
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .ready(let plan):
            previewList(plan)
        case .error(let message):
            ContentUnavailableView {
                Label("Couldn't generate", systemImage: "exclamationmark.triangle")
            } description: {
                Text(message)
            } actions: {
                Button("Try again") { Task { await generate() } }
            }
        }
    }

    private var idleView: some View {
        VStack(spacing: 20) {
            Image(systemName: "sparkles")
                .font(.system(size: 48))
                .foregroundStyle(.tint)
            Text("Generate a balanced 7-day plan from your profile and recent recovery data.")
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            availabilityNote
            Button {
                Task { await generate() }
            } label: {
                Label("Generate plan", systemImage: "wand.and.stars")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(!isModelAvailable)
            .padding(.horizontal)
        }
        .padding()
    }

    @ViewBuilder
    private var availabilityNote: some View {
        switch generator.availability() {
        case .available:
            EmptyView()
        case .unavailable(let reason):
            Label(unavailabilityMessage(for: reason), systemImage: "info.circle")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
    }

    private var isModelAvailable: Bool {
        if case .available = generator.availability() { return true }
        return false
    }

    private func unavailabilityMessage(for reason: SystemLanguageModel.Availability.UnavailableReason) -> String {
        switch reason {
        case .deviceNotEligible:
            "This device doesn't support Apple Intelligence."
        case .appleIntelligenceNotEnabled:
            "Turn on Apple Intelligence in Settings to enable plan generation."
        case .modelNotReady:
            "Apple Intelligence model is still downloading. Try again shortly."
        @unknown default:
            "Apple Intelligence is unavailable right now."
        }
    }

    private func previewList(_ plan: GenerableWeeklyPlan) -> some View {
        List {
            Section("Rationale") {
                Text(plan.rationale)
            }
            Section("Sessions") {
                ForEach(Array(plan.sessions.enumerated()), id: \.offset) { _, session in
                    VStack(alignment: .leading) {
                        Text("\(dayName(offset: session.dayOffset)) · \(session.type.capitalized)")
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
    }

    private func dayName(offset: Int) -> String {
        let names = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
        return names[max(0, min(6, offset))]
    }

    private func generate() async {
        phase = .generating
        await healthKit.refreshSnapshot()
        do {
            let result = try await generator.generate(
                for: athlete,
                recovery: healthKit.lastSnapshot
            )
            phase = .ready(result)
        } catch {
            phase = .error(error.localizedDescription)
        }
    }

    private func save(_ generated: GenerableWeeklyPlan) {
        let weekStart = PlanMapper.mondayOfCurrentWeek()
        let descriptor = FetchDescriptor<WeeklyPlan>()
        if let existing = try? modelContext.fetch(descriptor) {
            for plan in existing where Calendar.current.isDate(plan.weekStartDate, inSameDayAs: weekStart) {
                modelContext.delete(plan)
            }
        }
        let newPlan = PlanMapper.makePlan(from: generated, weekStart: weekStart)
        modelContext.insert(newPlan)
        try? modelContext.save()
        dismiss()
    }
}
