//
//  TimerReducerLockScreenCardTests.swift
//  Still Moment
//
//  ios-074: when the Lock Screen card appears, says "finished" and goes away.
//

import XCTest
@testable import StillMoment

final class TimerReducerLockScreenCardTests: XCTestCase {
    // MARK: - Start

    func testCardCoversPreparationAndMeditation() {
        let settings = MeditationSettings(preparationTimeEnabled: true, preparationTimeSeconds: 15)

        XCTAssertEqual(
            self.cardEffects(of: .startPressed, in: .idle, settings: settings),
            [.showLockScreenCard(sessionSeconds: 10 * 60 + 15)]
        )
    }

    func testCardCoversOnlyTheMeditationWithoutPreparation() {
        let settings = MeditationSettings(preparationTimeEnabled: false, preparationTimeSeconds: 15)

        XCTAssertEqual(
            self.cardEffects(of: .startPressed, in: .idle, settings: settings),
            [.showLockScreenCard(sessionSeconds: 10 * 60)]
        )
    }

    func testNoCardWhenNoMeditationStarts() {
        XCTAssertEqual(self.cardEffects(of: .startPressed, in: .idle, selectedMinutes: 0), [])
    }

    // MARK: - End

    func testCardSaysFinishedWithTheEndGong() {
        XCTAssertEqual(self.cardEffects(of: .timerCompleted, in: .endGong), [.finishLockScreenCard])
    }

    func testCardStaysFinishedWhenTheEndGongHasRungOut() {
        XCTAssertEqual(self.cardEffects(of: .endGongFinished, in: .endGong), [])
    }

    // MARK: - Cancel and back

    func testCardGoesAwayWhenTheUserLeavesTheMeditation() {
        for state in [TimerState.preparation, .startGong, .running, .endGong, .completed] {
            XCTAssertEqual(self.cardEffects(of: .resetPressed, in: state), [.removeLockScreenCard], "\(state)")
        }
    }

    // MARK: - Opening the app

    func testOpeningTheAppRemovesTheCardOnceTheMeditationIsOver() {
        for state in [TimerState.endGong, .completed] {
            XCTAssertEqual(self.cardEffects(of: .appBecameActive, in: state), [.removeLockScreenCard], "\(state)")
        }
    }

    func testOpeningTheAppKeepsTheCardWhileTheMeditationRuns() {
        for state in [TimerState.preparation, .startGong, .running] {
            XCTAssertEqual(self.cardEffects(of: .appBecameActive, in: state), [], "\(state)")
        }
    }

    /// Without a meditation there can only be a card of an earlier run, and the launch removes that one.
    func testOpeningTheAppWithoutAMeditationLeavesTheCardToTheLaunch() {
        XCTAssertEqual(self.cardEffects(of: .appBecameActive, in: .idle), [])
    }

    // MARK: - Helpers

    private func cardEffects(
        of action: TimerAction,
        in state: TimerState,
        selectedMinutes: Int = 10,
        settings: MeditationSettings = .default
    ) -> [TimerEffect] {
        let effects = TimerReducer.reduce(
            action: action,
            timerState: state,
            selectedMinutes: selectedMinutes,
            settings: settings
        )
        return effects.filter { effect in
            switch effect {
            case .showLockScreenCard,
                 .finishLockScreenCard,
                 .removeLockScreenCard:
                true
            default:
                false
            }
        }
    }
}
