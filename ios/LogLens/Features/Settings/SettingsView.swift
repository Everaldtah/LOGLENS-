import SwiftUI
import LogLensKit

struct SettingsView: View {
    @Environment(AppModel.self) private var app
    @State private var sources: Loadable<[DataSource]> = .idle

    var body: some View {
        @Bindable var app = app
        NavigationStack {
            List {
                Section("Business") {
                    LoadableView(app.tenants, retry: app.loadTenants) { tenants in
                        Picker("Viewing", selection: $app.selectedTenantID) {
                            ForEach(tenants) { Text($0.name).tag($0.id) }
                        }
                    }
                }

                if let tenant = app.selectedTenant {
                    Section("Plan") {
                        LabeledContent("Plan", value: tenant.plan.tier.label)
                        LabeledContent("Monitored devices", value: "\(tenant.deviceCount)")
                        LabeledContent("Monthly cost", value: UKFormat.pounds(pence: tenant.monthlyCostPence))
                        if let ends = tenant.plan.trialEndsAt {
                            LabeledContent("Trial ends", value: UKFormat.date(ends))
                        }
                    }
                }

                Section("Connected services") {
                    LoadableView(sources, retry: loadSources) { list in
                        if list.isEmpty {
                            Text("Nothing connected yet").foregroundStyle(.secondary)
                        }
                        ForEach(list) { DataSourceRow(source: $0) }
                    }
                }

                Section("About") {
                    LabeledContent("Data", value: "Demo data")
                    LabeledContent("Version", value: Bundle.main.appVersion)
                }
            }
            .navigationTitle("Settings")
            .task(id: app.selectedTenantID) { await loadSources() }
        }
    }

    private func loadSources() async {
        let tenantID = app.selectedTenantID
        sources = await loadable(from: sources) { try await app.api.dataSources(tenantID: tenantID) }
    }
}

struct DataSourceRow: View {
    let source: DataSource

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(source.kind.label)
                Spacer()
                Label(source.status.label, systemImage: "circle.fill")
                    .labelStyle(StatusDotLabelStyle(color: source.status.color))
                    .font(.subheadline)
            }
            if let synced = source.lastSyncAt {
                Text("Last checked: \(UKFormat.relative(synced))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

private struct StatusDotLabelStyle: LabelStyle {
    let color: Color

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: Theme.Spacing.xs) {
            configuration.icon.font(.system(size: 8)).foregroundStyle(color)
            configuration.title.foregroundStyle(.secondary)
        }
    }
}

private extension Bundle {
    var appVersion: String {
        let version = infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"
        let build = infoDictionary?["CFBundleVersion"] as? String ?? "?"
        return "\(version) (\(build))"
    }
}

#Preview {
    SettingsView()
        .environment(AppModel.preview)
}
