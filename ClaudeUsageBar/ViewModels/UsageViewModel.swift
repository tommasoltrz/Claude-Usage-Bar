import Foundation
import SwiftUI
import ServiceManagement

@Observable
class UsageViewModel {
    var usage: UsageResponse?
    var error: APIError?
    var isLoading = false
    var selectedRange: TimeRange = .sixHours
    var lastUpdated: Date?
    var tokenConfigured: Bool = KeychainService.hasToken

    var launchAtLogin: Bool {
        get { SMAppService.mainApp.status == .enabled }
        set {
            do {
                if newValue {
                    try SMAppService.mainApp.register()
                } else {
                    try SMAppService.mainApp.unregister()
                }
            } catch {
                print("Launch at login error: \(error)")
            }
        }
    }

    let historyStore = HistoryStore()

    private var refreshTimer: Timer?
    private var countdownTimer: Timer?

    var fiveHourCountdown: String = ""
    var sevenDayCountdown: String = ""
    var lastUpdatedString: String = ""

    func startPolling() {
        if tokenConfigured {
            Task { await refresh() }
        }

        refreshTimer = Timer.scheduledTimer(withTimeInterval: 300, repeats: true) { [weak self] _ in
            guard let self, self.tokenConfigured else { return }
            Task { [weak self] in await self?.refresh() }
        }

        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            self?.updateCountdowns()
        }
    }

    func stopPolling() {
        refreshTimer?.invalidate()
        countdownTimer?.invalidate()
    }

    @MainActor
    func refresh() async {
        guard let token = KeychainService.getAccessToken() else {
            self.error = .noToken
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            let response = try await APIService.fetchUsage(token: token)
            self.usage = response
            self.error = nil
            self.lastUpdated = .now

            historyStore.append(HistoryEntry(
                fiveHourUtilization: response.fiveHour.utilization,
                sevenDayUtilization: response.sevenDay.utilization
            ))

            updateCountdowns()
        } catch let err as APIError {
            if self.usage == nil { self.error = err }
        } catch {
            if self.usage == nil { self.error = .networkError(error) }
        }
    }

    private func updateCountdowns() {
        fiveHourCountdown = formatCountdown(usage?.fiveHour.resetsAtDate)
        sevenDayCountdown = formatCountdown(usage?.sevenDay.resetsAtDate)
        updateLastUpdatedString()
    }

    private func updateLastUpdatedString() {
        guard let lastUpdated else {
            lastUpdatedString = ""
            return
        }
        let minutes = Int(Date.now.timeIntervalSince(lastUpdated) / 60)
        if minutes < 1 {
            lastUpdatedString = "Updated just now"
        } else if minutes == 1 {
            lastUpdatedString = "Updated 1 min ago"
        } else {
            lastUpdatedString = "Updated \(minutes) min ago"
        }
    }

    private func formatCountdown(_ date: Date?) -> String {
        guard let date, date > .now else { return "" }
        let components = Calendar.current.dateComponents([.day, .hour, .minute], from: .now, to: date)
        if let d = components.day, d > 0 {
            return "Resets \(d) day, \(components.hour ?? 0) hr"
        }
        return "Resets \(components.hour ?? 0) hr, \(components.minute ?? 0) min"
    }
}
