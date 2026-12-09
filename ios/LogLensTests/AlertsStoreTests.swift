import XCTest
import LogLensKit
@testable import LogLens

@MainActor
final class AlertsStoreTests: XCTestCase {
    private let tenantID = MockData.primaryTenantID

    func testLoadShowsAlertsForTenant() async {
        let store = AlertsStore(api: MockAPIClient())
        await store.load(tenantID: tenantID)
        let alerts = store.state.value ?? []
        XCTAssertFalse(alerts.isEmpty)
        XCTAssertTrue(alerts.allSatisfy { $0.tenantID == tenantID })
        XCTAssertEqual(store.openCount, alerts.filter { $0.status == .open }.count)
    }

    func testFilterNarrowsVisibleAlerts() async {
        let store = AlertsStore(api: MockAPIClient())
        await store.load(tenantID: tenantID)
        store.filter = AlertFilter(status: .resolved)
        XCTAssertTrue(store.visible?.allSatisfy { $0.status == .resolved } ?? false)
    }

    func testSaveKeepsTheChange() async throws {
        let api = MockAPIClient()
        let store = AlertsStore(api: api)
        await store.load(tenantID: tenantID)
        let alert = try XCTUnwrap(store.state.value?.first { $0.status == .open })

        await store.save(alert.resolved())

        XCTAssertEqual(store.alert(id: alert.id)?.status, .resolved)
        XCTAssertNil(store.saveError)
        let saved = try await api.alerts(tenantID: tenantID).first { $0.id == alert.id }
        XCTAssertEqual(saved?.status, .resolved)
    }

    func testFailedSaveRollsBack() async throws {
        // StubAPI loads alerts but refuses every save.
        let store = AlertsStore(api: StubAPI())
        await store.load(tenantID: tenantID)
        let alert = try XCTUnwrap(store.state.value?.first)

        await store.save(alert.resolved())

        XCTAssertEqual(store.alert(id: alert.id)?.status, alert.status)
        XCTAssertEqual(store.saveError, .offline)
    }

    func testSwitchingTenantReplacesAlerts() async {
        let store = AlertsStore(api: MockAPIClient())
        await store.load(tenantID: tenantID)
        let other = MockData.tenants.first { $0.id != tenantID }!.id
        await store.load(tenantID: other)
        XCTAssertTrue(store.state.value?.allSatisfy { $0.tenantID == other } ?? false)
    }
}

/// Loads fine, but every save fails as if the phone were offline.
private struct StubAPI: APIClient {
    func tenants() async throws -> [Tenant] { MockData.tenants }
    func alerts(tenantID: String) async throws -> [SecurityAlert] {
        MockData.alerts.filter { $0.tenantID == tenantID }
    }
    func updateAlert(_ alert: SecurityAlert) async throws -> SecurityAlert { throw APIError.offline }
    func riskReport(tenantID: String) async throws -> RiskReport { throw APIError.notFound }
    func devices(tenantID: String) async throws -> [Device] { [] }
    func dataSources(tenantID: String) async throws -> [DataSource] { [] }
}
