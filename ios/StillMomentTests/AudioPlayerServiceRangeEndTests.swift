//
//  AudioPlayerServiceRangeEndTests.swift
//  Still Moment
//
//  Infrastructure tests - jumping to the end of the playable range (ios-068).
//  They play a real file, so they need a Mac that is awake.
//

import AVFoundation
import Combine
import XCTest
@testable import StillMoment

@MainActor
final class AudioPlayerServiceRangeEndTests: XCTestCase {
    // MARK: Internal

    // swiftlint:disable implicitly_unwrapped_optional
    var sut: AudioPlayerService!
    var coordinator: MockAudioSessionCoordinator!
    var nowPlaying: MockNowPlayingInfoProvider!
    var gongPlayer: MockMeditationGongPlayer!
    // swiftlint:enable implicitly_unwrapped_optional

    override func setUp() {
        super.setUp()
        self.coordinator = MockAudioSessionCoordinator()
        self.nowPlaying = MockNowPlayingInfoProvider()
        self.gongPlayer = MockMeditationGongPlayer()
        self.sut = AudioPlayerService(
            coordinator: self.coordinator,
            nowPlayingProvider: self.nowPlaying,
            soundRepository: BackgroundSoundRepository(),
            gongPlayer: self.gongPlayer
        )
    }

    override func tearDown() {
        self.sut.cleanup()
        self.sut = nil
        self.coordinator = nil
        self.nowPlaying = nil
        self.gongPlayer = nil
        super.tearDown()
    }

    // MARK: - While playing

    func testJumpToTheTrimmedEndWhilePlayingEndsTheMeditation() async throws {
        // Given
        try await self.loadMeditation(trimEnd: Self.trimEnd)
        try self.sut.play()
        await self.waitUntilAudioAdvances()

        // When
        try self.sut.seek(to: Self.trimEnd)
        let latest = await self.latestPosition(during: 1.5)

        // Then: the same as at the natural end, and nothing of the cut-off rest is heard
        XCTAssertEqual(self.sut.state.value, .finished)
        XCTAssertLessThanOrEqual(latest, Self.trimEnd + Self.tolerance)
        XCTAssertNil(self.nowPlaying.nowPlayingInfo)
    }

    func testJumpToTheEndOfTheFileWhilePlayingEndsTheMeditation() async throws {
        // Given: no trim
        try await self.loadMeditation(trimEnd: nil)
        try self.sut.play()

        // When
        try self.sut.seek(to: self.sut.duration.value)
        _ = await self.latestPosition(during: 1.5)

        // Then
        XCTAssertEqual(self.sut.state.value, .finished)
    }

    func testJumpToTheEndRingsTheEndGongOnce() async throws {
        // Given
        try await self.loadMeditation(trimEnd: Self.trimEnd)
        self.sut.configureEndGong(soundId: "temple-bell", volume: 1)
        try self.sut.play()

        // When
        try self.sut.seek(to: Self.trimEnd)
        _ = await self.latestPosition(during: 1)

        // Then
        XCTAssertEqual(self.gongPlayer.playCallCount, 1)
    }

    func testJumpToTheEndOfTheFileRingsTheEndGongOnce() async throws {
        // Given
        var playerItem: AnyObject?
        let jumps = NotificationCenter.default.publisher(for: AVPlayerItem.timeJumpedNotification)
            .sink { playerItem = $0.object as AnyObject? }
        defer { jumps.cancel() }
        try await self.loadMeditation(trimEnd: nil)
        self.sut.configureEndGong(soundId: "temple-bell", volume: 1)
        try self.sut.play()
        await self.waitUntilAudioAdvances()

        // When: the player reports the end of the file as well, right after the jump there
        try self.sut.seek(to: self.sut.duration.value)
        _ = await self.latestPosition(during: 1)
        let item = try XCTUnwrap(playerItem)
        NotificationCenter.default.post(name: .AVPlayerItemDidPlayToEndTime, object: item)

        // Then
        XCTAssertEqual(self.gongPlayer.playCallCount, 1)
    }

    /// 0.54 + (11.1 - 0.54) is a hair below 11.1: "all the way right" must still be the end.
    func testDragToTheEndOnTheLockScreenEndsTheMeditation() async throws {
        // Given
        try await self.loadMeditation(trimStart: 0.54, trimEnd: 11.1)
        try self.sut.play()
        await self.waitUntilAudioAdvances()

        // When: the lock screen counts from the start of the playable range
        try self.sut.seek(toLockScreenPosition: 11.1 - 0.54)

        // Then: recognised at once, not only if the player happens to land before the end
        XCTAssertEqual(self.sut.state.value, .finished)
        let latest = await self.latestPosition(during: 1)
        XCTAssertLessThanOrEqual(latest, 11.1 + Self.tolerance)
    }

    func testJumpShortlyBeforeTheEndStillPlaysTheLastWords() async throws {
        // Given
        try await self.loadMeditation(trimEnd: Self.trimEnd)
        try self.sut.play()
        await self.waitUntilAudioAdvances()

        // When
        try self.sut.seek(to: Self.trimEnd - 0.5)

        // Then: it plays on first and ends by itself
        XCTAssertEqual(self.sut.state.value, .playing)
        let latest = await self.latestPosition(during: 2)
        XCTAssertEqual(self.sut.state.value, .finished)
        XCTAssertLessThanOrEqual(latest, Self.trimEnd + Self.tolerance)
    }

    func testJumpAnywhereCloseToTheEndNeverPlaysTheCutOffRest() async throws {
        for distance in [0.001, 0.002, 0.01, 0.1] {
            // Given
            try await self.loadMeditation(trimEnd: Self.trimEnd)
            try self.sut.play()
            await self.waitUntilAudioAdvances()

            // When
            try self.sut.seek(to: Self.trimEnd - distance)
            _ = await self.latestPosition(during: 1.2)

            // Then
            XCTAssertEqual(self.sut.state.value, .finished, "\(distance) s before the end")
        }
    }

    // MARK: - While paused

    func testJumpToTheEndWhilePausedStaysPausedAtTheEnd() async throws {
        // Given
        try await self.loadMeditation(trimEnd: Self.trimEnd)
        try self.sut.play()
        self.sut.pause()

        // When
        try self.sut.seek(to: Self.trimEnd)
        _ = await self.latestPosition(during: 0.5)

        // Then
        XCTAssertEqual(self.sut.state.value, .paused)
        XCTAssertEqual(self.sut.currentTime.value, Self.trimEnd, accuracy: Self.tolerance)
    }

    func testPlayFromTheTrimmedEndEndsTheMeditationInsteadOfPlayingTheRest() async throws {
        // Given: paused at the end
        try await self.loadMeditation(trimEnd: Self.trimEnd)
        try self.sut.play()
        await self.waitUntilAudioAdvances()
        self.sut.pause()
        try self.sut.seek(to: Self.trimEnd)
        _ = await self.latestPosition(during: 0.5)

        // When
        try self.sut.play()
        let latest = await self.latestPosition(during: 1.5)

        // Then
        XCTAssertEqual(self.sut.state.value, .finished)
        XCTAssertLessThanOrEqual(latest, Self.trimEnd + Self.tolerance)
    }

    func testPlayRightAfterTheJumpToTheEndEndsTheMeditation() async throws {
        // Given: dragging pauses, releasing jumps and plays on without waiting for the jump
        try await self.loadMeditation(trimEnd: Self.trimEnd)
        try self.sut.play()
        await self.waitUntilAudioAdvances()
        self.sut.pause()

        // When
        try self.sut.seek(to: Self.trimEnd)
        try self.sut.play()
        let latest = await self.latestPosition(during: 1.5)

        // Then
        XCTAssertEqual(self.sut.state.value, .finished)
        XCTAssertLessThanOrEqual(latest, Self.trimEnd + Self.tolerance)
    }

    func testPreRollEndingAtTheEndOfTheRangeNeverPlaysTheRest() async throws {
        // Given: standing at the end while the silent audio of the pre-roll runs
        try await self.loadMeditation(trimEnd: Self.trimEnd)
        try self.sut.seek(to: Self.trimEnd)
        try self.sut.startSilentBackgroundAudio()

        // When
        try self.sut.transitionFromSilentToPlayback()
        let latest = await self.latestPosition(during: 1.5)

        // Then
        XCTAssertEqual(self.sut.state.value, .finished)
        XCTAssertLessThanOrEqual(latest, Self.trimEnd + Self.tolerance)
    }

    // MARK: - Leaving the end again

    func testStopAtTheEndThenPlayStartsFromTheBeginning() async throws {
        // Given: paused at the end, then stopped
        try await self.loadMeditation(trimEnd: Self.trimEnd)
        try self.sut.seek(to: Self.trimEnd)
        self.sut.stop()

        // When
        try self.sut.play()
        await self.waitUntilAudioAdvances()

        // Then
        XCTAssertEqual(self.sut.state.value, .playing)
        XCTAssertLessThan(self.sut.currentTime.value, 5)
    }

    func testLoadingAgainAtTheEndPlaysFromTheBeginning() async throws {
        // Given
        try await self.loadMeditation(trimEnd: Self.trimEnd)
        try self.sut.seek(to: Self.trimEnd)
        try await self.loadMeditation(trimEnd: Self.trimEnd)

        // When
        try self.sut.play()
        await self.waitUntilAudioAdvances()

        // Then
        XCTAssertEqual(self.sut.state.value, .playing)
        XCTAssertLessThan(self.sut.currentTime.value, 5)
    }

    func testJumpingBackFromTheEndPlaysNormally() async throws {
        // Given: paused at the end
        try await self.loadMeditation(trimEnd: Self.trimEnd)
        try self.sut.seek(to: Self.trimEnd)

        // When
        try self.sut.seek(to: 2)
        try self.sut.play()
        _ = await self.latestPosition(during: 0.5)

        // Then
        XCTAssertEqual(self.sut.state.value, .playing)
    }

    func testRestartAfterTheJumpToTheEndPlaysFromTheStart() async throws {
        // Given: finished by jumping to the end
        try await self.loadMeditation(trimEnd: Self.trimEnd)
        try self.sut.play()
        try self.sut.seek(to: Self.trimEnd)
        _ = await self.latestPosition(during: 0.5)

        // When
        try self.sut.seek(to: 1)
        try self.sut.play()
        _ = await self.latestPosition(during: 0.5)

        // Then
        XCTAssertEqual(self.sut.state.value, .playing)
        XCTAssertLessThan(self.sut.currentTime.value, 4)
    }

    // MARK: Private

    private static let trimEnd: TimeInterval = 10
    private static let tolerance: TimeInterval = 0.1

    /// Playable range from `trimStart` to `trimEnd` of a file that goes on long after it.
    private func loadMeditation(trimStart: TimeInterval = 1, trimEnd: TimeInterval?) async throws {
        let url = try XCTUnwrap(
            Bundle.main.url(forResource: "forest-ambience", withExtension: "mp3", subdirectory: "BackgroundAudio")
        )
        let duration = try await AVURLAsset(url: url).load(.duration).seconds
        let meditation = GuidedMeditation(
            fileBookmark: Data(),
            fileName: "test.mp3",
            duration: duration,
            teacher: "Test Teacher",
            name: "Test Meditation",
            trimStart: trimStart,
            trimEnd: trimEnd
        )
        try await self.sut.load(url: url, meditation: meditation)
    }

    /// Makes sure the audio really runs; otherwise "never past the end" would hold by itself.
    private func waitUntilAudioAdvances(file: StaticString = #filePath, line: UInt = #line) async {
        let start = self.sut.currentTime.value
        for _ in 0..<50 where self.sut.currentTime.value < start + 0.2 {
            try? await Task.sleep(nanoseconds: 100_000_000)
        }
        XCTAssertGreaterThanOrEqual(self.sut.currentTime.value, start + 0.2, "Audio runs", file: file, line: line)
    }

    /// Watches the position for a while and returns the latest one reported.
    private func latestPosition(during seconds: TimeInterval) async -> TimeInterval {
        var latest: TimeInterval = 0
        let watcher = self.sut.currentTime.sink { latest = max(latest, $0) }
        try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
        watcher.cancel()
        return latest
    }
}
