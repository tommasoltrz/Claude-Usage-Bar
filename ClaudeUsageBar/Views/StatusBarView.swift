import SwiftUI

struct StatusBarView: View {
    let viewModel: UsageViewModel

    var body: some View {
        HStack(spacing: 4) {
            Text("5h")
                .font(.system(size: 9, weight: .medium, design: .monospaced))
            MiniBar(value: viewModel.usage?.fiveHour.utilization ?? 0)
            Text("7d")
                .font(.system(size: 9, weight: .medium, design: .monospaced))
            MiniBar(value: viewModel.usage?.sevenDay.utilization ?? 0)
        }
        .padding(.horizontal, 4)
        .frame(height: 22)
    }
}

struct MiniBar: View {
    let value: Double

    var body: some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 2)
                .fill(Color.gray.opacity(0.3))
            RoundedRectangle(cornerRadius: 2)
                .fill(colorForValue(value))
                .frame(width: max(0, 30 * min(value / 100, 1.0)))
        }
        .frame(width: 30, height: 6)
    }
}
