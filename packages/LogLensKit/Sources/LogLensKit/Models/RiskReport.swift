import Foundation

public struct RiskPoint: Codable, Sendable, Hashable {
    public let weekStarting: Date
    public let score: Int

    public init(weekStarting: Date, score: Int) {
        self.weekStarting = weekStarting
        self.score = score
    }
}

public enum RiskBand: String, Sendable, CaseIterable {
    case low, moderate, elevated, high

    /// Score is 0 (no risk) to 100 (severe).
    public init(score: Int) {
        switch score {
        case ..<25: self = .low
        case 25..<50: self = .moderate
        case 50..<75: self = .elevated
        default: self = .high
        }
    }

    public var label: String {
        switch self {
        case .low: "Low risk"
        case .moderate: "Moderate risk"
        case .elevated: "Elevated risk"
        case .high: "High risk"
        }
    }
}

public struct RiskReport: Identifiable, Codable, Sendable, Hashable {
    public let id: String
    public let tenantID: String
    public let weekStarting: Date
    public let score: Int
    public let trend: [RiskPoint]
    public let topRisks: [String]
    public let actionsCompleted: Int
    public let cyberEssentialsHints: [String]

    public init(id: String, tenantID: String, weekStarting: Date, score: Int, trend: [RiskPoint], topRisks: [String], actionsCompleted: Int, cyberEssentialsHints: [String]) {
        self.id = id
        self.tenantID = tenantID
        self.weekStarting = weekStarting
        self.score = score
        self.trend = trend
        self.topRisks = topRisks
        self.actionsCompleted = actionsCompleted
        self.cyberEssentialsHints = cyberEssentialsHints
    }

    public var band: RiskBand { RiskBand(score: score) }

    /// Change against the previous week in the trend, if there is one.
    public var changeFromLastWeek: Int? {
        guard trend.count >= 2 else { return nil }
        return trend[trend.count - 1].score - trend[trend.count - 2].score
    }
}
