import Foundation

public struct RemediationStep: Identifiable, Codable, Sendable, Hashable {
    public let id: String
    public let order: Int
    public let text: String
    public let deepLink: URL?
    public var isDone: Bool

    public init(id: String, order: Int, text: String, deepLink: URL? = nil, isDone: Bool = false) {
        self.id = id
        self.order = order
        self.text = text
        self.deepLink = deepLink
        self.isDone = isDone
    }
}

public struct TechnicalDetail: Codable, Sendable, Hashable {
    public let label: String
    public let value: String

    public init(label: String, value: String) {
        self.label = label
        self.value = value
    }
}

/// A finding shown to the customer in the plain-English format.
/// Named `SecurityAlert` to avoid clashing with `SwiftUI.Alert`.
public struct SecurityAlert: Identifiable, Codable, Sendable, Hashable {
    public let id: String
    public let tenantID: String
    public let ruleID: String
    public let severity: Severity
    public var status: AlertStatus
    public let detectedAt: Date
    public var snoozedUntil: Date?

    public let title: String
    public let whatHappened: String
    public let whyItMatters: String
    public let confidence: Confidence
    public let confidenceReason: String
    public var steps: [RemediationStep]
    public let technicalDetails: [TechnicalDetail]

    public init(
        id: String,
        tenantID: String,
        ruleID: String,
        severity: Severity,
        status: AlertStatus = .open,
        detectedAt: Date,
        snoozedUntil: Date? = nil,
        title: String,
        whatHappened: String,
        whyItMatters: String,
        confidence: Confidence,
        confidenceReason: String,
        steps: [RemediationStep],
        technicalDetails: [TechnicalDetail]
    ) {
        self.id = id
        self.tenantID = tenantID
        self.ruleID = ruleID
        self.severity = severity
        self.status = status
        self.detectedAt = detectedAt
        self.snoozedUntil = snoozedUntil
        self.title = title
        self.whatHappened = whatHappened
        self.whyItMatters = whyItMatters
        self.confidence = confidence
        self.confidenceReason = confidenceReason
        self.steps = steps
        self.technicalDetails = technicalDetails
    }

    public var completedStepCount: Int { steps.filter(\.isDone).count }
}

extension Array where Element == SecurityAlert {
    /// Feed order: open before snoozed before resolved, then most severe, then newest.
    public func sortedForFeed() -> [SecurityAlert] {
        sorted { a, b in
            let statusOrder: [AlertStatus: Int] = [.open: 0, .snoozed: 1, .resolved: 2]
            if a.status != b.status { return statusOrder[a.status]! < statusOrder[b.status]! }
            if a.severity != b.severity { return a.severity > b.severity }
            return a.detectedAt > b.detectedAt
        }
    }
}
