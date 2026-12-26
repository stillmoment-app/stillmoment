//
//  PlayerViewModelInterruptionTests.swift
//  Still Moment
//
//  ViewModel tests - phone calls and other interruptions during a guided meditation (ios-065)
//

import Combine
import XCTest
@testable import StillMoment

@MainActor
final class PlayerViewModelInterruptionTests: XCTestCase {
    // MARK: Internal

    // swiftlint:disable:next implicitly_unwrapped_optional
    var sut: GuidedMeditationPlayerViewModel!
    // swiftlint:disable:next implicitly_unwrapped_optional
    var mockPlayerService: MockAudioPlayerService!
    // swiftlint:disable:next implicitly_unwrapped_optional
    var mockClock: MockClock!
    // swiftlint:disable:next implicitly_unwrapped_optional
    var mockGongPlayer: MockMeditationGongPlayer!

    override func setUp() {
        super.setUp()
        self.mockPlayerService = MockAudioPlayerService()
        self.mockClock = MockClock()
        self.mockGongPlayer = MockMeditationGongPlayer()
    }

    override func tearDown() {
        self.sut?.cleanup()
        self.sut = nil
        self.mockPlayerService = nil
        self.mockClock = nil
        self.mockGongPlayer = nil
        super.tearDown()
    }

    // MARK: - During playback

    func testInterruption_whilePlaying_showsMeditationPaused() async {
        // Given
        await self.startMeditation()

        // When: a phone call comes in
        await self.interrupt()

        // Then: the play button shows the pause
        XCTAssertFalse(self.sut.isPlaying)
        XCTAssertTrue(self.sut.isPaused)
    }

    func testTapOnPlay_afterInterruption_continuesAtSamePositionWithoutPreRoll() async {
        // Given: the call paused the meditation at 5:00
        self.sut = self.createViewModel(startGongEnabled: true)
        await self.sut.loadAudio()
        self.sut.startPlayback()
        self.mockGongPlayer.finishPlaying()
        self.mockClock.tick()
        self.mockPlayerService.currentTime.send(300)
        await self.interrupt()

        // When: the user taps Play after the call
        self.sut.togglePlayPause()

        // Then: it goes on at 5:00 — no jump, no second start gong
        XCTAssertEqual(self.mockPlayerService.playCallCount, 1)
        XCTAssertNil(self.mockPlayerService.seekTime)
        XCTAssertEqual(self.mockGongPlayer.playCallCount, 1)
        XCTAssertEqual(self.mockPlayerService.state.value, .playing)
    }

    func testInterruption_whenPausedByUser_staysPaused() async {
        // Given: the user had paused before the call
        await self.startMeditation()
        self.sut.togglePlayPause()
        let playsBefore = self.mockPlayerService.playCallCount

        // When
        await self.interrupt()

        // Then
        XCTAssertEqual(self.mockPlayerService.state.value, .paused)
        XCTAssertEqual(self.mockPlayerService.playCallCount, playsBefore)
    }

    func testInterruption_whileScrubbing_releaseDoesNotResume() async {
        // Given: the user holds the waveform of a playing meditation
        await self.startMeditation()
        self.sut.beginScrub()
        let playsBefore = self.mockPlayerService.playCallCount

        // When: a call comes in, then the finger lets go
        await self.interrupt()
        self.sut.endScrub()

        // Then: the meditation stays paused
        XCTAssertEqual(self.mockPlayerService.playCallCount, playsBefore)
        XCTAssertEqual(self.mockPlayerService.state.value, .paused)
    }

    // MARK: - During the pre-roll

    func testInterruption_duringPreparation_meditationDoesNotStart() async {
        // Given: the preparation countdown runs
        self.sut = self.createViewModel(startGongEnabled: true, preparationTimeSeconds: 3)
        await self.sut.loadAudio()
        self.sut.startPlayback()

        // When: a call comes in, and the countdown would have ended meanwhile
        await self.interrupt()
        self.mockClock.advance(ticks: 3)

        // Then: no start gong, no meditation; the player waits paused at the beginning
        XCTAssertEqual(self.mockGongPlayer.playCallCount, 0)
        self.assertMeditationNotStarted()
        XCTAssertEqual(self.sut.phase, .playing)
        XCTAssertTrue(self.sut.isPaused)
        XCTAssertTrue(self.mockPlayerService.silentBackgroundAudioStopped)
    }

    func testInterruption_duringStartGong_meditationDoesNotStart() async {
        // Given: the start gong rings
        self.sut = self.createViewModel(startGongEnabled: true)
        await self.sut.loadAudio()
        self.sut.startPlayback()

        // When: the call ends the gong (its completion fires), then reaches the player
        self.mockGongPlayer.finishPlaying()
        await self.interrupt()
        self.mockClock.tick()

        // Then: no breath pause runs out into the meditation
        self.assertMeditationNotStarted()
        XCTAssertEqual(self.sut.phase, .playing)
    }

    func testInterruption_duringStartGong_lateGongCompletionDoesNotStartMeditation() async {
        // Given: the start gong rings
        self.sut = self.createViewModel(startGongEnabled: true)
        await self.sut.loadAudio()
        self.sut.startPlayback()

        // When: the call reaches the player before the gong's completion arrives
        await self.interrupt()
        self.mockGongPlayer.deliverLateCompletion()
        self.mockClock.tick()

        // Then
        self.assertMeditationNotStarted()
    }

    func testInterruption_duringBreathPause_meditationDoesNotStart() async {
        // Given: the gong has faded, the breath pause runs
        self.sut = self.createViewModel(startGongEnabled: true)
        await self.sut.loadAudio()
        self.sut.startPlayback()
        self.mockGongPlayer.finishPlaying()

        // When: a call comes in, and the breath pause would have elapsed
        await self.interrupt()
        self.mockClock.tick()

        // Then
        self.assertMeditationNotStarted()
        XCTAssertEqual(self.sut.phase, .playing)
    }

    func testTapOnPlay_afterInterruptedStartGong_restartsPreRollAndStartsOnce() async {
        // Given: the call aborted the pre-roll during the start gong
        self.sut = self.createViewModel(startGongEnabled: true)
        await self.sut.loadAudio()
        self.sut.startPlayback()
        self.mockGongPlayer.finishPlaying()
        await self.interrupt()

        // When: the user taps Play, then gong and breath pause run out
        self.sut.togglePlayPause()
        XCTAssertEqual(self.sut.phase, .preRoll)
        self.mockGongPlayer.finishPlaying()
        self.mockClock.tick()

        // Then: the start gong rang again and the meditation began exactly once
        XCTAssertEqual(self.mockGongPlayer.playCallCount, 2)
        XCTAssertEqual(self.mockPlayerService.transitionFromSilentToPlaybackCallCount, 1)
        XCTAssertEqual(self.mockPlayerService.playCallCount, 0)
    }

    func testTapOnPlay_afterInterruptedPreparation_restartsCountdownAndStartsOnce() async {
        // Given: the call aborted the preparation countdown
        self.sut = self.createViewModel(preparationTimeSeconds: 3)
        await self.sut.loadAudio()
        self.sut.startPlayback()
        self.mockClock.tick()
        await self.interrupt()

        // When: the user taps Play, then the full countdown runs out
        self.sut.togglePlayPause()
        XCTAssertEqual(self.sut.remainingCountdownSeconds, 3)
        self.mockClock.advance(ticks: 3)

        // Then: the meditation began exactly once
        XCTAssertEqual(self.mockPlayerService.transitionFromSilentToPlaybackCallCount, 1)
        XCTAssertEqual(self.mockPlayerService.playCallCount, 0)
    }

    // MARK: - After the interruption (shared-146)

    func testInterruptionEnded_withResume_continuesAtSamePositionWithoutPreRoll() async {
        // Given: the call paused the meditation at 5:00
        self.sut = self.createViewModel(startGongEnabled: true)
        await self.sut.loadAudio()
        self.sut.startPlayback()
        self.mockGongPlayer.finishPlaying()
        self.mockClock.tick()
        self.mockPlayerService.currentTime.send(300)
        await self.interrupt()

        // When: the call ends and the system gives the sound back
        await self.endInterruption(withResume: true)

        // Then: it goes on at 5:00 by itself — no jump, no second start gong
        XCTAssertTrue(self.sut.isPlaying)
        XCTAssertEqual(self.mockPlayerService.playCallCount, 1)
        XCTAssertNil(self.mockPlayerService.seekTime)
        XCTAssertEqual(self.mockGongPlayer.playCallCount, 1)
    }

    func testInterruptionEnded_withoutResume_staysPaused() async {
        // Given
        await self.startMeditation()
        await self.interrupt()

        // When: another app keeps the sound
        await self.endInterruption(withResume: false)

        // Then
        XCTAssertFalse(self.sut.isPlaying)
        XCTAssertTrue(self.sut.isPaused)
    }

    func testInterruptionEnded_whenPausedByUser_staysPaused() async {
        // Given: the user had paused before the call
        await self.startMeditation()
        self.sut.togglePlayPause()
        let playsBefore = self.mockPlayerService.playCallCount

        // When
        await self.interrupt()
        await self.endInterruption(withResume: true)

        // Then
        XCTAssertEqual(self.mockPlayerService.state.value, .paused)
        XCTAssertEqual(self.mockPlayerService.playCallCount, playsBefore)
    }

    func testInterruptionEnded_whileScrubbing_releaseDoesNotResume() async {
        // Given: the user holds the waveform of a playing meditation
        await self.startMeditation()
        self.sut.beginScrub()
        let playsBefore = self.mockPlayerService.playCallCount

        // When: a call comes and goes, then the finger lets go
        await self.interrupt()
        await self.endInterruption(withResume: true)
        self.sut.endScrub()

        // Then
        XCTAssertEqual(self.mockPlayerService.playCallCount, playsBefore)
        XCTAssertEqual(self.mockPlayerService.state.value, .paused)
    }

    func testInterruptionEnded_withResume_restartsPreparationAndStartsOnce() async {
        // Given: the call aborted the preparation countdown
        self.sut = self.createViewModel(preparationTimeSeconds: 3)
        await self.sut.loadAudio()
        self.sut.startPlayback()
        self.mockClock.tick()
        await self.interrupt()

        // When: the call ends with the sound given back, then the countdown runs out
        await self.endInterruption(withResume: true)
        XCTAssertEqual(self.sut.remainingCountdownSeconds, 3)
        self.mockClock.advance(ticks: 3)

        // Then: the full countdown ran again, the meditation began exactly once
        XCTAssertEqual(self.mockPlayerService.transitionFromSilentToPlaybackCallCount, 1)
        XCTAssertEqual(self.mockPlayerService.playCallCount, 0)
    }

    func testInterruptionEnded_withResume_restartsStartGongAndStartsOnce() async {
        // Given: the call aborted the pre-roll during the start gong
        self.sut = self.createViewModel(startGongEnabled: true)
        await self.sut.loadAudio()
        self.sut.startPlayback()
        self.mockGongPlayer.finishPlaying()
        await self.interrupt()

        // When: the call ends with the sound given back, then gong and breath pause run out
        await self.endInterruption(withResume: true)
        XCTAssertEqual(self.sut.phase, .preRoll)
        self.mockGongPlayer.finishPlaying()
        self.mockClock.tick()

        // Then: the start gong rang again and the meditation began exactly once, at the start
        XCTAssertEqual(self.mockGongPlayer.playCallCount, 2)
        XCTAssertEqual(self.mockPlayerService.transitionFromSilentToPlaybackCallCount, 1)
        XCTAssertEqual(self.mockPlayerService.playCallCount, 0)
        XCTAssertNil(self.mockPlayerService.seekTime)
    }

    func testInterruptionEnded_withoutResume_preRollWaitsForTap() async {
        // Given: the call aborted the preparation countdown
        self.sut = self.createViewModel(preparationTimeSeconds: 3)
        await self.sut.loadAudio()
        self.sut.startPlayback()
        await self.interrupt()

        // When: the call ends without the sound given back
        await self.endInterruption(withResume: false)
        self.mockClock.advance(ticks: 3)

        // Then: nothing starts; the player waits paused at the beginning
        self.assertMeditationNotStarted()
        XCTAssertTrue(self.sut.isPaused)
    }

    func testMovingThePosition_afterInterruptedPreRoll_doesNothing() async {
        // Given: the call aborted the preparation; the player waits paused at the beginning
        self.sut = self.createViewModel(preparationTimeSeconds: 3)
        await self.sut.loadAudio()
        self.sut.startPlayback()
        await self.interrupt()
        await self.endInterruption(withResume: false)

        // When: the user taps the end of the line, drags the pearl and the wave there
        self.sut.seek(toFraction: 1)
        self.sut.scrub(toFraction: 1)
        XCTAssertFalse(self.sut.isDragging)
        self.sut.endScrub()
        self.sut.beginScrub()
        self.sut.scrub(to: 600)
        self.sut.endScrub()
        self.sut.skipForward()

        // Then: nothing moves, and Play begins the meditation at its beginning
        XCTAssertNil(self.mockPlayerService.seekTime)
        self.sut.togglePlayPause()
        self.mockClock.advance(ticks: 3)
        await self.drainMainQueue()
        XCTAssertEqual(self.sut.playbackState, .playing)
        XCTAssertNil(self.sut.completionEvent)

        // And from then on the position can be moved again
        self.sut.seek(toFraction: 0.5)
        XCTAssertEqual(self.mockPlayerService.seekTime, 300)
    }

    func testInterruptionEnded_afterTapRestartedPreRoll_doesNotStartItTwice() async {
        // Given: the call aborted the countdown, the user tapped Play during the call
        self.sut = self.createViewModel(preparationTimeSeconds: 3)
        await self.sut.loadAudio()
        self.sut.startPlayback()
        await self.interrupt()
        self.sut.togglePlayPause()
        self.mockClock.tick()

        // When: the call ends with the sound given back, then the countdown runs out
        await self.endInterruption(withResume: true)
        XCTAssertEqual(self.sut.remainingCountdownSeconds, 2)
        self.mockClock.advance(ticks: 2)

        // Then: no second pre-roll, the meditation began exactly once
        XCTAssertEqual(self.mockPlayerService.transitionFromSilentToPlaybackCallCount, 1)
    }

    func testTapOnPlay_whileCallStillHoldsSound_startsNoPreRollAndShowsNoError() async {
        // Given: the call aborted the countdown and still holds the sound
        self.sut = self.createViewModel(startGongEnabled: true, preparationTimeSeconds: 3)
        await self.sut.loadAudio()
        self.sut.startPlayback()
        await self.interrupt()
        self.mockPlayerService.startSilentBackgroundAudioShouldThrow = true

        // When: the user taps Play during the call, and time passes
        self.sut.togglePlayPause()
        self.mockClock.advance(ticks: 3)

        // Then: no countdown, no gong, no error; the player waits paused at the beginning
        XCTAssertEqual(self.sut.remainingCountdownSeconds, 0)
        XCTAssertEqual(self.mockGongPlayer.playCallCount, 0)
        self.assertMeditationNotStarted()
        XCTAssertNil(self.sut.errorMessage)
        XCTAssertTrue(self.sut.isPaused)
        XCTAssertEqual(self.sut.phase, .playing)
    }

    func testInterruptionEnded_afterTapFailedDuringCall_startsPreRollOnce() async {
        // Given: the call aborted the start gong; a tap during the call could not get the sound
        self.sut = self.createViewModel(startGongEnabled: true)
        await self.sut.loadAudio()
        self.sut.startPlayback()
        self.mockGongPlayer.finishPlaying()
        await self.interrupt()
        self.mockPlayerService.startSilentBackgroundAudioShouldThrow = true
        self.sut.togglePlayPause()
        XCTAssertEqual(self.mockGongPlayer.playCallCount, 1)

        // When: the call ends with the sound given back, then gong and breath pause run out
        self.mockPlayerService.startSilentBackgroundAudioShouldThrow = false
        await self.endInterruption(withResume: true)
        XCTAssertEqual(self.sut.phase, .preRoll)
        self.mockGongPlayer.finishPlaying()
        self.mockClock.tick()

        // Then: the pre-roll started once more, the meditation began exactly once
        XCTAssertEqual(self.mockGongPlayer.playCallCount, 2)
        XCTAssertEqual(self.mockPlayerService.transitionFromSilentToPlaybackCallCount, 1)
        XCTAssertNil(self.sut.errorMessage)
    }

    func testPreRoll_whenKeepAliveFailsWithoutInterruption_runsAsBefore() async {
        // Given: no interruption, but the silent keep-alive audio cannot start
        self.sut = self.createViewModel(preparationTimeSeconds: 3)
        await self.sut.loadAudio()
        self.mockPlayerService.startSilentBackgroundAudioShouldThrow = true

        // When
        self.sut.startPlayback()
        self.mockClock.advance(ticks: 3)

        // Then: the countdown still runs and starts the meditation (unchanged behavior)
        XCTAssertEqual(self.mockPlayerService.transitionFromSilentToPlaybackCallCount, 1)
    }

    func testInterruptionEnded_afterPlayerWasClosed_startsNothing() async {
        // Given: the call aborted the countdown, then the user closed the player
        self.sut = self.createViewModel(preparationTimeSeconds: 3)
        await self.sut.loadAudio()
        self.sut.startPlayback()
        await self.interrupt()
        self.sut.cleanup()

        // When
        await self.endInterruption(withResume: true)
        self.mockClock.advance(ticks: 3)

        // Then
        self.assertMeditationNotStarted()
        XCTAssertFalse(self.mockPlayerService.silentBackgroundAudioStarted)
    }

    // MARK: Private

    private func createViewModel(
        startGongEnabled: Bool = false,
        preparationTimeSeconds: Int? = nil
    ) -> GuidedMeditationPlayerViewModel {
        GuidedMeditationPlayerViewModel(
            meditation: GuidedMeditationTestHelpers.createTestMeditation(startGongEnabled: startGongEnabled),
            preparationTimeSeconds: preparationTimeSeconds,
            playerService: self.mockPlayerService,
            meditationService: MockGuidedMeditationService(),
            waveformProvider: MockWaveformProvider(),
            clock: self.mockClock,
            gongPlayer: self.mockGongPlayer,
            praxisRepository: MockPraxisRepository()
        )
    }

    /// Opens a meditation without pre-roll; it plays right away.
    private func startMeditation() async {
        self.sut = self.createViewModel()
        await self.sut.loadAudio()
        self.sut.startPlayback()
        await self.drainMainQueue()
    }

    /// A phone call begins; the ViewModel learns about it on the main queue.
    private func interrupt() async {
        self.mockPlayerService.simulateInterruption()
        await self.drainMainQueue()
    }

    /// The phone call ends, with or without the system giving the sound back.
    private func endInterruption(withResume: Bool) async {
        self.mockPlayerService.simulateInterruptionEnded(withResume: withResume)
        await self.drainMainQueue()
    }

    private func assertMeditationNotStarted(file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(self.mockPlayerService.transitionFromSilentToPlaybackCallCount, 0, file: file, line: line)
        XCTAssertEqual(self.mockPlayerService.playCallCount, 0, file: file, line: line)
    }

    private func drainMainQueue() async {
        let drained = self.expectation(description: "main queue drained")
        DispatchQueue.main.async {
            drained.fulfill()
        }
        await fulfillment(of: [drained], timeout: 1.0)
    }
}
