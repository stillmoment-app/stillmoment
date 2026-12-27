//
//  AudioPlayerLockScreenControlsTests.swift
//  Still Moment
//
//  Infrastructure tests - the lock screen buttons keep working when the same meditation is played
//  again (ios-069). They play a real file, so they need a Mac that is awake.
//

import MediaPlayer
import XCTest
@testable import StillMoment

@MainActor
final class AudioPlayerLockScreenControlsTests: XCTestCase {
    // MARK: Internal

    // swiftlint:disable implicitly_unwrapped_optional
    var sut: AudioPlayerService!
    var coordinator: MockAudioSessionCoordinator!
    // swiftlint:enable implicitly_unwrapped_optional

    override func setUp() {
        super.setUp()
        self.coordinator = MockAudioSessionCoordinator()
        self.sut = AudioPlayerService(
            coordinator: self.coordinator,
            nowPlayingProvider: MockNowPlayingInfoProvider(),
            soundRepository: BackgroundSoundRepository(),
            gongPlayer: MockMeditationGongPlayer()
        )
    }

    override func tearDown() {
        self.sut.cleanup()
        self.sut = nil
        self.coordinator = nil
        super.tearDown()
    }

    func testPlayingAgainAfterTheEndCanBePausedFromTheLockScreen() async throws {
        // Given
        try await self.playMeditation()
        try self.finishMeditation()

        // When
        try self.sut.seek(to: Self.trimStart)
        try self.sut.play()
        try await self.tap(self.commands.pauseCommand)

        // Then
        XCTAssertEqual(self.sut.state.value, .paused)
    }

    func testPlayingAgainAfterStopCanBePausedFromTheLockScreen() async throws {
        // Given
        try await self.playMeditation()
        self.sut.stop()

        // When
        try self.sut.play()
        try await self.tap(self.commands.pauseCommand)

        // Then
        XCTAssertEqual(self.sut.state.value, .paused)
    }

    func testResumingAfterAnotherSoundTookOverCanBePausedAndResumedFromTheLockScreen() async throws {
        // Given
        try await self.playMeditation()
        _ = try self.coordinator.requestAudioSession(for: .timer)
        XCTAssertEqual(self.sut.state.value, .paused)

        // When / Then
        try self.sut.play()
        try await self.tap(self.commands.pauseCommand)
        XCTAssertEqual(self.sut.state.value, .paused)

        try await self.tap(self.commands.playCommand)
        XCTAssertEqual(self.sut.state.value, .playing)
    }

    func testStartingAgainWithPreparationAfterStopCanBePausedFromTheLockScreen() async throws {
        // Given
        try await self.playMeditation()
        self.sut.stop()

        // When
        try self.sut.startSilentBackgroundAudio()
        try self.sut.transitionFromSilentToPlayback()
        try await self.tap(self.commands.pauseCommand)

        // Then
        XCTAssertEqual(self.sut.state.value, .paused)
    }

    func testSkippingFromTheLockScreenAfterPlayingAgainJumpsExactlyOnce() async throws {
        // Given - zweimal beendet und wieder abgespielt
        try await self.playMeditation()
        for _ in 0..<2 {
            try self.finishMeditation()
            try self.sut.seek(to: Self.trimStart)
            try self.sut.play()
        }

        // When
        try await self.tap(self.commands.skipForwardCommand)

        // Then - ein Schritt von 15 Sekunden, nicht zwei oder drei
        XCTAssertEqual(self.sut.currentTime.value, Self.trimStart + 15, accuracy: 5)
    }

    // MARK: Private

    private static let trimStart: TimeInterval = 5
    private static let trimEnd: TimeInterval = 58

    private let commands = MPRemoteCommandCenter.shared()

    /// Delivers a tap to the registered handlers the way iOS does. There is no public way to do
    /// this, hence the private selectors; if a future iOS drops them, the test says so.
    private func tap(_ command: MPRemoteCommand, file: StaticString = #filePath, line: UInt = #line) async throws {
        XCTAssertTrue(command.isEnabled, "Button is switched off", file: file, line: line)

        let makeEvent = NSSelectorFromString("newCommandEvent")
        let invoke = NSSelectorFromString("invokeCommandWithEvent:completion:")
        guard command.responds(to: makeEvent), command.responds(to: invoke) else {
            XCTFail("iOS no longer offers a way to simulate a tap", file: file, line: line)
            return
        }
        let event = try XCTUnwrap(command.perform(makeEvent), file: file, line: line).takeRetainedValue()
        let completed = self.expectation(description: "Tap handled")
        let completion: @convention(block) () -> Void = { completed.fulfill() }
        _ = command.perform(invoke, with: event, with: completion)
        await self.fulfillment(of: [completed], timeout: 5)
    }

    /// Jumping to the end finishes the meditation like its natural end.
    private func finishMeditation() throws {
        try self.sut.seek(to: Self.trimEnd)
        XCTAssertEqual(self.sut.state.value, .finished)
    }

    private func playMeditation() async throws {
        let url = try XCTUnwrap(
            Bundle.main.url(forResource: "forest-ambience", withExtension: "mp3", subdirectory: "BackgroundAudio")
        )
        try await self.sut.load(url: url, meditation: GuidedMeditation(
            fileBookmark: Data(),
            fileName: "test.mp3",
            duration: 60,
            teacher: "Test Teacher",
            name: "Test Meditation",
            trimStart: Self.trimStart,
            trimEnd: Self.trimEnd
        ))
        try self.sut.play()
    }
}
