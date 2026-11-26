import Foundation

/// In-memory API backed by `MockData`. Keeps alert edits for the life of the instance.
public actor MockAPIClient: APIClient {
    private var alertsByID: [String: SecurityAlert]
    private let latency: Duration
    private let failure: APIError?

    /// - Parameters:
    ///   - latency: simulated network delay, so loading states are visible in previews.
    ///   - failure: if set, every call throws this, to exercise error states.
    public init(latency: Duration = .zero, failure: APIError? = nil) {
        self.alertsByID = Dictionary(uniqueKeysWithValues: MockData.alerts.map { ($0.id, $0) })
        self.latency = latency
        self.failure = failure
    }

    private func simulateNetwork() async throws {
        if latency > .zero { try await Task.sleep(for: latency) }
        if let failure { throw failure }
    }

    public func tenants() async throws -> [Tenant] {
        try await simulateNetwork()
        return MockData.tenants
    }

    public func alerts(tenantID: String) async throws -> [SecurityAlert] {
        try await simulateNetwork()
        return alertsByID.values.filter { $0.tenantID == tenantID }.sortedForFeed()
    }

    public func updateAlert(_ alert: SecurityAlert) async throws -> SecurityAlert {
        try await simulateNetwork()
        guard alertsByID[alert.id] != nil else { throw APIError.notFound }
        alertsByID[alert.id] = alert
        return alert
    }

    public func riskReport(tenantID: String) async throws -> RiskReport {
        try await simulateNetwork()
        guard let report = MockData.reports.first(where: { $0.tenantID == tenantID }) else { throw APIError.notFound }
        return report
    }

    public func devices(tenantID: String) async throws -> [Device] {
        try await simulateNetwork()
        return MockData.devices.filter { $0.tenantID == tenantID }
    }

    public func dataSources(tenantID: String) async throws -> [DataSource] {
        try await simulateNetwork()
        return MockData.dataSources.filter { $0.tenantID == tenantID }
    }
}
