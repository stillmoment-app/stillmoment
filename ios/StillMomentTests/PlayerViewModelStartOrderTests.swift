//
//  PlayerViewModelStartOrderTests.swift
//  Still Moment
//
//  ViewModel tests - the player shows its first phase at once and loads the audio meanwhile (ios-071)
//

import XCTest
@testable import StillMoment

@MainActor
final class PlayerViewModelStartOrderTests: XCTestCase {
    // swiftlint:disable implicitly_unwrapped_optional
    var sut: GuidedMeditationPlayerViewModel!
    var mockPlayerService: MockAudioPlayerService!
    var mockMeditationService: MockGuidedMeditationService!
    var mockClock: MockClock!
    var mockGongPlayer: MockMeditationGongPlayer!
    // swiftlint:enable implicitly_unwrapped_optional

    override func setUp() {
        super.setUp()
        self.mockPlayerService = MockAudioPlayerService()
        self.mockPlayerService.holdsLoading = true
        self.mockMeditationService = MockGuidedMeditationService()
        self.mockClock = MockClock()
        self.mockGongPlayer = MockMeditationGongPlayer()
    }

    override func tearDown() {
        // A load still held would never return
        self.mockPlayerService.finishLoading()
        self.sut?.cleanup()
        self.sut = nil
        self.mockPlayerService = nil
        self.mockMeditationService = nil
        self.mockClock = nil
        self.mockGongPlayer = nil
        super.tearDown()
    }

    // MARK: - Preparation time: the ring counts from the first moment (AK-1)

    func testOpening_withPreparationTime_showsFullCountdownBeforeAudioIsLoaded() {
        // Given
        self.sut = self.createViewModel(preparationTimeSeconds: 15)

        // When: the player opens — nothing is loaded yet
        self.sut.startPlayback()

        // Then: the preparation runs and shows the full time
        XCTAssertEqual(self.sut.phase, .preRoll)
        XCTAssertTrue(self.sut.isPreparing)
        XCTAssertEqual(self.sut.remainingCountdownSeconds, 15)
        XCTAssertTrue(self.mockPlayerService.silentBackgroundAudioStarted)
        XCTAssertTrue(self.mockClock.scheduleCalled)
    }

    // MARK: - Loading takes long (AK-2)

    func testSlowLoading_preparationKeepsCountingAndNoMeditationAudioPlays() async {
        // Given: 15 s preparation, the file takes its time
        self.sut = self.createViewModel(preparationTimeSeconds: 15)
        self.sut.startPlayback()
        let loading = await self.beginLoading()

        // When: 2 seconds pass
        self.mockClock.advance(ticks: 2)

        // Then
        XCTAssertEqual(self.sut.remainingCountdownSeconds, 13)
        XCTAssertTrue(self.sut.isPreparing)
        self.assertMeditationNotStarted()

        self.mockPlayerService.finishLoading()
        await loading.value
    }

    func testAudioLoadedDuringPreparation_preparationRunsOnAndMeditationStartsOnceAtItsEnd() async {
        // Given
        self.sut = self.createViewModel(preparationTimeSeconds: 15)
        self.sut.startPlayback()
        let loading = await self.beginLoading()
        self.mockClock.advance(ticks: 2)

        // When: the file is loaded
        self.mockPlayerService.finishLoading()
        await loading.value

        // Then: the preparation is untouched and the silent audio still runs
        XCTAssertEqual(self.sut.remainingCountdownSeconds, 13)
        XCTAssertFalse(self.mockPlayerService.silentBackgroundAudioStopped)
        self.assertMeditationNotStarted()

        // When: the remaining 13 seconds pass
        self.mockClock.advance(ticks: 13)

        // Then
        XCTAssertEqual(self.mockPlayerService.transitionFromSilentToPlaybackCallCount, 1)
        XCTAssertEqual(self.sut.phase, .playing)
        XCTAssertTrue(self.sut.isPlaying)
    }

    func testPreparationEnds_whileAudioStillLoads_emptyRingStaysAndNothingPlays() async {
        // Given: 5 s preparation, loading hangs
        self.sut = self.createViewModel(preparationTimeSeconds: 5)
        self.sut.startPlayback()
        let loading = await self.beginLoading()

        // When
        self.mockClock.advance(ticks: 5)

        // Then: calm ring without a number, no play button, the app stays alive, no error
        XCTAssertEqual(self.sut.phase, .preRoll)
        XCTAssertFalse(self.sut.isPreparing)
        XCTAssertTrue(self.sut.isZenMode)
        XCTAssertFalse(self.mockPlayerService.silentBackgroundAudioStopped)
        XCTAssertNil(self.sut.errorMessage)
        self.assertMeditationNotStarted()

        self.mockPlayerService.finishLoading()
        await loading.value
    }

    func testAudioLoaded_afterPreparationEnded_meditationStartsOnceWithoutGap() async {
        // Given: the preparation is over, the start waits for the file
        self.sut = self.createViewModel(preparationTimeSeconds: 5)
        self.sut.startPlayback()
        let loading = await self.beginLoading()
        self.mockClock.advance(ticks: 5)

        // When
        self.mockPlayerService.finishLoading()
        await loading.value

        // Then: the seamless handover from the silent audio, exactly once
        XCTAssertEqual(self.mockPlayerService.transitionFromSilentToPlaybackCallCount, 1)
        XCTAssertEqual(self.sut.phase, .playing)
        XCTAssertTrue(self.sut.isPlaying)
    }

    // MARK: - Start gong without preparation time (AK-3)

    func testOpening_withStartGongOnly_showsEmptyRingAndRingsBeforeAudioIsLoaded() {
        // Given
        self.sut = self.createViewModel(startGongEnabled: true)

        // When
        self.sut.startPlayback()

        // Then: calm ring without a number, the app keeps itself alive, the gong rings
        XCTAssertEqual(self.sut.phase, .preRoll)
        XCTAssertFalse(self.sut.isPreparing)
        XCTAssertTrue(self.mockPlayerService.silentBackgroundAudioStarted)
        XCTAssertEqual(self.mockGongPlayer.playCallCount, 1)
    }

    func testAudioLoaded_afterGongAndBreathPause_meditationStartsOnceAndRingStaysUntilThen() async {
        // Given: gong and breath pause are over, the file still loads
        self.sut = self.createViewModel(startGongEnabled: true)
        self.sut.startPlayback()
        let loading = await self.beginLoading()
        self.mockGongPlayer.finishPlaying()
        self.mockClock.tick()
        XCTAssertEqual(self.sut.phase, .preRoll)
        self.assertMeditationNotStarted()

        // When
        self.mockPlayerService.finishLoading()
        await loading.value

        // Then
        XCTAssertEqual(self.mockPlayerService.transitionFromSilentToPlaybackCallCount, 1)
        XCTAssertEqual(self.sut.phase, .playing)
    }

    func testPreparationAndStartGong_audioLongLoaded_meditationStartsOnlyAfterBreathPause() async {
        // Given: preparation and start gong, the file is loaded right away
        self.sut = self.createViewModel(startGongEnabled: true, preparationTimeSeconds: 10)
        self.sut.startPlayback()
        let loading = await self.beginLoading()
        self.mockPlayerService.finishLoading()
        await loading.value

        // When / Then: not after 9 s, not at the end of the countdown, not when the gong ends
        self.mockClock.advance(ticks: 9)
        self.assertMeditationNotStarted()
        self.mockClock.tick()
        self.assertMeditationNotStarted()
        self.mockGongPlayer.finishPlaying()
        self.assertMeditationNotStarted()

        // When: the breath pause is over
        self.mockClock.tick()

        // Then
        XCTAssertEqual(self.mockPlayerService.transitionFromSilentToPlaybackCallCount, 1)
    }

    // MARK: - Neither preparation time nor start gong (AK-4, AK-5)

    func testOpening_withoutPreRoll_showsPlayingViewWithPauseButtonBeforeAudioIsLoaded() {
        // Given
        self.sut = self.createViewModel()

        // When
        self.sut.startPlayback()

        // Then: title, waveform and pause button, the tab bar is hidden
        XCTAssertEqual(self.sut.phase, .playing)
        XCTAssertTrue(self.sut.showsPauseButton)
        XCTAssertTrue(self.sut.isZenMode)
        self.assertMeditationNotStarted()
    }

    func testAudioLoaded_withoutPreRoll_meditationPlaysAndPlayButtonNeverShows() async {
        // Given
        self.sut = self.createViewModel()
        self.sut.startPlayback()
        let loading = await self.beginLoading()
        XCTAssertTrue(self.sut.showsPauseButton)

        // When
        self.mockPlayerService.finishLoading()
        await loading.value

        // Then: it plays, and the button shows "pause" right away and a moment later
        XCTAssertEqual(self.mockPlayerService.playCallCount, 1)
        XCTAssertEqual(self.mockPlayerService.transitionFromSilentToPlaybackCallCount, 0)
        XCTAssertTrue(self.sut.showsPauseButton)
        XCTAssertTrue(self.sut.isPlaying)
        await self.drainMainQueue()
        XCTAssertTrue(self.sut.showsPauseButton)
    }

    func testAudioLoaded_withoutPreRoll_onceItPlaysTheButtonDoesNotFallBackToPlay() async {
        // Given
        self.sut = self.createViewModel()
        self.sut.startPlayback()
        let loading = await self.beginLoading()
        var statesShown: [PlaybackState] = []
        let watching = self.sut.$playbackState.sink { statesShown.append($0) }

        // When: loaded, begun, and the bindings have caught up
        self.mockPlayerService.finishLoading()
        await loading.value
        await self.drainMainQueue()
        watching.cancel()

        // Then: "loaded and paused" reported late does not show after "playing"
        XCTAssertEqual(statesShown.last, .playing)
        XCTAssertFalse(statesShown.drop { $0 != .playing }.contains(.paused), "\(statesShown)")
    }

    func testTapOnButton_whileAudioStillLoads_doesNothingAndMeditationStillStarts() async {
        // Given
        self.sut = self.createViewModel()
        self.sut.startPlayback()
        let loading = await self.beginLoading()

        // When
        self.sut.togglePlayPause()

        // Then
        self.assertMeditationNotStarted()
        XCTAssertTrue(self.sut.showsPauseButton)

        // When
        self.mockPlayerService.finishLoading()
        await loading.value

        // Then
        XCTAssertEqual(self.mockPlayerService.playCallCount, 1)
        XCTAssertFalse(self.mockPlayerService.pauseCalled)
    }

    func testPlayButtonNeverShows_betweenOpeningAndBeginOfTheMeditation() async {
        for (startGong, preparation) in [(false, 3), (true, nil), (false, nil)] as [(Bool, Int?)] {
            // Given
            let variant = "gong \(startGong), preparation \(String(describing: preparation))"
            self.mockPlayerService = MockAudioPlayerService()
            self.mockPlayerService.holdsLoading = true
            self.sut = self.createViewModel(startGongEnabled: startGong, preparationTimeSeconds: preparation)

            // When / Then: open, load, run through the pre-roll, begin — after every step,
            // and once the bindings have caught up, there is no play button
            self.sut.startPlayback()
            XCTAssertFalse(self.showsPlayButton, "\(variant): opened")
            let loading = await self.beginLoading()
            XCTAssertFalse(self.showsPlayButton, "\(variant): loading")
            self.mockPlayerService.finishLoading()
            await loading.value
            XCTAssertFalse(self.showsPlayButton, "\(variant): loaded")
            await self.drainMainQueue()
            XCTAssertFalse(self.showsPlayButton, "\(variant): loaded, a moment later")
            for second in 0..<(preparation ?? 0) {
                self.mockClock.tick()
                XCTAssertFalse(self.showsPlayButton, "\(variant): second \(second + 1)")
            }
            if startGong {
                self.mockGongPlayer.finishPlaying()
                XCTAssertFalse(self.showsPlayButton, "\(variant): gong ended")
                self.mockClock.tick()
                XCTAssertFalse(self.showsPlayButton, "\(variant): breath pause ended")
            }
            await self.drainMainQueue()
            XCTAssertFalse(self.showsPlayButton, "\(variant): begun, a moment later")
            XCTAssertTrue(self.sut.isPlaying, variant)
            self.sut.cleanup()
        }
    }

    // MARK: - Helpers (internal: also used by PlayerViewModelStartOrderTests+Failure.swift)

    /// The playing view with the play button: what must not flash up while the player opens.
    var showsPlayButton: Bool {
        self.sut.phase == .playing && !self.sut.showsPauseButton
    }

    func someCover() -> LockScreenCover {
        LockScreenCover(imageName: "room", crop: CoverCrop(x: 0.1, y: 0.4, width: 0.6, height: 0.6))
    }

    func drainMainQueue() async {
        let drained = self.expectation(description: "main queue drained")
        DispatchQueue.main.async {
            drained.fulfill()
        }
        await self.fulfillment(of: [drained], timeout: 1.0)
    }

    /// The audio file starts loading and is held there; the test decides how loading ends.
    func beginLoading(lockScreenCover: LockScreenCover? = nil) async -> Task<Void, Never> {
        let held = self.expectation(description: "loading is under way")
        self.mockPlayerService.onLoadingHeld = { held.fulfill() }
        let loading = Task { await self.sut.loadAudio(lockScreenCover: lockScreenCover) }
        await self.fulfillment(of: [held], timeout: 1.0)
        return loading
    }

    func assertMeditationNotStarted(file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(self.mockPlayerService.transitionFromSilentToPlaybackCallCount, 0, file: file, line: line)
        XCTAssertEqual(self.mockPlayerService.playCallCount, 0, file: file, line: line)
        XCTAssertFalse(self.sut.isPlaying, file: file, line: line)
    }

    func createViewModel(
        startGongEnabled: Bool = false,
        preparationTimeSeconds: Int? = nil,
        trimStart: TimeInterval? = nil
    ) -> GuidedMeditationPlayerViewModel {
        GuidedMeditationPlayerViewModel(
            meditation: GuidedMeditationTestHelpers.createTestMeditation(
                trimStart: trimStart,
                startGongEnabled: startGongEnabled
            ),
            preparationTimeSeconds: preparationTimeSeconds,
            playerService: self.mockPlayerService,
            meditationService: self.mockMeditationService,
            waveformProvider: MockWaveformProvider(),
            clock: self.mockClock,
            gongPlayer: self.mockGongPlayer,
            praxisRepository: MockPraxisRepository()
        )
    }
}
