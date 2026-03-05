import SwiftUI

struct TokenSetupView: View {
    @Bindable var viewModel: UsageViewModel
    @State private var tokenInput = ""
    @State private var showError = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Claude Usage Bar")
                .font(.headline)

            Text("Paste your Claude OAuth token to get started.")
                .font(.caption)
                .foregroundStyle(.secondary)

            Text("Run this in Terminal to copy it:")
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack {
                Text("security find-generic-password -s 'Claude Code-credentials' -w | python3 -c \"import sys,json; print(json.load(sys.stdin)['claudeAiOauth']['accessToken'])\" | pbcopy")
                    .font(.system(size: 9, design: .monospaced))
                    .textSelection(.enabled)
                    .lineLimit(3)

                Button {
                    let cmd = "security find-generic-password -s 'Claude Code-credentials' -w | python3 -c \"import sys,json; print(json.load(sys.stdin)['claudeAiOauth']['accessToken'])\" | pbcopy"
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(cmd, forType: .string)
                } label: {
                    Image(systemName: "doc.on.doc")
                }
                .buttonStyle(.borderless)
                .help("Copy command")
            }
            .padding(8)
            .background(Color(.textBackgroundColor).opacity(0.5))
            .cornerRadius(6)

            SecureField("sk-ant-oat01-...", text: $tokenInput)
                .textFieldStyle(.roundedBorder)

            if showError {
                Text("Invalid token. Make sure it starts with sk-ant-oat01-")
                    .font(.caption2)
                    .foregroundStyle(.red)
            }

            HStack {
                Button("Save & Connect") {
                    let trimmed = tokenInput.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !trimmed.isEmpty else {
                        showError = true
                        return
                    }
                    showError = false
                    KeychainService.saveAccessToken(trimmed)
                    viewModel.tokenConfigured = true
                    Task { await viewModel.refresh() }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)

                Spacer()

                Button("Quit") {
                    NSApp.terminate(nil)
                }
                .buttonStyle(.borderless)
                .font(.caption)
            }
        }
        .padding(16)
        .frame(width: 340)
    }
}
