//
//  BundledMeditationPlaybackTests.swift
//  Still Moment
//
//  The meditation that ships with the app in the player (shared-151).
//  It plays the real file, so it needs a Mac that is awake.
//

import MediaPlayer
import XCTest
@testable import StillMoment

@MainActor
final class BundledMeditationPlaybackTests: XCTestCase {
    // MARK: Internal

    // swiftlint:disable implicitly_unwrapped_optional
    var storage: TestStorage!
    var library: GuidedMeditationService!
    var nowPlaying: MockNowPlayingInfoProvider!
    var startGong: MockMeditationGongPlayer!
    var endGong: MockMeditationGongPlayer!
    var clock: MockClock!
    var player: AudioPlayerService!
    // swiftlint:enable implicitly_unwrapped_optional

    override func setUp() async throws {
        try await super.setUp()
        self.storage = try TestStorage()
        self.library = GuidedMeditationService(
            userDefaults: self.storage.userDefaults,
            baseDirectory: self.storage.baseDirectory
        )
        self.nowPlaying = MockNowPlayingInfoProvider()
        self.startGong = MockMeditationGongPlayer()
        self.endGong = MockMeditationGongPlayer()
        self.clock = MockClock()
        self.player = AudioPlayerService(
            coordinator: MockAudioSessionCoordinator(),
            nowPlayingProvider: self.nowPlaying,
            soundRepository: BackgroundSoundRepository(),
            gongPlayer: self.endGong
        )
    }

    override func tearDown() async throws {
        self.player?.cleanup()
        self.player = nil
        self.clock = nil
        self.endGong = nil
        self.startGong = nil
        self.nowPlaying = nil
        self.library = nil
        self.storage?.remove()
        self.storage = nil
        try await super.tearDown()
    }

    func testPreparationGongsAndLockScreenWorkAsForAnyOtherMeditation() async throws {
        // Given: the meditation as delivered, with both gongs switched on
        let meditation = try self.deliveredMeditationWithBothGongs()
        let sut = self.openPlayer(with: meditation, preparationTimeSeconds: 15)
        defer { sut.cleanup() }

        // When / Then: the preparation counts down first
        await sut.loadAudio()
        sut.startPlayback()
        XCTAssertEqual(sut.remainingCountdownSeconds, 15)
        XCTAssertEqual(self.startGong.playCallCount, 0)

        // When / Then: then the start gong rings, before the recording
        self.clock.advance(ticks: 15)
        XCTAssertEqual(self.startGong.playCallCount, 1)
        XCTAssertNotEqual(self.player.state.value, .playing)

        // When / Then: then the recording plays, and the lock screen names it
        self.startGong.finishPlaying()
        self.clock.tick()
        XCTAssertEqual(self.player.state.value, .playing)
        let lockScreen = try XCTUnwrap(self.nowPlaying.nowPlayingInfo)
        XCTAssertEqual(lockScreen[MPMediaItemPropertyTitle] as? String, "Breathing Meditation")
        XCTAssertEqual(lockScreen[MPMediaItemPropertyArtist] as? String, "UCLA Mindful")
        XCTAssertEqual(self.endGong.playCallCount, 0)

        // When / Then: at the end the end gong rings
        try self.player.seek(to: meditation.effectiveEnd)
        XCTAssertEqual(self.player.state.value, .finished)
        XCTAssertEqual(self.endGong.playCallCount, 1)
    }

    // MARK: Private

    private func deliveredMeditationWithBothGongs() throws -> GuidedMeditation {
        var meditation = try XCTUnwrap(BundledMeditationDelivery.deliverIfNeeded(
            userDefaults: self.storage.userDefaults,
            meditationService: self.library,
            appLocalization: "en"
        ))
        meditation.startGongEnabled = true
        meditation.endGongEnabled = true
        try self.library.updateMeditation(meditation)
        return meditation
    }

    private func openPlayer(
        with meditation: GuidedMeditation,
        preparationTimeSeconds: Int
    ) -> GuidedMeditationPlayerViewModel {
        GuidedMeditationPlayerViewModel(
            meditation: meditation,
            preparationTimeSeconds: preparationTimeSeconds,
            playerService: self.player,
            meditationService: self.library,
            waveformProvider: MockWaveformProvider(),
            clock: self.clock,
            gongPlayer: self.startGong,
            praxisRepository: MockPraxisRepository()
        )
    }
}
