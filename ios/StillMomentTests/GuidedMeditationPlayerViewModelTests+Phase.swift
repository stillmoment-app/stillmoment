//
//  GuidedMeditationPlayerViewModelTests+Phase.swift
//  Still Moment
//

import Combine
import XCTest
@testable import StillMoment

extension GuidedMeditationPlayerViewModelTests {
    // MARK: - MeditationPhase

    func testPhase_isPlayingInitiallyWithoutPreRoll() {
        // Given a freshly initialized player without preparation time
        // Then phase should be .playing (no pre-roll → main phase visual)
        XCTAssertEqual(self.sut.phase, .playing)
    }

    func testPhase_isPreRollWhilePreparing() async {
        // Given a player with preparation time
        let viewModel = GuidedMeditationPlayerViewModel(
            meditation: GuidedMeditationTestHelpers.createTestMeditation(),
            preparationTimeSeconds: 10,
            playerService: self.mockPlayerService,
            meditationService: self.mockMeditationService,
            waveformProvider: MockWaveformProvider(),
            clock: MockClock(),
            gongPlayer: MockMeditationGongPlayer(),
            praxisRepository: MockPraxisRepository()
        )
        await viewModel.loadAudio()

        // When countdown is running
        viewModel.startPlayback()

        // Then phase should reflect pre-roll
        XCTAssertEqual(viewModel.phase, .preRoll)
    }

    func testPhase_isPlayingDuringPlayback() async {
        // Given audio is loaded and playback starts
        await self.sut.loadAudio()

        let expectation = self.expectation(description: "playing")
        self.sut.$playbackState
            .dropFirst()
            .sink { state in
                if state == .playing {
                    expectation.fulfill()
                }
            }
            .store(in: &self.cancellables)
        self.mockPlayerService.state.send(.playing)
        await fulfillment(of: [expectation], timeout: 1.0)

        // Then
        XCTAssertEqual(self.sut.phase, .playing)
    }

    func testPhase_remainsPlayingAfterUserPause() async {
        // Given audio was playing
        await self.sut.loadAudio()
        let playingExp = self.expectation(description: "playing")
        let pausedExp = self.expectation(description: "paused")
        self.sut.$playbackState
            .dropFirst()
            .sink { state in
                if state == .playing {
                    playingExp.fulfill()
                } else if state == .paused {
                    pausedExp.fulfill()
                }
            }
            .store(in: &self.cancellables)
        self.mockPlayerService.state.send(.playing)
        await fulfillment(of: [playingExp], timeout: 1.0)

        // When user pauses
        self.mockPlayerService.state.send(.paused)
        await fulfillment(of: [pausedExp], timeout: 1.0)

        // Then visuelle Phase bleibt .playing — der Atemkreis sieht
        // pausiert und spielend identisch aus (Bogen friert ein, Atem laeuft).
        XCTAssertEqual(self.sut.phase, .playing)
    }
}
