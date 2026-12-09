import Foundation
import XCTest
@testable import LogLensKit

final class AlertActionsTests: XCTestCase {
    private var alert: SecurityAlert { MockData.alerts.first { $0.id == "a-1001" }! }

    func testSettingStepMarksOnlyThatStep() {
        let stepID = alert.steps[0].id
        let wasDone = alert.steps[0].isDone
        let changed = alert.settingStep(stepID, done: !wasDone)
        XCTAssertEqual(changed.steps[0].isDone, !wasDone)
        XCTAssertEqual(Array(changed.steps.dropFirst()), Array(alert.steps.dropFirst()))
    }

    func testSettingUnknownStepChangesNothing() {
        XCTAssertEqual(alert.settingStep("nope", done: true), alert)
    }

    func testAllStepsDone() {
        var changed = alert
        for step in alert.steps { changed = changed.settingStep(step.id, done: true) }
        XCTAssertTrue(changed.allStepsDone)
        XCTAssertEqual(changed.completedStepCount, alert.steps.count)
    }

    func testSnoozeResolveReopen() {
        let until = Date(timeIntervalSince1970: 1_800_000_000)
        let snoozed = alert.snoozed(until: until)
        XCTAssertEqual(snoozed.status, .snoozed)
        XCTAssertEqual(snoozed.snoozedUntil, until)

        let resolved = snoozed.resolved()
        XCTAssertEqual(resolved.status, .resolved)
        XCTAssertNil(resolved.snoozedUntil)

        let reopened = snoozed.reopened()
        XCTAssertEqual(reopened.status, .open)
        XCTAssertNil(reopened.snoozedUntil)
    }

    func testSnoozeUntilTomorrowMorningIsNineInLondon() {
        // 26 Nov 2026 14:05 UTC (GMT in London) -> 27 Nov 2026 at 09:00
        let now = Date(timeIntervalSince1970: 1_795_701_900)
        let until = SnoozeOption.tomorrowMorning.until(from: now)
        XCTAssertEqual(UKFormat.time(until), "09:00")
        XCTAssertGreaterThan(until, now)
        XCTAssertLessThan(until.timeIntervalSince(now), 2 * 86_400)
        XCTAssertNotEqual(UKFormat.date(until), UKFormat.date(now))
    }

    func testSnoozeFixedLengths() {
        let now = Date(timeIntervalSince1970: 1_795_701_900)
        XCTAssertEqual(SnoozeOption.oneHour.until(from: now).timeIntervalSince(now), 3600)
        XCTAssertEqual(SnoozeOption.oneWeek.until(from: now).timeIntervalSince(now), 604_800)
    }

    func testFilterDefaultsToEverything() {
        let filter = AlertFilter()
        XCTAssertFalse(filter.isActive)
        XCTAssertEqual(filter.apply(MockData.alerts).count, MockData.alerts.count)
    }

    func testFilterBySeverityAndStatus() {
        let filter = AlertFilter(severities: [.high, .critical], status: .open)
        XCTAssertTrue(filter.isActive)
        let result = filter.apply(MockData.alerts)
        XCTAssertFalse(result.isEmpty)
        XCTAssertTrue(result.allSatisfy { $0.status == .open && $0.severity >= .high })
    }
}
