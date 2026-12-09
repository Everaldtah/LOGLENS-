import SwiftUI

/// Stub for the incident-response add-on. The real request is sent from M5 onwards, once there is a backend.
struct ExpertHelpView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var requested = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                        Image(systemName: "person.fill.questionmark")
                            .font(.largeTitle)
                            .foregroundStyle(Theme.accent)
                            .accessibilityHidden(true)
                        Text("Talk to a security specialist")
                            .font(.title3.weight(.semibold))
                        Text("If you are not sure what to do, a UK-based specialist can look at this alert with you and take over the fix if needed.")
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, Theme.Spacing.xs)
                }

                Section("What you get") {
                    Label("A call back, usually within the hour during working hours", systemImage: "phone")
                    Label("Someone who explains things without jargon", systemImage: "text.bubble")
                    Label("A written summary of what was found and fixed", systemImage: "doc.text")
                }

                Section {
                    if requested {
                        Label("This is a demo, so no request was sent.", systemImage: "info.circle")
                            .foregroundStyle(.secondary)
                    } else {
                        Button("Ask for a call back") { requested = true }
                    }
                } footer: {
                    Text("Expert help is a paid extra. You will always be told the cost before any work starts.")
                }
            }
            .navigationTitle("Expert help")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    ExpertHelpView()
}
