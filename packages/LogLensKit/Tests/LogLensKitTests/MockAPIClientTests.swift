import Foundation
import XCTest
@testable import LogLensKit

final class MockAPIClientTests: XCTestCase {
    func testAlertsAreScopedToTenant() async throws {
        let api = MockAPIClient()
        let alerts = try await api.alerts(tenantID: "t-northgate")
        XCTAssertFalse(alerts.isEmpty)
        XCTAssertTrue(alerts.allSatisfy { $0.tenantID == "t-northgate" })
    }

    func testUpdateAlertPersistsForInstance() async throws {
        let api = MockAPIClient()
        var alert = try await api.alerts(tenantID: MockData.primaryTenantID).first!
        alert.status = .resolved
        alert.steps[0].isDone = true
        _ = try await api.updateAlert(alert)

        let reloaded = try await api.alerts(tenantID: MockData.primaryTenantID).first { $0.id == alert.id }!
        XCTAssertEqual(reloaded.status, .resolved)
        XCTAssertTrue(reloaded.steps[0].isDone)
    }

    func testUpdateUnknownAlertThrowsNotFound() async {
        let api = MockAPIClient()
        var alert = MockData.alerts[0]
        alert = SecurityAlert(id: "missing", tenantID: alert.tenantID, ruleID: alert.ruleID, severity: alert.severity,
                              detectedAt: alert.detectedAt, title: alert.title, whatHappened: alert.whatHappened,
                              whyItMatters: alert.whyItMatters, confidence: alert.confidence,
                              confidenceReason: alert.confidenceReason, steps: alert.steps,
                              technicalDetails: alert.technicalDetails)
        do {
            _ = try await api.updateAlert(alert)
            XCTFail("Expected notFound")
        } catch {
            XCTAssertEqual(error as? APIError, .notFound)
        }
    }

    func testConfiguredFailureIsThrown() async {
        let api = MockAPIClient(failure: .offline)
        do {
            _ = try await api.tenants()
            XCTFail("Expected offline")
        } catch {
            XCTAssertEqual(error as? APIError, .offline)
        }
    }

    func testEveryTenantHasAReport() async throws {
        let api = MockAPIClient()
        for tenant in try await api.tenants() {
            let report = try await api.riskReport(tenantID: tenant.id)
            XCTAssertEqual(report.tenantID, tenant.id)
        }
    }
}
