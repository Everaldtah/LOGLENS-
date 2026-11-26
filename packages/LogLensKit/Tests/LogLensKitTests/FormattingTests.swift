import Foundation
import XCTest
@testable import LogLensKit

final class FormattingTests: XCTestCase {
    func testUKDateInWinterIsGMT() {
        let date = MockData.at("2026-11-26T14:05:00Z")
        XCTAssertEqual(UKFormat.dateTime(date), "26 Nov 2026 at 14:05")
    }

    func testUKDateInSummerIsBST() {
        let date = MockData.at("2026-07-01T08:30:00Z")
        XCTAssertEqual(UKFormat.time(date), "09:30")
    }

    func testDateRollsOverAtLondonMidnight() {
        let date = MockData.at("2026-06-30T23:30:00Z") // 00:30 BST on 1 Jul
        XCTAssertEqual(UKFormat.date(date), "1 Jul 2026")
    }

    func testPounds() {
        XCTAssertEqual(UKFormat.pounds(pence: 450), "£4.50")
        XCTAssertEqual(UKFormat.pounds(pence: 10_800), "£108.00")
        XCTAssertEqual(UKFormat.pounds(pence: 5), "£0.05")
        XCTAssertEqual(UKFormat.pounds(pence: -250), "-£2.50")
    }

    func testRelative() {
        let now = MockData.at("2026-11-26T12:00:00Z")
        XCTAssertEqual(UKFormat.relative(now.addingTimeInterval(-30), now: now), "Just now")
        XCTAssertEqual(UKFormat.relative(now.addingTimeInterval(-60), now: now), "1 minute ago")
        XCTAssertEqual(UKFormat.relative(now.addingTimeInterval(-3 * 3600), now: now), "3 hours ago")
        XCTAssertEqual(UKFormat.relative(now.addingTimeInterval(-30 * 3600), now: now), "Yesterday")
        XCTAssertEqual(UKFormat.relative(now.addingTimeInterval(-5 * 86_400), now: now), "21 Nov 2026")
    }

    func testGlossary() {
        XCTAssertEqual(PlainEnglish.withExplanation("MFA"), "MFA (the code or approval on your phone)")
        XCTAssertEqual(PlainEnglish.withExplanation("Unknown"), "Unknown")
    }

    func testStepProgress() {
        XCTAssertEqual(PlainEnglish.stepProgress(done: 1, total: 4), "1 of 4 steps done")
        XCTAssertEqual(PlainEnglish.stepProgress(done: 3, total: 3), "All steps done")
        XCTAssertEqual(PlainEnglish.stepProgress(done: 0, total: 0), "No steps needed")
    }
}
