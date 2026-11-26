import SwiftUI
import Charts
import LogLensKit

struct ReportView: View {
    @Environment(AppModel.self) private var app
    @State private var state: Loadable<RiskReport> = .idle

    var body: some View {
        NavigationStack {
            LoadableView(state, retry: load) { report in
                List {
                    Section { RiskScoreHeader(report: report) }
                    Section("Last 5 weeks") { RiskTrendChart(points: report.trend) }
                    Section("Top risks this week") {
                        ForEach(report.topRisks, id: \.self) { Text($0) }
                    }
                    Section("Cyber Essentials: quick wins") {
                        ForEach(report.cyberEssentialsHints, id: \.self) {
                            Label($0, systemImage: "checkmark.seal")
                        }
                    }
                }
            }
            .navigationTitle("Weekly report")
            .refreshable { await load() }
            .task(id: app.selectedTenantID) { await load() }
        }
    }

    private func load() async {
        let tenantID = app.selectedTenantID
        state = await loadable(from: state) { try await app.api.riskReport(tenantID: tenantID) }
    }
}

struct RiskScoreHeader: View {
    let report: RiskReport

    var body: some View {
        HStack(spacing: Theme.Spacing.m) {
            Gauge(value: Double(report.score), in: 0...100) {
                Text("Risk")
            } currentValueLabel: {
                Text("\(report.score)")
            }
            .gaugeStyle(.accessoryCircular)
            .tint(report.band.color)
            .scaleEffect(1.4)
            .padding(Theme.Spacing.s)

            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(report.band.label).font(.title3.bold())
                if let change = report.changeFromLastWeek {
                    Text(change > 0 ? "Up \(change) from last week" : change < 0 ? "Down \(-change) from last week" : "Same as last week")
                        .foregroundStyle(.secondary)
                }
                Text("Week starting \(UKFormat.date(report.weekStarting))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("\(report.actionsCompleted) fixes completed")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Risk score \(report.score) out of 100, \(report.band.label)")
    }
}

struct RiskTrendChart: View {
    let points: [RiskPoint]

    var body: some View {
        Chart(points, id: \.weekStarting) { point in
            LineMark(x: .value("Week", point.weekStarting, unit: .weekOfYear),
                     y: .value("Score", point.score))
            PointMark(x: .value("Week", point.weekStarting, unit: .weekOfYear),
                      y: .value("Score", point.score))
        }
        .chartYScale(domain: 0...100)
        .frame(height: 180)
        .accessibilityLabel("Risk score trend: " + points.map { "\(UKFormat.date($0.weekStarting)) \($0.score)" }.joined(separator: ", "))
    }
}

#Preview {
    ReportView()
        .environment(AppModel.preview)
}
