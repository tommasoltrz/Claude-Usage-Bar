import Foundation

struct HistoryEntry: Codable, Identifiable {
    let id: UUID
    let timestamp: Date
    let fiveHourUtilization: Double
    let sevenDayUtilization: Double

    init(timestamp: Date = .now, fiveHourUtilization: Double, sevenDayUtilization: Double) {
        self.id = UUID()
        self.timestamp = timestamp
        self.fiveHourUtilization = fiveHourUtilization
        self.sevenDayUtilization = sevenDayUtilization
    }
}
