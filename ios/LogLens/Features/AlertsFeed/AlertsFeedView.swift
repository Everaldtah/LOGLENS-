import SwiftUI
import LogLensKit

struct AlertsFeedView: View {
    @Environment(AppModel.self) private var app
    @State private var state: Loadable<[SecurityAlert]> = .idle

    var body: some View {
        NavigationStack {
            LoadableView(state, retry: load) { alerts in
                if alerts.isEmpty {
                    ContentUnavailableView("All clear",
                                           systemImage: "checkmark.shield",
                                           description: Text("Nothing needs your attention right now."))
                } else {
                    List(alerts) { AlertRow(alert: $0) }
                        .listStyle(.plain)
                }
            }
            .navigationTitle("Alerts")
            .refreshable { await load() }
            .task(id: app.selectedTenantID) { await load() }
        }
    }

    private func load() async {
        let tenantID = app.selectedTenantID
        state = await loadable(from: state) { try await app.api.alerts(tenantID: tenantID) }
    }
}

struct AlertRow: View {
    let alert: SecurityAlert

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            HStack {
                SeverityBadge(severity: alert.severity)
                if alert.status != .open {
                    Text(alert.status.label)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text(UKFormat.relative(alert.detectedAt))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Text(alert.title)
                .font(.headline)
            Text(PlainEnglish.stepProgress(done: alert.completedStepCount, total: alert.steps.count))
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, Theme.Spacing.xs)
        .opacity(alert.status == .resolved ? 0.6 : 1)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    AlertsFeedView()
        .environment(AppModel.preview)
}
