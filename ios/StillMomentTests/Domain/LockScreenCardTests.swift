//
//  LockScreenCardTests.swift
//  Still Moment
//
//  ios-074: the times the Lock Screen card follows on its own, without the app.
//

import XCTest
@testable import StillMoment

final class LockScreenCardTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    /// 10 minutes of meditation after 15 seconds of preparation
    private var sut: LockScreenCard {
        LockScreenCard(startDate: self.start, sessionSeconds: 615)
    }

    func testSwitchesToFinishedAtTheEndOfTheMeditation() {
        XCTAssertEqual(self.sut.sessionEnd, self.start.addingTimeInterval(615))
    }

    func testRemainingMinutesAreRoundedUp() {
        XCTAssertEqual(self.minutesShown(withRemaining: 9 * 60 + 40), 10)
        XCTAssertEqual(self.minutesShown(withRemaining: 2 * 60 + 1), 3)
        XCTAssertEqual(self.minutesShown(withRemaining: 56), 1)
    }

    func testNeverShowsZeroMinutesWhileTheMeditationRuns() {
        XCTAssertEqual(self.minutesShown(withRemaining: 1), 1)
    }

    func testStaysAtMostThirtyMinutesAfterTheEnd() {
        XCTAssertEqual(self.sut.removalDate, self.sut.sessionEnd.addingTimeInterval(30 * 60))
    }

    // MARK: - Helpers

    /// What the card reads: the system rounds the time until `countdownEnd` down to whole minutes.
    private func minutesShown(withRemaining seconds: TimeInterval) -> Int {
        let now = self.sut.sessionEnd.addingTimeInterval(-seconds)
        return Int(self.sut.countdownEnd.timeIntervalSince(now)) / 60
    }
}
