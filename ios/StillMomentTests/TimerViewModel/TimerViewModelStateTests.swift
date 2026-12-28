//
//  TimerViewModelStateTests.swift
//  Still Moment
//

import XCTest
@testable import StillMoment

/// Tests for TimerViewModel state transitions, timer updates, and completion
@MainActor
final class TimerViewModelStateTests: XCTestCase {
    // swiftlint:disable:next implicitly_unwrapped_optional
    var sut: TimerViewModel!
    // swiftlint:disable:next implicitly_unwrapped_optional
    var mockTimerService: MockTimerService!
    // swiftlint:disable:next implicitly_unwrapped_optional
    var mockAudioService: MockAudioService!
    // swiftlint:disable:next implicitly_unwrapped_optional
    var mockPraxisRepository: MockPraxisRepository!

    override func setUp() {
        super.setUp()
        self.mockTimerService = MockTimerService()
        self.mockAudioService = MockAudioService()
        self.mockPraxisRepository = MockPraxisRepository()

        self.sut = TimerViewModel(
            timerService: self.mockTimerService,
            audioService: self.mockAudioService,
            soundRepository: MockBackgroundSoundRepository(),
            praxisRepository: self.mockPraxisRepository,
            customAudioRepository: MockCustomAudioRepository(),
            soundscapeResolver: MockSoundscapeResolver()
        )
    }

    override func tearDown() {
        self.sut = nil
        self.mockTimerService = nil
        self.mockAudioService = nil
        self.mockPraxisRepository = nil
        super.tearDown()
    }

    // MARK: - Laufende Sitzung (Bild und Schliessen-Knopf)

    func testSessionRunsFromPreparationToClosingGong() {
        for state in [TimerState.preparation, .startGong, .running, .endGong] {
            self.sut.timer = .stub(state: state)

            XCTAssertTrue(self.sut.isSessionRunning, "\(state)")
        }
    }

    func testNoSessionRunsWhileSettingUp() {
        XCTAssertEqual(self.sut.timerState, .idle)
        XCTAssertFalse(self.sut.isSessionRunning)
    }

    func testNoSessionRunsOnTheCompletionScreen() {
        self.sut.timer = .stub(remainingSeconds: 0, state: .completed)

        XCTAssertFalse(self.sut.isSessionRunning)
    }

    func testSessionEndsWithTheCloseButton() {
        // Given
        self.sut.timer = .stub(state: .running)
        XCTAssertTrue(self.sut.isSessionRunning)

        // When
        self.sut.resetTimer()

        // Then
        XCTAssertFalse(self.sut.isSessionRunning)
    }

    // MARK: - State Updates

    func testTimerStateUpdatesFromService() {
        // Given
        let expectation = expectation(description: "State updates")

        // When
        self.sut.startTimer()

        // Wait for state to update
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            // Then
            XCTAssertTrue(self.sut.isRunning)
            XCTAssertEqual(self.sut.remainingSeconds, 600) // 10 minutes
            expectation.fulfill()
        }

        wait(for: [expectation], timeout: 1.0)
    }

    func testCompletionTriggersEndGongPhase() {
        // Given
        let expectation = expectation(description: "Sound plays on completion")

        // When - Timer reaches zero
        self.mockTimerService.simulateCompletion()

        // Wait for endGong phase
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            // Then - Should be in endGong (gong is playing), not completed yet
            XCTAssertTrue(self.mockAudioService.playCompletionSoundCalled)
            XCTAssertEqual(self.sut.timerState, .endGong)

            // When - Gong finishes (audio callback)
            self.mockAudioService.gongCompletionSubject.send()

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                // Then - Now should be completed
                XCTAssertEqual(self.sut.timerState, .completed)
                XCTAssertTrue(self.mockAudioService.deactivateTimerSessionCalled)
                expectation.fulfill()
            }
        }

        wait(for: [expectation], timeout: 2.0)
    }

    func testStartGongEnd_beginsMeditationWithBackgroundSound() {
        // Given - the start gong rings
        let expectation = expectation(description: "Meditation begins")
        self.sut.startTimer()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            XCTAssertEqual(self.sut.timerState, .startGong)

            // When - the gong ends (rang out, interrupted or could not start — shared-147)
            self.mockAudioService.gongCompletionSubject.send()

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                // Then - the meditation begins with its background sound
                XCTAssertTrue(self.mockTimerService.beginRunningPhaseCalled)
                XCTAssertEqual(self.sut.timerState, .running)
                XCTAssertTrue(self.mockAudioService.startBackgroundAudioCalled)
                expectation.fulfill()
            }
        }

        wait(for: [expectation], timeout: 2.0)
    }
}
