import Foundation

public enum PlanTier: String, Codable, Sendable, CaseIterable {
    case trial, standard, msp

    public var label: String {
        switch self {
        case .trial: "Free trial"
        case .standard: "Standard"
        case .msp: "MSP partner"
        }
    }
}

public struct Plan: Codable, Sendable, Hashable {
    public let tier: PlanTier
    /// Monthly price per monitored device, in pence.
    public let pricePerDevicePence: Int
    public let trialEndsAt: Date?

    public init(tier: PlanTier, pricePerDevicePence: Int, trialEndsAt: Date? = nil) {
        self.tier = tier
        self.pricePerDevicePence = pricePerDevicePence
        self.trialEndsAt = trialEndsAt
    }
}

public struct Tenant: Identifiable, Codable, Sendable, Hashable {
    public let id: String
    public let name: String
    public let plan: Plan
    public let deviceCount: Int
    public let riskScore: Int

    public init(id: String, name: String, plan: Plan, deviceCount: Int, riskScore: Int) {
        self.id = id
        self.name = name
        self.plan = plan
        self.deviceCount = deviceCount
        self.riskScore = riskScore
    }

    public var monthlyCostPence: Int { plan.pricePerDevicePence * deviceCount }
}
