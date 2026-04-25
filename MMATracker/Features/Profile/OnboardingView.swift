import SwiftUI
import SwiftData

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var healthKit: HealthKitService

    @State private var name: String = ""
    @State private var disciplines: Set<Discipline> = []
    @State private var experienceYears: Int = 1
    @State private var weeklyHours: Double = 6
    @State private var goal: String = ""
    @State private var bodyweight: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("About you") {
                    TextField("Name", text: $name)
                    Stepper("Years training: \(experienceYears)", value: $experienceYears, in: 0...40)
                    TextField("Bodyweight (kg, optional)", text: $bodyweight)
                        .keyboardType(.decimalPad)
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
                        Text("Hours per week: \(weeklyHours, specifier: "%.1f")")
                        Slider(value: $weeklyHours, in: 2...20, step: 0.5)
                    }
                }

                Section("Primary goal") {
                    TextField("e.g. Compete amateur kickboxing in 6 months", text: $goal, axis: .vertical)
                        .lineLimit(2...4)
                }

                Section {
                    Button("Get started") {
                        Task { await save() }
                    }
                    .disabled(!isValid)
                }
            }
            .navigationTitle("Welcome")
        }
    }

    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
            && !disciplines.isEmpty
            && !goal.trimmingCharacters(in: .whitespaces).isEmpty
    }

    private func binding(for discipline: Discipline) -> Binding<Bool> {
        Binding(
            get: { disciplines.contains(discipline) },
            set: { isOn in
                if isOn { disciplines.insert(discipline) } else { disciplines.remove(discipline) }
            }
        )
    }

    private func save() async {
        let bw = Double(bodyweight.replacingOccurrences(of: ",", with: "."))
        let athlete = Athlete(
            name: name,
            disciplines: Array(disciplines),
            experienceYears: experienceYears,
            weeklyTrainingHours: weeklyHours,
            primaryGoal: goal,
            bodyweightKg: bw
        )
        modelContext.insert(athlete)
        try? modelContext.save()
        await healthKit.requestAuthorization()
        await healthKit.refreshSnapshot()
    }
}
