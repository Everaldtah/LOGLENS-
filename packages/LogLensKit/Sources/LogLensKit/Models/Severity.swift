import Foundation

public enum Severity: String, Codable, Sendable, CaseIterable, Comparable {
    case low, medium, high, critical

    public var rank: Int {
        switch self {
        case .low: 0
        case .medium: 1
        case .high: 2
        case .critical: 3
        }
    }

    public var label: String { rawValue.capitalized }

    public static func < (lhs: Severity, rhs: Severity) -> Bool { lhs.rank < rhs.rank }
}

public enum AlertStatus: String, Codable, Sendable, CaseIterable {
    case open, snoozed, resolved

    public var label: String { rawValue.capitalized }
}

public enum Confidence: String, Codable, Sendable, CaseIterable {
    case low, medium, high

    public var label: String { rawValue.capitalized }
}
