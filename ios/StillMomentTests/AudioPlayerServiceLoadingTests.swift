//
//  AudioPlayerServiceLoadingTests.swift
//  Still Moment
//
//  Infrastructure tests - loading a guided meditation while the pre-roll already runs (ios-071).
//

import AVFoundation
import Combine
import XCTest
@testable import StillMoment

@MainActor
final class AudioPlayerServiceLoadingTests: XCTestCase {
    // MARK: Internal

    // swiftlint:disable implicitly_unwrapped_optional
    var sut: AudioPlayerService!
    var coordinator: MockAudioSessionCoordinator!
    // swiftlint:enable implicitly_unwrapped_optional

    override func setUp() {
        super.setUp()
        self.coordinator = MockAudioSessionCoordinator()
        self.sut = self.makeService()
    }

    override func tearDown() {
        self.sut.cleanup()
        self.sut = nil
        self.coordinator = nil
        super.tearDown()
    }

    // MARK: - The silent audio of the pre-roll survives loading

    func testLoading_whileSilentAudioRuns_keepsItPlayingAndKeepsTheSession() async throws {
        // Given: the pre-roll began before the audio file is loaded
        try self.sut.startSilentBackgroundAudio()
        XCTAssertTrue(self.sut.isSilentBackgroundAudioActive)

        // When
        try await self.loadMeditation()

        // Then: the app stays alive on the lock screen, the sound stays with the guided meditation
        XCTAssertTrue(self.sut.isSilentBackgroundAudioActive)
        XCTAssertEqual(self.coordinator.activeSource.value, .guidedMeditation)
        XCTAssertTrue(self.coordinator.releasedSources.isEmpty)
    }

    func testCleanup_stopsTheSilentAudioAndReleasesTheSession() async throws {
        // Given
        try self.sut.startSilentBackgroundAudio()
        try await self.loadMeditation()

        // When: the player closes
        self.sut.cleanup()

        // Then
        XCTAssertFalse(self.sut.isSilentBackgroundAudioActive)
        XCTAssertNil(self.coordinator.activeSource.value)
    }

    // MARK: - The silent audio does not start

    func testSilentAudioDoesNotStart_reportsAnErrorInsteadOfSuccess() {
        // Given: iOS refuses to play, e.g. while a phone call holds the sound
        self.sut = self.makeService { try SilentPlayerThatDoesNotStart(contentsOf: $0) }

        // When / Then
        XCTAssertThrowsError(try self.sut.startSilentBackgroundAudio())
        XCTAssertFalse(self.sut.isSilentBackgroundAudioActive)
    }

    // MARK: - Closing while the file still loads

    func testClosingWhileLoading_loadingHasNoEffectAfterwards() async throws {
        // Given: the player closes as soon as loading is under way
        var closedWhileLoading = false
        let closing = self.sut.state.sink { [weak self] state in
            guard state == .loading else {
                return
            }
            DispatchQueue.main.async {
                self?.sut.cleanup()
                closedWhileLoading = true
            }
        }

        // When: loading comes back after that
        try await self.loadMeditation()
        closing.cancel()

        // Then: the closed service holds no meditation and reports none
        XCTAssertTrue(closedWhileLoading)
        XCTAssertNotEqual(self.sut.state.value, .paused)
        XCTAssertEqual(self.sut.duration.value, 0)
        XCTAssertThrowsError(try self.sut.play())
    }

    // MARK: Private

    private func makeService(
        makeSilentPlayer: @escaping (URL) throws -> AVAudioPlayer = { try AVAudioPlayer(contentsOf: $0) }
    ) -> AudioPlayerService {
        AudioPlayerService(
            coordinator: self.coordinator,
            nowPlayingProvider: MockNowPlayingInfoProvider(),
            soundRepository: BackgroundSoundRepository(),
            gongPlayer: MockMeditationGongPlayer(),
            notificationCenter: NotificationCenter(),
            makeSilentPlayer: makeSilentPlayer
        )
    }

    private func loadMeditation() async throws {
        let url = try XCTUnwrap(
            Bundle.main.url(forResource: "forest-ambience", withExtension: "mp3", subdirectory: "BackgroundAudio")
        )
        try await self.sut.load(url: url, meditation: GuidedMeditation(
            fileBookmark: Data(),
            fileName: "test.mp3",
            duration: 60,
            teacher: "Test Teacher",
            name: "Test Meditation"
        ))
    }
}

/// A player iOS does not let play: `play()` reports that it did not start.
private final class SilentPlayerThatDoesNotStart: AVAudioPlayer {
    override func play() -> Bool {
        false
    }
}
