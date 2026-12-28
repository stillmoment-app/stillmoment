//
//  TimerStateTests.swift
//  Still Moment
//
//  Welche Zustaende des Timers zu einer Sitzung gehoeren.
//

import XCTest
@testable import StillMoment

final class TimerStateTests: XCTestCase {
    func testSessionIsActiveFromPreparationToClosingGong() {
        for state in [TimerState.preparation, .startGong, .running, .endGong] {
            XCTAssertTrue(state.isSessionActive, "\(state)")
        }
    }

    func testNoSessionIsActiveWhileSettingUpOrOnTheCompletionScreen() {
        XCTAssertFalse(TimerState.idle.isSessionActive)
        XCTAssertFalse(TimerState.completed.isSessionActive)
    }
}
