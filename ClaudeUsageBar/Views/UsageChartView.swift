import SwiftUI
import Charts

struct UsageChartView: View {
    let entries: [HistoryEntry]
    let timeRange: TimeRange

    private var xDomain: ClosedRange<Date> {
        let now = Date.now
        return now.addingTimeInterval(-timeRange.seconds)...now
    }

    private var xAxisStride: (Calendar.Component, Int) {
        switch timeRange {
        case .oneHour:    return (.minute, 15)
        case .sixHours:   return (.hour, 1)
        case .oneDay:     return (.hour, 6)
        case .sevenDays:  return (.day, 1)
        case .thirtyDays: return (.day, 7)
        }
    }

    private var xAxisFormat: Date.FormatStyle {
        switch timeRange {
        case .oneHour, .sixHours:
            return .dateTime.hour().minute()
        case .oneDay:
            return .dateTime.hour()
        case .sevenDays:
            return .dateTime.weekday(.abbreviated).day()
        case .thirtyDays:
            return .dateTime.month(.abbreviated).day()
        }
    }

    var body: some View {
        if entries.isEmpty {
            ContentUnavailableView("No Data Yet", systemImage: "chart.line.uptrend.xyaxis", description: Text("Usage history will appear after a few refreshes."))
                .frame(height: 160)
        } else {
            VStack(spacing: 6) {
            Chart {
                ForEach(entries) { entry in
                    LineMark(
                        x: .value("Time", entry.timestamp),
                        y: .value("Usage", entry.fiveHourUtilization),
                        series: .value("Window", "5h")
                    )
                    .foregroundStyle(.blue)
                    .interpolationMethod(.monotone)

                    LineMark(
                        x: .value("Time", entry.timestamp),
                        y: .value("Usage", entry.sevenDayUtilization),
                        series: .value("Window", "7d")
                    )
                    .foregroundStyle(.orange)
                    .interpolationMethod(.monotone)
                }
            }
            .chartXScale(domain: xDomain)
            .chartXAxis {
                let (component, count) = xAxisStride
                AxisMarks(values: .stride(by: component, count: count)) { _ in
                    AxisGridLine()
                    AxisValueLabel(format: xAxisFormat)
                        .font(.caption2)
                }
            }
            .chartYScale(domain: 0...100)
            .chartYAxis {
                AxisMarks(values: [0, 25, 50, 75, 100]) { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let v = value.as(Int.self) {
                            Text("\(v)%").font(.caption2)
                        }
                    }
                }
            }
            .chartLegend(.hidden)
            .frame(height: 160)

            HStack(spacing: 16) {
                HStack(spacing: 4) {
                    Circle().fill(.blue).frame(width: 8, height: 8)
                    Text("5h").font(.caption2).foregroundStyle(.secondary)
                }
                HStack(spacing: 4) {
                    Circle().fill(.orange).frame(width: 8, height: 8)
                    Text("7d").font(.caption2).foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity)
            }
        }
    }
}
