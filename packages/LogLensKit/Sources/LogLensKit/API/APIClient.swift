import Foundation

public enum APIError: Error, Sendable, Equatable {
    case offline
    case unauthorised
    case notFound
    case server(message: String)

    public var userMessage: String {
        switch self {
        case .offline: "You appear to be offline. We'll show what we saved last time."
        case .unauthorised: "Please sign in again."
        case .notFound: "We couldn't find that. It may have been removed."
        case .server: "Something went wrong on our side. Please try again in a moment."
        }
    }
}

/// Everything the apps need from the LogLens backend.
/// `MockAPIClient` serves fixtures; `LiveAPIClient` (M5) talks to the FastAPI backend.
public protocol APIClient: Sendable {
    func tenants() async throws -> [Tenant]
    func alerts(tenantID: String) async throws -> [SecurityAlert]
    func updateAlert(_ alert: SecurityAlert) async throws -> SecurityAlert
    func riskReport(tenantID: String) async throws -> RiskReport
    func devices(tenantID: String) async throws -> [Device]
    func dataSources(tenantID: String) async throws -> [DataSource]
}

/// Generic screen state so every screen handles loading, empty, error and loaded the same way.
public enum Loadable<Value: Sendable>: Sendable {
    case idle
    case loading
    case loaded(Value)
    case failed(APIError)

    public var value: Value? {
        if case .loaded(let v) = self { return v }
        return nil
    }

    public var isLoading: Bool {
        if case .loading = self { return true }
        return false
    }
}
