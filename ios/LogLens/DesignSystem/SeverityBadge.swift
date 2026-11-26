import SwiftUI
import LogLensKit

struct SeverityBadge: View {
    let severity: Severity

    var body: some View {
        Label(severity.label, systemImage: severity.symbol)
            .font(.caption.weight(.semibold))
            .foregroundStyle(severity.color)
            .padding(.horizontal, Theme.Spacing.s)
            .padding(.vertical, Theme.Spacing.xs)
            .background(severity.color.opacity(0.15), in: Capsule())
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Severity: \(severity.label)")
    }
}

#Preview {
    VStack(alignment: .leading) {
        ForEach(Severity.allCases, id: \.self) { SeverityBadge(severity: $0) }
    }
    .padding()
}
