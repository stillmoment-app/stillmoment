//
//  TimerViewModelLockScreenCardTests.swift
//  Still Moment
//
//  ios-074: the Lock Screen card over the course of a silent meditation.
//

import XCTest
@testable import StillMoment

@MainActor
final class TimerViewModelLockScreenCardTests: XCTestCase {
    // swiftlint:disable:next implicitly_unwrapped_optional
    private var sut: TimerViewModel!
    // swiftlint:disable:next implicitly_unwrapped_optional
    private var timerService: MockTimerService!
    // swiftlint:disable:next implicitly_unwrapped_optional
    private var audioService: MockAudioService!
    // swiftlint:disable:next implicitly_unwrapped_optional
    private var card: MockLockScreenCardService!
    // swiftlint:disable:next implicitly_unwrapped_optional
    private var clock: MockClock!

    override func setUp() {
        super.setUp()
        self.timerService = MockTimerService()
        self.audioService = MockAudioService()
        self.card = MockLockScreenCardService()
        self.clock = MockClock()
        self.sut = TimerViewModel(
            timerService: self.timerService,
            audioService: self.audioService,
            soundRepository: MockBackgroundSoundRepository(),
            praxisRepository: MockPraxisRepository(),
            customAudioRepository: MockCustomAudioRepository(),
            soundscapeResolver: MockSoundscapeResolver(),
            lockScreenCardService: self.card,
            clock: self.clock
        )
        self.sut.selectedMinutes = 10
        self.sut.settings.preparationTimeEnabled = true
        self.sut.settings.preparationTimeSeconds = 15
    }

    override func tearDown() {
        self.sut = nil
        self.timerService = nil
        self.audioService = nil
        self.card = nil
        self.clock = nil
        super.tearDown()
    }

    func testCardEndsWithTheMeditationThatWasStarted() {
        // When
        self.sut.startTimer()

        // Then — preparation and meditation, counted from now
        XCTAssertEqual(self.card.calls, [.show(self.expectedCard)])
        XCTAssertEqual(self.timerService.lastStartPreparationTime, 15)
    }

    func testCardSaysFinishedWithTheEndGongAndStays() {
        // Given
        self.sut.startTimer()
        let shown = self.expectedCard

        // When — the timer reaches zero, then the end gong rings out
        self.reachTheEnd()
        self.audioService.gongCompletionSubject.send()
        self.processMainQueue()

        // Then
        XCTAssertEqual(self.sut.timerState, .completed)
        XCTAssertEqual(self.card.calls, [.show(shown), .markFinished])
    }

    func testOpeningTheAppAfterTheEndRemovesTheCard() {
        // Given
        self.sut.startTimer()
        self.reachTheEnd()

        // When
        self.sut.dispatch(.appBecameActive)

        // Then
        XCTAssertEqual(self.card.calls.last, .remove)
    }

    func testCancellingRemovesTheCard() {
        // Given
        self.sut.startTimer()
        self.processMainQueue()

        // When
        self.sut.resetTimer()

        // Then
        XCTAssertEqual(self.card.calls.last, .remove)
    }

    func testNextMeditationGetsItsOwnCard() {
        // Given — a finished meditation, back on the timer screen
        self.sut.startTimer()
        self.reachTheEnd()
        self.sut.resetTimer()

        // When — half an hour later the next one starts
        self.clock.advanceTime(by: 1800)
        self.sut.startTimer()

        // Then
        XCTAssertEqual(self.card.calls.suffix(2), [.remove, .show(self.expectedCard)])
    }

    /// The mock shows nothing, like the real service with Live Activities switched off.
    func testMeditationRunsAsUsualWithoutACard() {
        // When
        self.sut.startTimer()
        self.sut.dispatch(.preparationFinished)
        self.reachTheEnd()

        // Then
        XCTAssertEqual(self.sut.timerState, .endGong)
        XCTAssertTrue(self.audioService.playStartGongCalled)
        XCTAssertTrue(self.audioService.playCompletionSoundCalled)
        XCTAssertNil(self.sut.errorMessage)
    }

    // MARK: - Helpers

    /// The card of a 10-minute meditation with 15 seconds of preparation that starts now
    private var expectedCard: LockScreenCard {
        LockScreenCard(startDate: self.clock.now(), sessionSeconds: 615)
    }

    private func reachTheEnd() {
        self.processMainQueue()
        self.timerService.simulateCompletion()
        self.processMainQueue()
    }

    private func processMainQueue() {
        let processed = expectation(description: "main queue processed")
        DispatchQueue.main.async { processed.fulfill() }
        wait(for: [processed], timeout: 1)
    }
}
