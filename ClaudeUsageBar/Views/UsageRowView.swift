import SwiftUI

struct UsageRowView: View {
    let label: String
    let utilization: Double
    let countdown: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(label)
                    .font(.subheadline.weight(.medium))
                Spacer()
                Text(String(format: "%.0f%%", utilization))
                    .font(.subheadline.monospacedDigit())
            }
            UsageProgressBar(value: utilization)
                .frame(height: 8)
            if !countdown.isEmpty {
                Text(countdown)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
