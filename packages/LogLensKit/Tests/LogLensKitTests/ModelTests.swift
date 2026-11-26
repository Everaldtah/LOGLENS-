import Foundation
import XCTest
@testable import LogLensKit

final class ModelTests: XCTestCase {
    func testSeverityOrdering() {
        XCTAssertTrue(Severity.low < .medium)
        XCTAssertTrue(Severity.high < .critical)
        XCTAssertEqual(Severity.allCases.max(), .critical)
    }

    func testFeedSortPutsOpenCriticalFirstAndResolvedLast() {
        let sorted = MockData.alerts.sortedForFeed()
        XCTAssertEqual(sorted.first?.severity, .critical)
        XCTAssertEqual(sorted.first?.status, .open)
        XCTAssertEqual(sorted.last?.status, .resolved)
    }

    func testFeedSortNewestFirstWithinSameSeverity() {
        let hartleyOpenHigh = MockData.alerts
            .filter { $0.tenantID == "t-hartley" && $0.status == .open && $0.severity == .high }
            .sortedForFeed()
        XCTAssertEqual(hartleyOpenHigh.map(\.id), ["a-1001", "a-1002"])
    }

    func testRiskBands() {
        XCTAssertEqual(RiskBand(score: 0), .low)
        XCTAssertEqual(RiskBand(score: 25), .moderate)
        XCTAssertEqual(RiskBand(score: 62), .elevated)
        XCTAssertEqual(RiskBand(score: 100), .high)
    }

    func testReportChangeFromLastWeek() {
        let report = MockData.reports.first { $0.tenantID == "t-hartley" }!
        XCTAssertEqual(report.changeFromLastWeek, 18)
        let single = MockData.reports.first { $0.tenantID == "t-brightside" }!
        XCTAssertNil(single.changeFromLastWeek)
    }

    func testTenantMonthlyCost() {
        let hartley = MockData.tenants.first { $0.id == "t-hartley" }!
        XCTAssertEqual(hartley.monthlyCostPence, 24 * 450)
    }

    func testAlertRoundTripsThroughJSON() throws {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let original = MockData.alerts[0]
        let decoded = try decoder.decode(SecurityAlert.self, from: encoder.encode(original))
        XCTAssertEqual(decoded, original)
    }

    func testEveryAlertFollowsPlainEnglishFormat() {
        for alert in MockData.alerts {
            XCTAssertLessThan(alert.title.split(separator: " ").count, 8, "Title too long: \(alert.title)")
            XCTAssertTrue((3...5).contains(alert.steps.count), "\(alert.id) needs 3 to 5 steps")
            XCTAssertFalse(alert.whatHappened.isEmpty)
            XCTAssertFalse(alert.whyItMatters.isEmpty)
            XCTAssertFalse(alert.technicalDetails.isEmpty)
        }
    }

    func testFixtureIDsAreUnique() {
        XCTAssertEqual(Set(MockData.alerts.map(\.id)).count, MockData.alerts.count)
        XCTAssertEqual(Set(MockData.devices.map(\.id)).count, MockData.devices.count)
    }
}
