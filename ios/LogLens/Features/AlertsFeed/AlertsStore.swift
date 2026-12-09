import Foundation
import Observation
import LogLensKit

/// The alerts for the selected business, shared by the feed, the detail screen and the tab badge.
@MainActor
@Observable
final class AlertsStore {
    private let api: any APIClient
    private var loadedTenantID: String?

    private(set) var state: Loadable<[SecurityAlert]> = .idle
    var filter = AlertFilter()
    /// Set when saving a change fails. The screen shows it once, then clears it.
    var saveError: APIError?

    init(api: any APIClient) {
        self.api = api
    }

    /// Alerts after the filter. Nil until the first load finishes.
    var visible: [SecurityAlert]? { state.value.map(filter.apply) }

    var openCount: Int { state.value?.filter { $0.status == .open }.count ?? 0 }

    func alert(id: String) -> SecurityAlert? {
        state.value?.first { $0.id == id }
    }

    func load(tenantID: String) async {
        let previous: Loadable<[SecurityAlert]> = loadedTenantID == tenantID ? state : .idle
        if loadedTenantID != tenantID { state = .loading }
        let api = api
        let result = await loadable(from: previous) { try await api.alerts(tenantID: tenantID) }
        loadedTenantID = tenantID
        state = result
    }

    /// Shows the change straight away, then saves it. Puts the old alert back if saving fails.
    func save(_ updated: SecurityAlert) async {
        guard let previous = alert(id: updated.id) else { return }
        replace(with: updated)
        do {
            _ = try await api.updateAlert(updated)
        } catch {
            replace(with: previous)
            saveError = error as? APIError ?? .server(message: String(describing: error))
        }
    }

    private func replace(with alert: SecurityAlert) {
        guard var alerts = state.value, let index = alerts.firstIndex(where: { $0.id == alert.id }) else { return }
        alerts[index] = alert
        state = .loaded(alerts.sortedForFeed())
    }
}
