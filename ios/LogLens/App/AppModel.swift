import Foundation
import Observation
import LogLensKit

/// App-wide state: which API we talk to and which tenant (business) is selected.
@MainActor
@Observable
final class AppModel {
    let api: any APIClient
    let alerts: AlertsStore
    private(set) var tenants: Loadable<[Tenant]> = .idle
    var selectedTenantID: String

    init(api: any APIClient, selectedTenantID: String = MockData.primaryTenantID) {
        self.api = api
        self.alerts = AlertsStore(api: api)
        self.selectedTenantID = selectedTenantID
    }

    var selectedTenant: Tenant? {
        tenants.value?.first { $0.id == selectedTenantID }
    }

    func loadTenants() async {
        tenants = await loadable(from: tenants) { try await api.tenants() }
    }

    static let preview = AppModel(api: MockAPIClient())
}

/// Runs an API call and wraps the result for a screen.
/// Keeps showing the previous value while refreshing so lists don't flash.
@MainActor
func loadable<T: Sendable>(from current: Loadable<T> = .idle, _ operation: () async throws -> T) async -> Loadable<T> {
    do {
        return .loaded(try await operation())
    } catch {
        if let previous = current.value { return .loaded(previous) }
        return .failed(error as? APIError ?? .server(message: String(describing: error)))
    }
}
