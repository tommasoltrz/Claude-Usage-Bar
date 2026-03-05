import SwiftUI

struct PopoverContentView: View {
    @Bindable var viewModel: UsageViewModel

    var body: some View {
        if viewModel.tokenConfigured {
            mainContent
        } else {
            TokenSetupView(viewModel: viewModel)
        }
    }

    private var mainContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Text("Claude Usage")
                    .font(.headline)
                Spacer()
                if viewModel.isLoading {
                    ProgressView()
                        .controlSize(.small)
                }
            }

            // 5-Hour Window
            UsageRowView(
                label: "5-Hour Window",
                utilization: viewModel.usage?.fiveHour.utilization ?? 0,
                countdown: viewModel.fiveHourCountdown
            )

            // 7-Day Window
            UsageRowView(
                label: "7-Day Window",
                utilization: viewModel.usage?.sevenDay.utilization ?? 0,
                countdown: viewModel.sevenDayCountdown
            )

            Divider()

            // Time range picker
            TimeRangePicker(selected: $viewModel.selectedRange)

            // Chart
            UsageChartView(
                entries: viewModel.historyStore.entries(for: viewModel.selectedRange),
                timeRange: viewModel.selectedRange
            )

            Divider()

            // Last updated
            if !viewModel.lastUpdatedString.isEmpty {
                Text(viewModel.lastUpdatedString)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            // Bottom controls
            HStack {
                Toggle("Launch at Login", isOn: Binding(
                    get: { viewModel.launchAtLogin },
                    set: { viewModel.launchAtLogin = $0 }
                ))
                .toggleStyle(.switch)
                .controlSize(.mini)
                .font(.caption)
            }

            HStack(spacing: 16) {
                Button("Refresh") {
                    Task { await viewModel.refresh() }
                }
                Spacer()
                Button("Sign Out") {
                    KeychainService.clearAccessToken()
                    viewModel.tokenConfigured = false
                    viewModel.usage = nil
                    viewModel.error = nil
                }
                Button("Quit") {
                    NSApp.terminate(nil)
                }
            }
            .buttonStyle(.borderless)
            .font(.caption)

            // Error display
            if let error = viewModel.error {
                Text(error.localizedDescription)
                    .font(.caption2)
                    .foregroundStyle(.red)
                    .lineLimit(2)
            }
        }
        .padding(16)
        .frame(width: 340)
    }
}
