//
//  PlayerViewModelLockScreenCoverTests.swift
//  Still Moment
//
//  ViewModel tests - the cover the player hands over when it opens (ios-069).
//

import XCTest
@testable import StillMoment

@MainActor
final class PlayerViewModelLockScreenCoverTests: XCTestCase {
    // MARK: Internal

    // swiftlint:disable implicitly_unwrapped_optional
    var sut: GuidedMeditationPlayerViewModel!
    var mockPlayerService: MockAudioPlayerService!
    // swiftlint:enable implicitly_unwrapped_optional

    override func setUp() {
        super.setUp()
        self.mockPlayerService = MockAudioPlayerService()
        self.sut = GuidedMeditationPlayerViewModel(
            meditation: GuidedMeditationTestHelpers.createTestMeditation(),
            preparationTimeSeconds: 15,
            playerService: self.mockPlayerService,
            meditationService: MockGuidedMeditationService(),
            waveformProvider: MockWaveformProvider(),
            clock: MockClock(),
            gongPlayer: MockMeditationGongPlayer(),
            praxisRepository: MockPraxisRepository()
        )
    }

    override func tearDown() {
        self.sut.cleanup()
        self.sut = nil
        self.mockPlayerService = nil
        super.tearDown()
    }

    func testLoadingHandsTheCoverToThePlayerBeforePlaybackStarts() async {
        // When
        await self.sut.loadAudio(lockScreenCover: self.cover)

        // Then: after loading (which would discard it) and before anything plays
        XCTAssertEqual(self.mockPlayerService.lockScreenCover, self.cover)
        XCTAssertEqual(self.mockPlayerService.stateWhenCoverWasSet, .paused)
        XCTAssertFalse(self.mockPlayerService.playCalled)
    }

    func testWithoutCoverNothingIsHandedOver() async {
        await self.sut.loadAudio(lockScreenCover: nil)

        XCTAssertNotNil(self.mockPlayerService.loadedMeditation)
        XCTAssertNil(self.mockPlayerService.lockScreenCover)
    }

    func testRestartAfterInterruptionKeepsTheCover() async {
        // Given: a phone call comes in during the preparation
        await self.sut.loadAudio(lockScreenCover: self.cover)
        self.sut.startPlayback()
        self.mockPlayerService.simulateInterruption()
        await self.drainMainQueue()
        XCTAssertFalse(self.sut.isPreparing)

        // When: the preparation starts over
        self.mockPlayerService.simulateInterruptionEnded(withResume: true)
        await self.drainMainQueue()
        XCTAssertTrue(self.sut.isPreparing)

        // Then: the player was not cleared, its cover still the first one
        XCTAssertEqual(self.mockPlayerService.lockScreenCover, self.cover)
        XCTAssertEqual(self.mockPlayerService.lockScreenCoverCallCount, 1)
        XCTAssertFalse(self.mockPlayerService.cleanupCalled)
    }

    // MARK: Private

    private let cover = LockScreenCover(
        imageName: "room",
        crop: CoverCrop(x: 0.1, y: 0.4, width: 0.6, height: 0.6)
    )

    private func drainMainQueue() async {
        let drained = self.expectation(description: "main queue drained")
        DispatchQueue.main.async {
            drained.fulfill()
        }
        await fulfillment(of: [drained], timeout: 1.0)
    }
}
