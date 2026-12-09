import SwiftUI
import LogLensKit

struct AlertsFeedView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        @Bindable var store = app.alerts
        NavigationStack {
            LoadableView(store.state, retry: load) { alerts in
                let visible = store.filter.apply(alerts)
                if alerts.isEmpty {
                    ContentUnavailableView("All clear",
                                           systemImage: "checkmark.shield",
                                           description: Text("Nothing needs your attention right now."))
                } else if visible.isEmpty {
                    ContentUnavailableView {
                        Label("No alerts match", systemImage: "line.3.horizontal.decrease.circle")
                    } description: {
                        Text("Try a different filter.")
                    } actions: {
                        Button("Show all alerts") { store.filter = AlertFilter() }
                            .buttonStyle(.borderedProminent)
                    }
                } else {
                    List(visible) { alert in
                        NavigationLink(value: alert.id) { AlertRow(alert: alert) }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Alerts")
            .navigationDestination(for: String.self) { AlertDetailView(alertID: $0) }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { AlertFilterMenu(filter: $store.filter) }
            }
            .refreshable { await load() }
            .task(id: app.selectedTenantID) { await load() }
        }
    }

    private func load() async {
        await app.alerts.load(tenantID: app.selectedTenantID)
    }
}

struct AlertFilterMenu: View {
    @Binding var filter: AlertFilter

    var body: some View {
        Menu {
            Picker("Status", selection: $filter.status) {
                Text("Any status").tag(AlertStatus?.none)
                ForEach(AlertStatus.allCases, id: \.self) { status in
                    Text(status.label).tag(AlertStatus?.some(status))
                }
            }
            Section("Severity") {
                ForEach(Severity.allCases.reversed(), id: \.self) { severity in
                    Toggle(severity.label, isOn: isOn(severity))
                }
            }
            if filter.isActive {
                Button("Show all alerts", role: .destructive) { filter = AlertFilter() }
            }
        } label: {
            Label("Filter", systemImage: filter.isActive
                  ? "line.3.horizontal.decrease.circle.fill"
                  : "line.3.horizontal.decrease.circle")
        }
        .accessibilityLabel(filter.isActive ? "Filter, on" : "Filter")
    }

    private func isOn(_ severity: Severity) -> Binding<Bool> {
        Binding(
            get: { filter.severities.contains(severity) },
            set: { on in
                if on {
                    filter.severities.insert(severity)
                } else {
                    filter.severities.remove(severity)
                }
            }
        )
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
