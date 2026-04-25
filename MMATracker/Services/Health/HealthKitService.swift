import Foundation
import HealthKit

@MainActor
final class HealthKitService: ObservableObject {
    static let shared = HealthKitService()

    @Published private(set) var isAuthorized: Bool = false
    @Published private(set) var lastSnapshot: RecoverySnapshot = .empty

    private let store = HKHealthStore()

    private var readTypes: Set<HKObjectType> {
        var types: Set<HKObjectType> = [
            HKObjectType.workoutType(),
            HKQuantityType.quantityType(forIdentifier: .heartRateVariabilitySDNN)!,
            HKQuantityType.quantityType(forIdentifier: .restingHeartRate)!,
            HKCategoryType.categoryType(forIdentifier: .sleepAnalysis)!
        ]
        if let bodyMass = HKQuantityType.quantityType(forIdentifier: .bodyMass) {
            types.insert(bodyMass)
        }
        return types
    }

    private var writeTypes: Set<HKSampleType> {
        [HKObjectType.workoutType()]
    }

    var isAvailable: Bool {
        HKHealthStore.isHealthDataAvailable()
    }

    func requestAuthorization() async {
        guard isAvailable else { return }
        do {
            try await store.requestAuthorization(toShare: writeTypes, read: readTypes)
            isAuthorized = true
        } catch {
            isAuthorized = false
        }
    }

    func refreshSnapshot() async {
        guard isAvailable else {
            lastSnapshot = .empty
            return
        }
        async let hrv = average(quantityIdentifier: .heartRateVariabilitySDNN, unit: HKUnit.secondUnit(with: .milli), days: 7)
        async let rhr = average(quantityIdentifier: .restingHeartRate, unit: HKUnit.count().unitDivided(by: .minute()), days: 7)
        async let sleep = averageSleepHours(days: 7)
        async let workout = totalWorkoutMinutes(days: 7)

        let snapshot = await RecoverySnapshot(
            avgHRVms: hrv,
            avgRestingHR: rhr,
            avgSleepHours: sleep,
            totalWorkoutMinutesLast7Days: workout,
            capturedAt: .now
        )
        lastSnapshot = snapshot
    }

    func saveWorkout(_ logged: LoggedSession) async throws -> UUID {
        let activity = activityType(for: logged.type, discipline: logged.discipline)
        let end = logged.date
        let start = end.addingTimeInterval(-Double(logged.durationMin) * 60)

        let configuration = HKWorkoutConfiguration()
        configuration.activityType = activity

        let builder = HKWorkoutBuilder(healthStore: store, configuration: configuration, device: .local())
        try await builder.beginCollection(at: start)
        try await builder.endCollection(at: end)
        let workout = try await builder.finishWorkout()
        guard let uuid = workout?.uuid else {
            throw NSError(domain: "MMATracker.HealthKit", code: -1)
        }
        return uuid
    }

    private func activityType(for type: SessionType, discipline: Discipline?) -> HKWorkoutActivityType {
        switch type {
        case .lifting: return .traditionalStrengthTraining
        case .conditioning: return .highIntensityIntervalTraining
        case .mobility: return .flexibility
        case .rest: return .other
        case .skill, .sparring:
            switch discipline {
            case .kickboxing: return .kickboxing
            case .bjj, .mma: return .martialArts
            case .none: return .martialArts
            }
        }
    }

    private func average(
        quantityIdentifier: HKQuantityTypeIdentifier,
        unit: HKUnit,
        days: Int
    ) async -> Double? {
        guard let type = HKQuantityType.quantityType(forIdentifier: quantityIdentifier) else { return nil }
        let end = Date()
        let start = Calendar.current.date(byAdding: .day, value: -days, to: end) ?? end
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: .strictStartDate)

        return await withCheckedContinuation { continuation in
            let query = HKStatisticsQuery(
                quantityType: type,
                quantitySamplePredicate: predicate,
                options: .discreteAverage
            ) { _, statistics, _ in
                let value = statistics?.averageQuantity()?.doubleValue(for: unit)
                continuation.resume(returning: value)
            }
            store.execute(query)
        }
    }

    private func averageSleepHours(days: Int) async -> Double? {
        guard let type = HKCategoryType.categoryType(forIdentifier: .sleepAnalysis) else { return nil }
        let end = Date()
        let start = Calendar.current.date(byAdding: .day, value: -days, to: end) ?? end
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: .strictStartDate)

        return await withCheckedContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: type,
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: nil
            ) { _, samples, _ in
                guard let samples = samples as? [HKCategorySample], !samples.isEmpty else {
                    continuation.resume(returning: nil)
                    return
                }
                let asleepValues: Set<Int> = [
                    HKCategoryValueSleepAnalysis.asleepCore.rawValue,
                    HKCategoryValueSleepAnalysis.asleepDeep.rawValue,
                    HKCategoryValueSleepAnalysis.asleepREM.rawValue,
                    HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue
                ]
                let asleepSeconds = samples
                    .filter { asleepValues.contains($0.value) }
                    .reduce(0.0) { $0 + $1.endDate.timeIntervalSince($1.startDate) }
                let avg = asleepSeconds / Double(days) / 3600.0
                continuation.resume(returning: avg > 0 ? avg : nil)
            }
            store.execute(query)
        }
    }

    private func totalWorkoutMinutes(days: Int) async -> Int {
        let end = Date()
        let start = Calendar.current.date(byAdding: .day, value: -days, to: end) ?? end
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: .strictStartDate)

        return await withCheckedContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: .workoutType(),
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: nil
            ) { _, samples, _ in
                let workouts = (samples as? [HKWorkout]) ?? []
                let totalSeconds = workouts.reduce(0.0) { $0 + $1.duration }
                continuation.resume(returning: Int(totalSeconds / 60))
            }
            store.execute(query)
        }
    }
}
