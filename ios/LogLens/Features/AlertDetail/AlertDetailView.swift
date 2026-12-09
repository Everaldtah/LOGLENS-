import SwiftUI
import LogLensKit

/// One alert in the plain-English format: what happened, why it matters, how sure we are, what to do now.
struct AlertDetailView: View {
    @Environment(AppModel.self) private var app
    let alertID: String
    @State private var showingExpertHelp = false

    var body: some View {
        @Bindable var store = app.alerts
        Group {
            if let alert = store.alert(id: alertID) {
                detail(alert)
            } else {
                ContentUnavailableView("Alert not found",
                                       systemImage: "questionmark.circle",
                                       description: Text("It may have been removed."))
            }
        }
        .navigationTitle("Alert")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingExpertHelp) { ExpertHelpView() }
        .alert("Couldn't save that", isPresented: saveFailed(store), presenting: store.saveError) { _ in
            Button("OK", role: .cancel) {}
        } message: { error in
            Text(error.userMessage)
        }
    }

    private func saveFailed(_ store: AlertsStore) -> Binding<Bool> {
        Binding(get: { store.saveError != nil }, set: { if !$0 { store.saveError = nil } })
    }

    private func detail(_ alert: SecurityAlert) -> some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                    SeverityBadge(severity: alert.severity)
                    Text(alert.title)
                        .font(.title3.weight(.semibold))
                    Text("Spotted \(UKFormat.dateTime(alert.detectedAt))")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    if let statusLine = statusLine(alert) {
                        Label(statusLine, systemImage: alert.status == .resolved ? "checkmark.circle" : "moon.zzz")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, Theme.Spacing.xs)
            }

            Section("What happened") { Text(alert.whatHappened) }
            Section("Why it matters") { Text(alert.whyItMatters) }
            Section("How sure we are") {
                Text(PlainEnglish.confidenceSentence(alert.confidence, reason: alert.confidenceReason))
            }

            if !alert.steps.isEmpty {
                Section {
                    ForEach(alert.steps.sorted { $0.order < $1.order }) { step in
                        StepRow(step: step) { done in
                            save(alert.settingStep(step.id, done: done))
                        }
                    }
                } header: {
                    Text("Do this now")
                } footer: {
                    Text(PlainEnglish.stepProgress(done: alert.completedStepCount, total: alert.steps.count))
                }
            }

            Section {
                if alert.status == .resolved {
                    Button("Reopen this alert") { save(alert.reopened()) }
                } else {
                    Button {
                        save(alert.resolved())
                    } label: {
                        Label("Mark as resolved", systemImage: "checkmark.circle")
                    }
                    if alert.status == .snoozed {
                        Button {
                            save(alert.reopened())
                        } label: {
                            Label("Stop the reminder and reopen", systemImage: "bell")
                        }
                    } else {
                        Menu {
                            ForEach(SnoozeOption.allCases) { option in
                                Button(option.label) { save(alert.snoozed(until: option.until(from: Date()))) }
                            }
                        } label: {
                            Label("Remind me later", systemImage: "moon.zzz")
                        }
                    }
                }
                Button {
                    showingExpertHelp = true
                } label: {
                    Label("Get expert help", systemImage: "person.fill.questionmark")
                }
            } footer: {
                if alert.status != .resolved && !alert.allStepsDone {
                    Text("You can mark this as resolved at any time, but it is safest to finish the steps first.")
                }
            }

            if !alert.technicalDetails.isEmpty {
                Section {
                    DisclosureGroup("Technical details") {
                        ForEach(alert.technicalDetails, id: \.self) { detail in
                            LabeledContent(detail.label, value: detail.value)
                                .font(.footnote)
                        }
                        LabeledContent("Rule", value: alert.ruleID)
                            .font(.footnote)
                    }
                } footer: {
                    Text("Useful if you pass this to an IT specialist.")
                }
            }
        }
    }

    private func statusLine(_ alert: SecurityAlert) -> String? {
        switch alert.status {
        case .open:
            return nil
        case .resolved:
            return "Resolved"
        case .snoozed:
            guard let until = alert.snoozedUntil else { return "Reminder set" }
            return "We'll remind you on \(UKFormat.dateTime(until))"
        }
    }

    private func save(_ alert: SecurityAlert) {
        Task { await app.alerts.save(alert) }
    }
}

struct StepRow: View {
    let step: RemediationStep
    let setDone: (Bool) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            Button {
                setDone(!step.isDone)
            } label: {
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.s) {
                    Image(systemName: step.isDone ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(step.isDone ? Color.green : Color.secondary)
                    Text("\(step.order). \(step.text)")
                        .foregroundStyle(.primary)
                        .strikethrough(step.isDone, color: .secondary)
                        .multilineTextAlignment(.leading)
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Step \(step.order): \(step.text)")
            .accessibilityValue(step.isDone ? "Done" : "Not done")
            .accessibilityHint(step.isDone ? "Double tap to mark as not done" : "Double tap to mark as done")

            if let link = step.deepLink {
                Link(destination: link) {
                    Label("Open the page for this step", systemImage: "arrow.up.right.square")
                        .font(.subheadline)
                }
                .padding(.leading, Theme.Spacing.l)
            }
        }
        .padding(.vertical, Theme.Spacing.xs)
    }
}

#Preview {
    NavigationStack {
        AlertDetailView(alertID: "a-1001")
            .environment(AppModel.preview)
            .task { await AppModel.preview.alerts.load(tenantID: MockData.primaryTenantID) }
    }
}
