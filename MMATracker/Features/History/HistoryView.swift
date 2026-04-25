import SwiftUI
import SwiftData

struct HistoryView: View {
    @Query(sort: \LoggedSession.date, order: .reverse) private var sessions: [LoggedSession]

    var body: some View {
        NavigationStack {
            Group {
                if sessions.isEmpty {
                    ContentUnavailableView(
                        "Nothing logged yet",
                        systemImage: "clock.arrow.circlepath",
                        description: Text("Sessions you log will appear here.")
                    )
                } else {
                    List {
                        Section("Last 7 days") {
                            WeekSummaryView(sessions: lastWeek)
                        }
                        Section("All sessions") {
                            ForEach(sessions) { session in
                                LoggedSessionRow(session: session)
                            }
                        }
                    }
                }
            }
            .navigationTitle("History")
        }
    }

    private var lastWeek: [LoggedSession] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -7, to: .now) ?? .now
        return sessions.filter { $0.date >= cutoff }
    }
}

private struct WeekSummaryView: View {
    let sessions: [LoggedSession]

    var body: some View {
        let totals = Dictionary(grouping: sessions, by: \.type)
            .mapValues { $0.reduce(0) { $0 + $1.durationMin } }
        VStack(alignment: .leading, spacing: 6) {
            ForEach(SessionType.allCases) { type in
                if let minutes = totals[type], minutes > 0 {
                    HStack {
                        Label(type.displayName, systemImage: type.symbolName)
                            .foregroundStyle(type.tint)
                        Spacer()
                        Text("\(minutes) min")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            if totals.values.allSatisfy({ $0 == 0 }) {
                Text("No sessions logged this week.")
                    .foregroundStyle(.secondary)
            }
        }
    }
}

private struct LoggedSessionRow: View {
    let session: LoggedSession

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: session.type.symbolName)
                .foregroundStyle(session.type.tint)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(session.type.displayName)
                    .font(.headline)
                Text(session.date, style: .date)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if !session.notes.isEmpty {
                    Text(session.notes)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(session.durationMin) min")
                    .font(.caption)
                Text("RPE \(session.rpe)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
