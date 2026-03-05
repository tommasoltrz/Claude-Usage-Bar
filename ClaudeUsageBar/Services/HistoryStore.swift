import Foundation

enum TimeRange: String, CaseIterable, Identifiable {
    case oneHour = "1h"
    case sixHours = "6h"
    case oneDay = "1d"
    case sevenDays = "7d"
    case thirtyDays = "30d"

    var id: String { rawValue }

    var seconds: TimeInterval {
        switch self {
        case .oneHour:    return 3_600
        case .sixHours:   return 21_600
        case .oneDay:     return 86_400
        case .sevenDays:  return 604_800
        case .thirtyDays: return 2_592_000
        }
    }
}

@Observable
class HistoryStore {
    private static let storageKey = "usageHistory"
    private(set) var entries: [HistoryEntry] = []

    init() {
        load()
    }

    func append(_ entry: HistoryEntry) {
        entries.append(entry)
        prune()
        save()
    }

    func entries(for range: TimeRange) -> [HistoryEntry] {
        let cutoff = Date.now.addingTimeInterval(-range.seconds)
        return entries.filter { $0.timestamp >= cutoff }
    }

    private func prune() {
        let cutoff = Date.now.addingTimeInterval(-30 * 24 * 3600)
        entries.removeAll { $0.timestamp < cutoff }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(data, forKey: Self.storageKey)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: Self.storageKey),
              let decoded = try? JSONDecoder().decode([HistoryEntry].self, from: data)
        else { return }
        entries = decoded
    }
}
