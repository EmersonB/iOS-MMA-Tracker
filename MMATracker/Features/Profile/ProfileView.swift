import SwiftUI
import SwiftData
import FoundationModels

struct ProfileView: View {
    @Bindable var athlete: Athlete

    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var healthKit: HealthKitService

    var body: some View {
        NavigationStack {
            Form {
                Section("Athlete") {
                    TextField("Name", text: $athlete.name)
                    Stepper("Years training: \(athlete.experienceYears)", value: $athlete.experienceYears, in: 0...40)
                    HStack {
                        Text("Bodyweight (kg)")
                        Spacer()
                        TextField("optional", value: $athlete.bodyweightKg, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                }

                Section("Disciplines") {
                    ForEach(Discipline.allCases) { discipline in
                        Toggle(isOn: binding(for: discipline)) {
                            Label(discipline.displayName, systemImage: discipline.symbolName)
                        }
                    }
                }

                Section("Time budget") {
                    VStack(alignment: .leading) {
                        Text("Hours per week: \(athlete.weeklyTrainingHours, specifier: "%.1f")")
                        Slider(value: $athlete.weeklyTrainingHours, in: 2...20, step: 0.5)
                    }
                }

                Section("Primary goal") {
                    TextField("Goal", text: $athlete.primaryGoal, axis: .vertical)
                        .lineLimit(2...4)
                }

                Section("Apple Health") {
                    HStack {
                        Image(systemName: healthKit.isAuthorized ? "checkmark.seal.fill" : "exclamationmark.triangle")
                            .foregroundStyle(healthKit.isAuthorized ? .green : .orange)
                        Text(healthKit.isAuthorized ? "Connected" : "Not connected")
                    }
                    if !healthKit.isAuthorized {
                        Button("Connect Health") {
                            Task {
                                await healthKit.requestAuthorization()
                                await healthKit.refreshSnapshot()
                            }
                        }
                    }
                }

                Section("Apple Intelligence") {
                    AvailabilityRow()
                }
            }
            .navigationTitle("Profile")
            .onChange(of: athlete.name) { _, _ in try? modelContext.save() }
            .onChange(of: athlete.primaryGoal) { _, _ in try? modelContext.save() }
            .onChange(of: athlete.weeklyTrainingHours) { _, _ in try? modelContext.save() }
            .onChange(of: athlete.experienceYears) { _, _ in try? modelContext.save() }
        }
    }

    private func binding(for discipline: Discipline) -> Binding<Bool> {
        Binding(
            get: { athlete.disciplines.contains(discipline) },
            set: { isOn in
                var current = athlete.disciplines
                if isOn {
                    if !current.contains(discipline) { current.append(discipline) }
                } else {
                    current.removeAll { $0 == discipline }
                }
                athlete.disciplines = current
                try? modelContext.save()
            }
        )
    }
}

private struct AvailabilityRow: View {
    var body: some View {
        switch SystemLanguageModel.default.availability {
        case .available:
            Label("Available", systemImage: "checkmark.seal.fill")
                .foregroundStyle(.green)
        case .unavailable(.deviceNotEligible):
            Label("Device not eligible", systemImage: "xmark.seal")
                .foregroundStyle(.secondary)
        case .unavailable(.appleIntelligenceNotEnabled):
            Label("Turn on Apple Intelligence in Settings", systemImage: "exclamationmark.triangle")
                .foregroundStyle(.orange)
        case .unavailable(.modelNotReady):
            Label("Model downloading…", systemImage: "arrow.down.circle")
                .foregroundStyle(.secondary)
        case .unavailable:
            Label("Unavailable", systemImage: "xmark.seal")
                .foregroundStyle(.secondary)
        }
    }
}
