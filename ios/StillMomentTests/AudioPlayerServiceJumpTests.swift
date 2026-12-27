//
//  AudioPlayerServiceJumpTests.swift
//  Still Moment
//
//  Infrastructure tests - the position around a jump (ios-068).
//  They play a real file, so they need a Mac that is awake.
//

import AVFoundation
import Combine
import MediaPlayer
import XCTest
@testable import StillMoment

@MainActor
final class AudioPlayerServiceJumpTests: XCTestCase {
    // MARK: Internal

    // swiftlint:disable implicitly_unwrapped_optional
    var sut: AudioPlayerService!
    var nowPlaying: MockNowPlayingInfoProvider!
    // swiftlint:enable implicitly_unwrapped_optional

    override func setUp() async throws {
        try await super.setUp()
        self.nowPlaying = MockNowPlayingInfoProvider()
        self.sut = AudioPlayerService(
            coordinator: MockAudioSessionCoordinator(),
            nowPlayingProvider: self.nowPlaying,
            soundRepository: BackgroundSoundRepository(),
            gongPlayer: MockMeditationGongPlayer()
        )
        try await self.loadMeditation()
    }

    override func tearDown() {
        self.sut.cleanup()
        self.sut = nil
        self.nowPlaying = nil
        super.tearDown()
    }

    func testAJumpIsTheCurrentPositionAtOnce() throws {
        try self.sut.seek(to: 31)

        XCTAssertEqual(self.sut.currentTime.value, 31)
    }

    func testTwoQuickSkipsForwardAreTwoSteps() async throws {
        // When: like the lock screen, each step starts from the current position
        try self.sut.seek(to: self.sut.currentTime.value + 15)
        try self.sut.seek(to: self.sut.currentTime.value + 15)
        await self.wait(0.5)

        // Then
        XCTAssertEqual(self.sut.currentTime.value, 30, accuracy: Self.tolerance)
    }

    func testTheOldPositionNeverReturnsWhilePlayingOn() async throws {
        // Given
        try self.sut.play()
        await self.waitUntilAudioAdvances()

        for target in [15.0, 30, 45] {
            // When
            try self.sut.seek(to: target)
            var reported: [TimeInterval] = []
            let watcher = self.sut.currentTime.sink { reported.append($0) }
            await self.wait(1.2)
            watcher.cancel()

            // Then: from the target onwards, nothing before it
            XCTAssertGreaterThanOrEqual(try XCTUnwrap(reported.min()), target - Self.tolerance)
            // … and the display goes on
            XCTAssertGreaterThan(try XCTUnwrap(reported.last), target + 0.3)
        }
    }

    func testOnlyTheLastOfTwoQuickJumpsCounts() async throws {
        // Given
        try self.sut.play()
        await self.waitUntilAudioAdvances()

        // When: the second jump overtakes the first
        try self.sut.seek(to: 15)
        try self.sut.seek(to: 45)
        var reported: [TimeInterval] = []
        let watcher = self.sut.currentTime.sink { reported.append($0) }
        await self.wait(1.2)
        watcher.cancel()

        // Then: neither the old position nor the first target shows up again
        XCTAssertGreaterThanOrEqual(try XCTUnwrap(reported.min()), 45 - Self.tolerance)
        XCTAssertGreaterThan(try XCTUnwrap(reported.last), 45 + 0.3)
    }

    func testAfterTheJumpThePositionIsWhereThePlayerReallyStands() async throws {
        for target in [7.77, 31.234, 59.98] {
            // Given
            var reported: [TimeInterval] = []
            let watcher = self.sut.currentTime.dropFirst().sink { reported.append($0) }

            // When: paused, so the player stays where it landed
            try self.sut.seek(to: target)
            await self.wait(0.5)
            watcher.cancel()

            // Then: first the target, then the player's own position
            XCTAssertEqual(reported.first, target)
            XCTAssertGreaterThan(reported.count, 1)
            XCTAssertEqual(try XCTUnwrap(reported.last), target, accuracy: Self.tolerance)
        }
    }

    func testLockScreenShowsTheTargetAtOnceAndAfterTheJump() async throws {
        // Given
        try self.sut.play()
        self.sut.pause()

        // When
        try self.sut.seek(to: 40)

        // Then
        XCTAssertEqual(try XCTUnwrap(self.lockScreenPosition), 40, accuracy: Self.tolerance)
        await self.wait(0.5)
        XCTAssertEqual(try XCTUnwrap(self.lockScreenPosition), 40, accuracy: Self.tolerance)
    }

    func testLockScreenStaysEmptyAfterAJumpToTheEnd() async throws {
        // Given
        try self.sut.play()

        // When: the meditation is over, its lock screen display is gone
        try self.sut.seek(to: self.sut.duration.value)

        // Then
        XCTAssertNil(self.nowPlaying.nowPlayingInfo)
        await self.wait(0.5)
        XCTAssertNil(self.nowPlaying.nowPlayingInfo)
    }

    func testStopRightAfterAJumpStandsAtTheStart() async throws {
        try self.sut.play()
        try self.sut.seek(to: 40)
        self.sut.stop()
        await self.wait(0.5)

        XCTAssertEqual(self.sut.currentTime.value, 0, accuracy: Self.tolerance)
    }

    // MARK: Private

    /// One step of the player's position is 1/600 s
    private static let tolerance: TimeInterval = 0.002

    private var lockScreenPosition: TimeInterval? {
        self.nowPlaying.nowPlayingInfo?[MPNowPlayingInfoPropertyElapsedPlaybackTime] as? TimeInterval
    }

    private func loadMeditation() async throws {
        let url = try XCTUnwrap(
            Bundle.main.url(forResource: "forest-ambience", withExtension: "mp3", subdirectory: "BackgroundAudio")
        )
        let duration = try await AVURLAsset(url: url).load(.duration).seconds
        let meditation = GuidedMeditation(
            fileBookmark: Data(),
            fileName: "test.mp3",
            duration: duration,
            teacher: "Test Teacher",
            name: "Test Meditation"
        )
        try await self.sut.load(url: url, meditation: meditation)
    }

    private func wait(_ seconds: TimeInterval) async {
        try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
    }

    private func waitUntilAudioAdvances() async {
        for _ in 0..<50 where self.sut.currentTime.value < 0.2 {
            await self.wait(0.1)
        }
        XCTAssertGreaterThanOrEqual(self.sut.currentTime.value, 0.2, "Audio runs")
    }
}
