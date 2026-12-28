//
//  PlayerViewModelStartOrderTests+Failure.swift
//  Still Moment
//
//  ViewModel tests - loading fails, a call comes in or the player closes while the audio loads (ios-071)
//

import XCTest
@testable import StillMoment

extension PlayerViewModelStartOrderTests {
    // MARK: - Loading fails (AK-6)

    func testLoadingFails_duringPreparation_showsErrorAndMeditationNeverStarts() async {
        // Given: 15 s preparation, 3 s have passed
        self.sut = self.createViewModel(preparationTimeSeconds: 15)
        self.sut.startPlayback()
        let loading = await self.beginLoading()
        self.mockClock.advance(ticks: 3)

        // When
        self.mockPlayerService.failLoading()
        await loading.value

        // Then: the message shows, the preparation and the silent audio have ended
        XCTAssertNotNil(self.sut.errorMessage)
        XCTAssertFalse(self.sut.isPreparing)
        XCTAssertFalse(self.sut.isZenMode)
        XCTAssertTrue(self.mockPlayerService.silentBackgroundAudioStopped)
        XCTAssertTrue(self.mockPlayerService.stopCalled)

        // When: the rest of the preparation time passes
        self.mockClock.advance(ticks: 15)

        // Then
        self.assertMeditationNotStarted()
    }

    func testLoadingFails_duringStartGong_gongStopsAndLateCompletionStartsNothing() async {
        // Given
        self.sut = self.createViewModel(startGongEnabled: true)
        self.sut.startPlayback()
        let loading = await self.beginLoading()

        // When
        self.mockPlayerService.failLoading()
        await loading.value

        // Then
        XCTAssertTrue(self.mockGongPlayer.stopCalled)
        XCTAssertNotNil(self.sut.errorMessage)
        XCTAssertEqual(self.sut.phase, .playing)

        // When: the gong had already reported its end
        self.mockGongPlayer.deliverLateCompletion()
        self.mockClock.tick()

        // Then
        self.assertMeditationNotStarted()
    }

    func testLoadingFails_afterPreRollEnded_showsErrorAndMeditationDoesNotStart() async {
        // Given: the preparation is over, the start waits for the file
        self.sut = self.createViewModel(preparationTimeSeconds: 5)
        self.sut.startPlayback()
        let loading = await self.beginLoading()
        self.mockClock.advance(ticks: 5)

        // When
        self.mockPlayerService.failLoading()
        await loading.value

        // Then
        XCTAssertNotNil(self.sut.errorMessage)
        XCTAssertEqual(self.sut.phase, .playing)
        XCTAssertTrue(self.mockPlayerService.silentBackgroundAudioStopped)
        self.assertMeditationNotStarted()
    }

    func testAudioFileMissing_preparationThatBeganEndsWithFileNotFound() async {
        // Given: the file of the meditation is gone
        self.mockMeditationService.mockFileExists = false
        self.sut = self.createViewModel(preparationTimeSeconds: 15)
        self.sut.startPlayback()

        // When
        await self.sut.loadAudio()

        // Then
        XCTAssertEqual(self.sut.errorMessage, NSLocalizedString("error.audioFileNotFound", comment: ""))
        XCTAssertFalse(self.sut.isPreparing)
        XCTAssertTrue(self.mockPlayerService.silentBackgroundAudioStopped)
    }

    func testTapOnPlay_afterLoadingFailed_showsErrorAgainWithoutPreRoll() async {
        // Given: loading failed and the message was confirmed
        self.sut = self.createViewModel(preparationTimeSeconds: 15)
        self.sut.startPlayback()
        let loading = await self.beginLoading()
        self.mockPlayerService.failLoading()
        await loading.value
        self.sut.errorMessage = nil
        self.mockPlayerService.silentBackgroundAudioStarted = false

        // When
        self.sut.togglePlayPause()

        // Then: the message again — no preparation, no silent audio
        XCTAssertEqual(self.sut.errorMessage, NSLocalizedString("error.audioLoadFailed", comment: ""))
        XCTAssertFalse(self.sut.isPreparing)
        XCTAssertFalse(self.mockPlayerService.silentBackgroundAudioStarted)
        self.assertMeditationNotStarted()
    }

    // MARK: - An interruption while the file loads (AK-7)

    func testInterruption_midCountdownWhileLoading_preparationStartsOverAndMeditationStartsOnce() async {
        // Given: 2 of 5 seconds have passed, the file still loads, a phone call comes in
        self.sut = self.createViewModel(preparationTimeSeconds: 5)
        self.sut.startPlayback()
        let loading = await self.beginLoading()
        self.mockClock.advance(ticks: 2)
        self.mockPlayerService.simulateInterruption()
        await self.drainMainQueue()
        XCTAssertFalse(self.sut.isPreparing)

        // When: the file is loaded during the call, and the old countdown would have ended
        self.mockPlayerService.finishLoading()
        await loading.value
        self.mockClock.advance(ticks: 3)

        // Then
        self.assertMeditationNotStarted()

        // When: the call ends
        self.mockPlayerService.simulateInterruptionEnded(withResume: true)
        await self.drainMainQueue()

        // Then: the preparation starts over with the full time and leads to exactly one start
        XCTAssertEqual(self.sut.remainingCountdownSeconds, 5)
        self.mockClock.advance(ticks: 4)
        self.assertMeditationNotStarted()
        self.mockClock.tick()
        XCTAssertEqual(self.mockPlayerService.transitionFromSilentToPlaybackCallCount, 1)
    }

    func testInterruption_whileStartWaitsForAudio_meditationStartsOnceAfterTheCall() async {
        // Given: the preparation is over and waits for the file, a phone call comes in
        self.sut = self.createViewModel(preparationTimeSeconds: 5)
        self.sut.startPlayback()
        let loading = await self.beginLoading()
        self.mockClock.advance(ticks: 5)
        self.mockPlayerService.simulateInterruption()
        await self.drainMainQueue()

        // When: the file is loaded during the call
        self.mockPlayerService.finishLoading()
        await loading.value

        // Then
        self.assertMeditationNotStarted()

        // When: the call ends and the preparation runs again
        self.mockPlayerService.simulateInterruptionEnded(withResume: true)
        await self.drainMainQueue()
        XCTAssertEqual(self.sut.remainingCountdownSeconds, 5)
        self.mockClock.advance(ticks: 5)

        // Then
        XCTAssertEqual(self.mockPlayerService.transitionFromSilentToPlaybackCallCount, 1)
    }

    func testInterruption_withoutPreRollWhileLoading_meditationStartsOnceAfterTheCall() async {
        // Given: no pre-roll, a phone call comes in while the file still loads
        self.sut = self.createViewModel()
        self.sut.startPlayback()
        let loading = await self.beginLoading()
        self.mockPlayerService.simulateInterruption()
        await self.drainMainQueue()

        // When
        self.mockPlayerService.finishLoading()
        await loading.value

        // Then
        self.assertMeditationNotStarted()

        // When
        self.mockPlayerService.simulateInterruptionEnded(withResume: true)
        await self.drainMainQueue()

        // Then
        XCTAssertEqual(self.mockPlayerService.playCallCount, 1)
    }

    // MARK: - The player closes while the file loads (AK-8)

    func testOpening_withPreparationTime_silentAudioRunsBeforeThePreparationCounts() {
        // Given
        self.sut = self.createViewModel(preparationTimeSeconds: 15)
        self.mockPlayerService.onSilentBackgroundAudioStart = { [weak self] in
            XCTAssertEqual(self?.sut.isPreparing, false, "Counts before the app keeps itself alive")
            XCTAssertEqual(self?.mockClock.scheduleCalled, false)
        }

        // When
        self.sut.startPlayback()

        // Then: the app keeps itself alive before anything counts
        XCTAssertTrue(self.mockPlayerService.silentBackgroundAudioStarted)
        XCTAssertTrue(self.sut.isPreparing)
    }

    func testClosing_whileAudioStillLoads_nothingHappensWhenLoadingComesBack() async {
        // Given
        self.sut = self.createViewModel(preparationTimeSeconds: 5)
        self.sut.startPlayback()
        let loading = await self.beginLoading(lockScreenCover: self.someCover())

        // When: the player closes, then loading comes back
        self.sut.cleanup()
        self.mockPlayerService.finishLoading()
        await loading.value
        self.mockClock.advance(ticks: 5)

        // Then: no further silent audio, no meditation, no cover, no end gong, no error
        XCTAssertEqual(self.mockPlayerService.silentBackgroundAudioStartCount, 1)
        XCTAssertNil(self.mockPlayerService.lockScreenCover)
        XCTAssertFalse(self.mockPlayerService.configureEndGongCalled)
        XCTAssertNil(self.sut.errorMessage)
        self.assertMeditationNotStarted()
    }

    func testClosing_whileAudioStillLoads_failedLoadingShowsNoError() async {
        // Given
        self.sut = self.createViewModel()
        self.sut.startPlayback()
        let loading = await self.beginLoading()

        // When
        self.sut.cleanup()
        self.mockPlayerService.failLoading()
        await loading.value

        // Then
        XCTAssertNil(self.sut.errorMessage)
    }

    // MARK: - Closed is final

    func testStartPlayback_afterPlayerClosed_startsNoPreRoll() {
        // Given: the player was closed, e.g. by switching tabs after a failed load
        self.sut = self.createViewModel(preparationTimeSeconds: 15)
        self.sut.cleanup()

        // When: it appears again
        self.sut.startPlayback()

        // Then: no silent audio, no countdown
        XCTAssertEqual(self.mockPlayerService.silentBackgroundAudioStartCount, 0)
        XCTAssertFalse(self.sut.isPreparing)
        XCTAssertFalse(self.mockClock.scheduleCalled)
    }

    func testLoadAudio_afterPlayerClosed_loadsNothing() async {
        // Given
        self.mockPlayerService.holdsLoading = false
        self.sut = self.createViewModel()
        self.sut.cleanup()

        // When
        await self.sut.loadAudio()

        // Then
        XCTAssertNil(self.mockPlayerService.loadedURL)
        XCTAssertNil(self.sut.errorMessage)
    }

    func testTapOnPlay_afterPlayerClosed_doesNothing() async {
        // Given: a playing meditation was closed
        self.mockPlayerService.holdsLoading = false
        self.sut = self.createViewModel()
        await self.sut.loadAudio()
        self.sut.startPlayback()
        self.sut.cleanup()
        let playsBefore = self.mockPlayerService.playCallCount

        // When
        self.sut.togglePlayPause()

        // Then
        XCTAssertEqual(self.mockPlayerService.playCallCount, playsBefore)
        XCTAssertFalse(self.mockPlayerService.pauseCalled)
    }

    // MARK: - Leaving the player (X, incoming file)

    func testLeaving_duringPreparation_lastSecondStartsNoMeditation() async {
        // Given: the file is loaded, 4 of 5 seconds have passed
        self.mockPlayerService.holdsLoading = false
        self.sut = self.createViewModel(preparationTimeSeconds: 5)
        await self.sut.loadAudio()
        self.sut.startPlayback()
        self.mockClock.advance(ticks: 4)

        // When: the user leaves, and the last second passes while the player still slides away
        self.sut.close()
        self.mockClock.tick()

        // Then
        XCTAssertTrue(self.mockPlayerService.stopCalled)
        XCTAssertTrue(self.mockPlayerService.cleanupCalled)
        self.assertMeditationNotStarted()
    }

    func testLeaving_whileStartWaitsForAudio_loadedAudioStartsNoMeditation() async {
        // Given: no pre-roll, the file still loads
        self.sut = self.createViewModel()
        self.sut.startPlayback()
        let loading = await self.beginLoading()

        // When
        self.sut.close()
        self.mockPlayerService.finishLoading()
        await loading.value

        // Then
        self.assertMeditationNotStarted()
    }

    func testLeaving_thenDisappearing_closesOnlyOnce() {
        // Given
        self.sut = self.createViewModel()
        self.sut.close()

        // When: the view disappears after that
        self.sut.cleanup()

        // Then
        XCTAssertEqual(self.mockPlayerService.cleanupCallCount, 1)
    }

    // MARK: - Trimmed beginning: the position never shows the cut-off part

    func testOpening_withTrimmedBeginning_showsTheBeginningOfThePlayableRangeWhileLoading() async {
        // Given: the first 30 of 600 seconds are cut off, no pre-roll
        self.sut = self.createViewModel(trimStart: 30)

        // When: the player opens and the file still loads
        self.sut.startPlayback()
        let loading = await self.beginLoading()

        // Then: position at the beginning of the playable range, the full playable time remains
        XCTAssertEqual(self.sut.currentTime, 30)
        XCTAssertEqual(self.sut.progress, 0)
        XCTAssertEqual(self.sut.remainingLineState, .remaining(.minutes(9)))

        // When: the service reports position 0 while it lets go of an earlier file
        self.mockPlayerService.currentTime.send(0)
        await self.drainMainQueue()

        // Then
        XCTAssertEqual(self.sut.currentTime, 30)

        self.mockPlayerService.finishLoading()
        await loading.value
    }

    // MARK: - The cover is there when the meditation begins (AK-9)

    func testAudioLoadedDuringPreparation_coverIsSetBeforeTheMeditationBegins() async {
        // Given
        self.sut = self.createViewModel(preparationTimeSeconds: 5)
        self.sut.startPlayback()
        let loading = await self.beginLoading(lockScreenCover: self.someCover())

        // When
        self.mockPlayerService.finishLoading()
        await loading.value
        self.mockClock.advance(ticks: 5)

        // Then: set after loading and before playback
        XCTAssertEqual(self.mockPlayerService.lockScreenCover, self.someCover())
        XCTAssertEqual(self.mockPlayerService.stateWhenCoverWasSet, .paused)
        XCTAssertTrue(self.sut.isPlaying)
    }

    func testAudioLoaded_afterPreRollEnded_coverAndEndGongAreSetBeforeTheMeditationBegins() async {
        // Given: the preparation is over, the start waits for the file
        self.sut = self.createViewModel(preparationTimeSeconds: 5)
        self.sut.startPlayback()
        let loading = await self.beginLoading(lockScreenCover: self.someCover())
        self.mockClock.advance(ticks: 5)

        // When
        self.mockPlayerService.finishLoading()
        await loading.value

        // Then: first the cover, then the begin
        XCTAssertTrue(self.sut.isPlaying)
        XCTAssertEqual(self.mockPlayerService.lockScreenCover, self.someCover())
        XCTAssertEqual(self.mockPlayerService.stateWhenCoverWasSet, .paused)
    }
}
