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

    // MARK: Private

    private func makeService() -> AudioPlayerService {
        AudioPlayerService(
            coordinator: self.coordinator,
            nowPlayingProvider: MockNowPlayingInfoProvider(),
            soundRepository: BackgroundSoundRepository(),
            gongPlayer: MockMeditationGongPlayer(),
            notificationCenter: NotificationCenter()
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
