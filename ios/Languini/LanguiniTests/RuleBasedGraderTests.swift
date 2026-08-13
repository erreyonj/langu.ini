import Foundation
@testable import Languini
import XCTest

final class RuleBasedGraderTests: XCTestCase {
    func testPerfectTokenMatch() async {
        let grader = RuleBasedGrader()
        let result = await grader.grade(
            response: "Yo quiero agua, por favor",
            expectation: .tokens(
                required: ["yo", "quiero", "agua", "por favor"],
                forbidden: ["water"],
                fuzzy: true
            )
        )
        XCTAssertEqual(result.outcome, .perfect)
        XCTAssertEqual(result.score, 1.0, accuracy: 0.001)
    }

    func testTabooHit() async {
        let grader = RuleBasedGrader()
        let result = await grader.grade(
            response: "water please",
            expectation: .tokens(
                required: ["agua"],
                forbidden: ["water"],
                fuzzy: true
            )
        )
        XCTAssertEqual(result.outcome, .tabooHit)
    }

    func testPartialCredit() async {
        let grader = RuleBasedGrader()
        let result = await grader.grade(
            response: "quiero agua",
            expectation: .tokens(
                required: ["yo", "quiero", "agua", "por favor"],
                forbidden: [],
                fuzzy: true
            )
        )
        XCTAssertEqual(result.outcome, .partial)
        XCTAssertEqual(result.matchedRequired.count, 2)
    }

    func testSRSEasyAdvancesInterval() {
        let scheduler = SRSScheduler()
        let card = scheduler.newCard(deviceId: "test", itemKind: "vocab", itemId: UUID())
        let updated = scheduler.apply(rating: .easy, to: card)
        XCTAssertGreaterThan(updated.intervalDays, 0)
        XCTAssertEqual(updated.reps, 1)
    }
}
