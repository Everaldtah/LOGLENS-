import SwiftUI
import LogLensKit

/// Colours and spacing. Text uses system Dynamic Type styles only, so it scales with the user's settings.
enum Theme {
    static let accent = Color(red: 0.16, green: 0.40, blue: 0.90)

    enum Spacing {
        static let xs: CGFloat = 4
        static let s: CGFloat = 8
        static let m: CGFloat = 16
        static let l: CGFloat = 24
    }

    static let cornerRadius: CGFloat = 12
}

extension Severity {
    var color: Color {
        switch self {
        case .low: .teal
        case .medium: .orange
        case .high: .red
        case .critical: .purple
        }
    }

    var symbol: String {
        switch self {
        case .low: "info.circle.fill"
        case .medium: "exclamationmark.circle.fill"
        case .high: "exclamationmark.triangle.fill"
        case .critical: "flame.fill"
        }
    }
}

extension RiskBand {
    var color: Color {
        switch self {
        case .low: .green
        case .moderate: .yellow
        case .elevated: .orange
        case .high: .red
        }
    }
}

extension ConnectionStatus {
    var color: Color {
        switch self {
        case .healthy: .green
        case .connecting, .degraded: .orange
        case .error: .red
        case .notConnected: .secondary
        }
    }
}
