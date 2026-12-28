//
//  GuidedMeditationPlayerViewModelTests+Waveform.swift
//  Still Moment
//
//  Waveform loading, scrub intents, window mapping and the resting-line state (shared-109).
//

import Combine
import XCTest
@testable import StillMoment

@MainActor
extension GuidedMeditationPlayerViewModelTests {
    // MARK: - Waveform Loading (AK-1, AK-8)

    func testWaveformInitiallyNil() {
        XCTAssertNil(self.sut.waveform)
        XCTAssertFalse(self.sut.waveformLoadFailed)
    }

    func testWaveformLoadsSuccessfully() async {
        // Given a provider with a known waveform
        let known = MeditationWaveform(samples: [Float](repeating: 0.7, count: MeditationWaveform.sampleCount))
        self.mockWaveformProvider.fixedWaveform = known

        // When loading the waveform
        await self.sut.loadWaveform()

        // Then it is published and no failure is flagged
        XCTAssertEqual(self.sut.waveform, known)
        XCTAssertFalse(self.sut.waveformLoadFailed)
    }

    func testWaveformLoadFailureFallsBack() async {
        // Given generation fails (e.g. exotic format)
        self.mockWaveformProvider.waveformShouldThrow = true

        // When loading the waveform
        await self.sut.loadWaveform()

        // Then no waveform is set and the fallback flag is raised — player stays functional
        XCTAssertNil(self.sut.waveform)
        XCTAssertTrue(self.sut.waveformLoadFailed)
    }

    // MARK: - Waveform at the first frame (ios-071)

    func testOpening_meditationOpenedBefore_showsItsWaveformImmediately() {
        // Given a meditation whose waveform an earlier opening left behind
        let known = MeditationWaveform(samples: [Float](repeating: 0.7, count: MeditationWaveform.sampleCount))
        self.mockWaveformProvider.cachedWaveform = known

        // When the player opens — before anything asynchronous had a chance to run
        self.sut.showCachedWaveform()

        // Then the waveform is there for the first frame
        XCTAssertEqual(self.sut.waveform, known)
        XCTAssertFalse(self.sut.waveformLoadFailed)
    }

    func testOpening_meditationOpenedBefore_doesNotFetchTheWaveformASecondTime() async {
        // Given the waveform is already shown from the earlier opening
        self.mockWaveformProvider.cachedWaveform = MeditationWaveform(
            samples: [Float](repeating: 0.7, count: MeditationWaveform.sampleCount)
        )
        self.sut.showCachedWaveform()

        // When the regular loading runs afterwards
        await self.sut.loadWaveform()

        // Then nothing is requested again
        XCTAssertEqual(self.mockWaveformProvider.waveformCallCount, 0)
    }

    func testOpening_meditationNeverOpened_showsTheBaselineUntilTheWaveformIsReady() async {
        // Given a meditation without a waveform yet
        let generated = MeditationWaveform(samples: [Float](repeating: 0.4, count: MeditationWaveform.sampleCount))
        self.mockWaveformProvider.fixedWaveform = generated

        // When the player opens
        self.sut.showCachedWaveform()

        // Then there is no waveform yet (the view shows the baseline) ...
        XCTAssertNil(self.sut.waveform)
        XCTAssertFalse(self.sut.waveformLoadFailed)

        // ... and it arrives once generated
        await self.sut.loadWaveform()
        XCTAssertEqual(self.sut.waveform, generated)
    }

    // MARK: - Scrub: grab pauses, release resumes (AK-2)

    func testBeginScrubPausesPlayback() async {
        // Given playback is running
        await self.sut.loadAudio()
        self.sut.playbackState = .playing

        // When grabbing the wave
        self.sut.beginScrub()

        // Then the drag starts and playback is paused
        XCTAssertTrue(self.sut.isDragging)
        XCTAssertTrue(self.mockPlayerService.pauseCalled)
    }

    func testEndScrubResumesWhenWasPlaying() async {
        // Given a drag that began while playing
        await self.sut.loadAudio()
        self.sut.playbackState = .playing
        self.sut.beginScrub()
        self.sut.scrub(to: 150)
        self.mockPlayerService.playCalled = false // isolate the resume call

        // When releasing inside the track
        self.sut.endScrub()

        // Then playback resumes from the new position
        XCTAssertFalse(self.sut.isDragging)
        XCTAssertEqual(self.mockPlayerService.seekTime, 150)
        XCTAssertTrue(self.mockPlayerService.playCalled)
    }

    func testEndScrubStaysPausedWhenWasPaused() async {
        // Given a drag that began while paused
        await self.sut.loadAudio()
        self.sut.playbackState = .paused
        self.sut.beginScrub()
        self.sut.scrub(to: 150)
        self.mockPlayerService.playCalled = false

        // When releasing
        self.sut.endScrub()

        // Then only the position changed — playback stays paused
        XCTAssertEqual(self.mockPlayerService.seekTime, 150)
        XCTAssertFalse(self.mockPlayerService.playCalled)
    }

    // MARK: - Scrub direction + anchoring (AK-3)

    func testBeginScrubAnchorsAtCurrentPosition() async {
        // Given the audio sits at 100s
        await self.sut.loadAudio()
        self.sut.currentTime = 100

        // When grabbing
        self.sut.beginScrub()

        // Then the drag is anchored at the current position
        XCTAssertEqual(self.sut.dragStartTime, 100, accuracy: 0.001)
        XCTAssertEqual(self.sut.dragPosition, 100, accuracy: 0.001)
    }

    func testScrubUpdatesDragPosition() async {
        await self.sut.loadAudio()
        self.sut.beginScrub()

        self.sut.scrub(to: 222)

        XCTAssertEqual(self.sut.dragPosition, 222, accuracy: 0.001)
    }

    // MARK: - Window center follows drag (display time)

    func testDisplayTimeFollowsDragWhileDragging() async {
        await self.sut.loadAudio()
        self.sut.currentTime = 100
        self.sut.beginScrub()
        self.sut.scrub(to: 150)

        XCTAssertEqual(self.sut.displayTime, 150, accuracy: 0.001)
    }

    func testDisplayTimeIsCurrentTimeWhenNotDragging() async {
        await self.sut.loadAudio()
        self.sut.currentTime = 100

        XCTAssertEqual(self.sut.displayTime, 100, accuracy: 0.001)
    }

    // MARK: - Trim window mapping (AK-6)

    func testScrubBoundsUntrimmed() {
        // The default test meditation has no trim → whole file
        XCTAssertEqual(self.sut.scrubBounds.lowerBound, 0, accuracy: 0.001)
        XCTAssertEqual(self.sut.scrubBounds.upperBound, 600, accuracy: 0.001)
    }

    func testScrubBoundsRespectTrim() {
        let vm = self.makeTrimmedViewModel()
        XCTAssertEqual(vm.scrubBounds.lowerBound, 120, accuracy: 0.001)
        XCTAssertEqual(vm.scrubBounds.upperBound, 1200, accuracy: 0.001)
    }

    func testScrubClampsToTrimStart() {
        let vm = self.makeTrimmedViewModel()
        vm.beginScrub()
        vm.scrub(to: 60) // before trim start
        XCTAssertEqual(vm.dragPosition, 120, accuracy: 0.001)
    }

    func testScrubClampsToTrimEnd() {
        let vm = self.makeTrimmedViewModel()
        vm.beginScrub()
        vm.scrub(to: 2000) // past trim end
        XCTAssertEqual(vm.dragPosition, 1200, accuracy: 0.001)
    }

    // MARK: - Progress line: played share of the playable range (ios-068)

    func testProgressLineShowsPlayedShareOfThePlayableRange() {
        // Given a playable range from 2:00 to 20:00
        let vm = self.makeTrimmedViewModel()

        // When playback stands at the start, in the middle and at the end of the range
        // Then the pearl stands on the left, in the middle and on the right
        for (time, share) in [(120.0, 0.0), (660.0, 0.5), (1200.0, 1.0)] {
            vm.currentTime = time
            XCTAssertEqual(vm.displayProgress, share, accuracy: 0.001)
        }
    }

    func testProgressLineFollowsTheWaveformWhileDragging() {
        // Given playback in the middle of the range
        let vm = self.makeTrimmedViewModel()
        vm.currentTime = 660

        // When the user drags the waveform to three quarters
        vm.beginScrub()
        vm.scrub(to: 930)

        // Then the pearl follows before the finger is lifted
        XCTAssertEqual(vm.displayProgress, 0.75, accuracy: 0.001)
    }

    // MARK: - Progress line: absolute seek

    func testSeekToFractionMapsToPosition() async {
        await self.sut.loadAudio() // untrimmed, 600s
        self.sut.seek(toFraction: 0.5)
        XCTAssertEqual(self.mockPlayerService.seekTime, 300)
    }

    func testSeekToFractionRespectsTrim() {
        let vm = self.makeTrimmedViewModel() // [120, 1200], 1080s playable
        vm.seek(toFraction: 0.5)
        XCTAssertEqual(self.mockPlayerService.seekTime, 660) // 120 + 540
    }

    func testSeekToFractionClampsAboveOne() {
        let vm = self.makeTrimmedViewModel()
        vm.seek(toFraction: 1.5)
        XCTAssertEqual(self.mockPlayerService.seekTime, 1200)
    }

    func testSeekToFractionClampsBelowZero() {
        let vm = self.makeTrimmedViewModel()
        vm.seek(toFraction: -0.5)
        XCTAssertEqual(self.mockPlayerService.seekTime, 120)
    }

    func testFarRightOfTheLineIsExactlyTheEndOfTheRange() {
        // Given: start + (end - start) is a hair below the end for these numbers
        let vm = self.makeTrimmedViewModel(trimStart: 0.54, trimEnd: 11.1)

        vm.seek(toFraction: 1)

        XCTAssertEqual(self.mockPlayerService.seekTime, 11.1)
    }

    // MARK: - Progress line: dragging the pearl (ios-068)

    func testDraggingThePearlShowsThePositionAndSeeksOnlyOnRelease() {
        // Given a playable range from 2:00 to 20:00, standing at its start
        let vm = self.makeTrimmedViewModel()
        vm.currentTime = 120
        self.mockPlayerService.seekTime = nil

        // When the pearl is dragged to the middle and on to three quarters
        vm.scrub(toFraction: 0.5)
        XCTAssertEqual(vm.formattedPosition, "9:00")
        vm.scrub(toFraction: 0.75)

        // Then the exact position is shown, but the audio has not moved yet
        XCTAssertTrue(vm.isDragging)
        XCTAssertEqual(vm.formattedPosition, "13:30")
        XCTAssertEqual(vm.displayProgress, 0.75, accuracy: 0.001)
        XCTAssertNil(self.mockPlayerService.seekTime)

        // And releasing it jumps there
        vm.endScrub()
        XCTAssertEqual(self.mockPlayerService.seekTime, 930)
        XCTAssertFalse(vm.isDragging)
    }

    func testDraggingThePearlStopsAtTheEndsOfThePlayableRange() {
        let vm = self.makeTrimmedViewModel()

        vm.scrub(toFraction: -0.2)
        XCTAssertEqual(vm.formattedPosition, "0:00")
        vm.scrub(toFraction: 1.2)
        XCTAssertEqual(vm.formattedPosition, "18:00")
    }

    func testInterruptedDragReturnsToTheOldPositionAndPlaysOn() async {
        // Given playback at 1:40
        await self.sut.loadAudio()
        self.sut.currentTime = 100
        self.sut.playbackState = .playing
        self.mockPlayerService.seekTime = nil
        self.sut.scrub(toFraction: 0.5)
        self.mockPlayerService.playCalled = false

        // When the system takes the touch away
        self.sut.cancelScrub()

        // Then nothing has been moved and the meditation goes on
        XCTAssertFalse(self.sut.isDragging)
        XCTAssertEqual(self.sut.displayTime, 100)
        XCTAssertNil(self.mockPlayerService.seekTime)
        XCTAssertTrue(self.mockPlayerService.playCalled)
    }

    // MARK: - Interrupted wave drag (ios-068)

    func testInterruptedWaveDragPlaysOnAndTheDisplayRunsAgain() async {
        // Given playback at 1:40 and a wave dragged to 5:00
        await self.sut.loadAudio()
        try? self.mockPlayerService.play()
        self.mockPlayerService.currentTime.send(100)
        await self.drainMainQueue()
        self.sut.beginScrub()
        self.sut.scrub(to: 300)
        await self.drainMainQueue()
        XCTAssertEqual(self.sut.playbackState, .paused)

        // When the system takes the touch away and the audio goes on
        self.sut.cancelScrub()
        self.mockPlayerService.currentTime.send(101)
        await self.drainMainQueue()

        // Then the meditation plays on where it was, and the display follows it
        XCTAssertNil(self.mockPlayerService.seekTime)
        XCTAssertEqual(self.sut.playbackState, .playing)
        XCTAssertEqual(self.sut.displayTime, 101)
        XCTAssertEqual(self.sut.remainingLineState, .remaining(.minutes(8)))
    }

    func testInterruptedWaveDragStaysPausedWhenItWasPaused() async {
        // Given paused at 1:40
        await self.sut.loadAudio()
        self.mockPlayerService.currentTime.send(100)
        await self.drainMainQueue()
        self.sut.beginScrub()
        self.sut.scrub(to: 300)

        // When
        self.sut.cancelScrub()
        await self.drainMainQueue()

        // Then
        XCTAssertEqual(self.sut.playbackState, .paused)
        XCTAssertEqual(self.sut.displayTime, 100)
        XCTAssertFalse(self.mockPlayerService.playCalled)
    }

    // MARK: - Reaching the end by hand (ios-068)

    func testDraggingToTheTrimmedEndWhilePlayingCompletesTheMeditation() async {
        // Given a running meditation whose playable range ends before the file does
        let vm = await self.makeRunningTrimmedViewModel()

        // When the pearl is dragged to the far right and released
        vm.scrub(toFraction: 1)
        await self.drainMainQueue()
        XCTAssertNil(vm.completionEvent, "Not before the finger lifts")
        vm.endScrub()
        await self.drainMainQueue()

        // Then the completion screen appears, as at the natural end
        XCTAssertNotNil(vm.completionEvent)
        XCTAssertEqual(vm.playbackState, .finished)
    }

    func testDraggingTheWaveToTheTrimmedEndWhilePlayingCompletesTheMeditation() async {
        let vm = await self.makeRunningTrimmedViewModel()

        vm.beginScrub()
        vm.scrub(to: 1300)
        await self.drainMainQueue()
        vm.endScrub()
        await self.drainMainQueue()

        XCTAssertNotNil(vm.completionEvent)
    }

    func testTappingTheEndOfTheLineWhilePlayingCompletesTheMeditation() async {
        let vm = await self.makeRunningTrimmedViewModel()

        vm.seek(toFraction: 1)
        await self.drainMainQueue()

        XCTAssertNotNil(vm.completionEvent)
    }

    func testReachingTheEndWhilePausedStaysPausedUntilPlay() async {
        // Given a paused meditation
        let vm = await self.makeRunningTrimmedViewModel()
        vm.togglePlayPause()
        await self.drainMainQueue()

        // When dragging to the end
        vm.scrub(toFraction: 1)
        vm.endScrub()
        await self.drainMainQueue()

        // Then it stays paused there
        XCTAssertEqual(vm.playbackState, .paused)
        XCTAssertEqual(vm.displayProgress, 1, accuracy: 0.001)
        XCTAssertNil(vm.completionEvent)

        // And Play completes it
        vm.togglePlayPause()
        await self.drainMainQueue()
        XCTAssertNotNil(vm.completionEvent)
    }

    // MARK: - Live position + total (AK-4 drag readout)

    func testFormattedEffectiveDurationUntrimmed() {
        XCTAssertEqual(self.sut.formattedEffectiveDuration, "10:00")
    }

    func testFormattedEffectiveDurationRespectsTrim() {
        let vm = self.makeTrimmedViewModel() // 1200 - 120 = 1080s = 18:00
        XCTAssertEqual(vm.formattedEffectiveDuration, "18:00")
    }

    func testFormattedPositionRelativeToTrim() {
        let vm = self.makeTrimmedViewModel()
        vm.beginScrub()
        vm.scrub(to: 240) // 240 - 120 = 120s = 2:00 into the trimmed range
        XCTAssertEqual(vm.formattedPosition, "2:00")
    }

    // MARK: - A jump counts at once (ios-068)

    func testReleasingTheWaveNeverShowsTheOldPosition() async {
        // Given: dragged from the start to 5:00
        await self.sut.loadAudio()
        self.sut.beginScrub()
        self.sut.scrub(to: 300)
        var shown: [TimeInterval] = []
        let watcher = self.sut.objectWillChange.sink { [weak self] in
            // The value is set right after the announcement
            DispatchQueue.main.async { shown.append(self?.sut.displayTime ?? 0) }
        }
        defer { watcher.cancel() }

        // When
        self.sut.endScrub()

        // Then: right after the release, and while the rest of the updates arrive
        XCTAssertEqual(self.sut.displayTime, 300)
        try? await Task.sleep(nanoseconds: 100_000_000)
        XCTAssertEqual(Set(shown), [300])
    }

    func testTwoQuickSkipsForwardAreTwoSteps() async {
        await self.sut.loadAudio()

        self.sut.skipForward(by: 10)
        self.sut.skipForward(by: 10)

        XCTAssertEqual(self.mockPlayerService.seekTime, 20)
    }

    // MARK: - Resting line state (AK-4)

    func testRemainingLineWhilePlaying() async {
        await self.sut.loadAudio()
        self.sut.currentTime = 100
        self.sut.playbackState = .playing

        // 600 - 100 = 500s = 8:20
        XCTAssertEqual(self.sut.remainingLineState, .remaining(.minutes(8)))
    }

    func testRemainingLineStaysWhenPaused() {
        // Given a playable range up to 20:00, standing at 7:30
        let vm = self.makeTrimmedViewModel()
        vm.currentTime = 450
        vm.playbackState = .playing
        XCTAssertEqual(vm.remainingLineState, .remaining(.minutes(12)))

        // When pausing
        vm.playbackState = .paused

        // Then the remaining time stays, counted to the end of the range
        XCTAssertEqual(vm.remainingLineState, .remaining(.minutes(12)))
    }

    func testRemainingLineSaysFinishedWhenPausedAtTheEnd() {
        let vm = self.makeTrimmedViewModel()
        vm.playbackState = .paused

        // Half a second is still something to hear
        vm.currentTime = 1199.5
        XCTAssertEqual(vm.remainingLineState, .remaining(.seconds(1)))

        // At the end, up to the rounding of the player, nothing is left
        for time in [1200, 1199.999] {
            vm.currentTime = time
            XCTAssertEqual(vm.remainingLineState, .finished)
        }
    }

    func testRemainingLineWhenFinished() async {
        await self.sut.loadAudio()
        self.sut.playbackState = .finished

        XCTAssertEqual(self.sut.remainingLineState, .finished)
    }

    // MARK: - Helpers

    private func drainMainQueue() async {
        await withCheckedContinuation { continuation in
            DispatchQueue.main.async { continuation.resume() }
        }
    }

    private func makeRunningTrimmedViewModel() async -> GuidedMeditationPlayerViewModel {
        let vm = self.makeTrimmedViewModel()
        await vm.loadAudio()
        vm.startPlayback()
        await self.drainMainQueue()
        return vm
    }

    /// A player VM over a meditation trimmed to [120, 1200] (18:00 playable of a 22:00 file).
    private func makeTrimmedViewModel(
        trimStart: TimeInterval = 120,
        trimEnd: TimeInterval = 1200
    ) -> GuidedMeditationPlayerViewModel {
        let trimmed = GuidedMeditation(
            localFilePath: "trimmed.mp3",
            fileName: "trimmed.mp3",
            duration: 1320,
            teacher: "Test Teacher",
            name: "Trimmed Meditation",
            trimStart: trimStart,
            trimEnd: trimEnd
        )
        return GuidedMeditationPlayerViewModel(
            meditation: trimmed,
            playerService: self.mockPlayerService,
            meditationService: self.mockMeditationService,
            waveformProvider: self.mockWaveformProvider,
            clock: MockClock(),
            gongPlayer: MockMeditationGongPlayer(),
            praxisRepository: MockPraxisRepository()
        )
    }
}
