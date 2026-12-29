//
//  AudioPlayerServiceLockScreenCoverTests.swift
//  Still Moment
//
//  Infrastructure tests - the cover iOS shows with a guided meditation (ios-069).
//

import AVFoundation
import MediaPlayer
import SwiftUI
import XCTest
@testable import StillMoment

@MainActor
final class AudioPlayerServiceLockScreenCoverTests: XCTestCase {
    // MARK: Internal

    // swiftlint:disable implicitly_unwrapped_optional
    var sut: AudioPlayerService!
    var nowPlaying: MockNowPlayingInfoProvider!
    var notificationCenter: NotificationCenter!
    var coordinator: MockAudioSessionCoordinator!
    // swiftlint:enable implicitly_unwrapped_optional

    override func setUp() {
        super.setUp()
        self.nowPlaying = MockNowPlayingInfoProvider()
        self.notificationCenter = NotificationCenter()
        self.coordinator = MockAudioSessionCoordinator()
        self.sut = AudioPlayerService(
            coordinator: self.coordinator,
            nowPlayingProvider: self.nowPlaying,
            soundRepository: BackgroundSoundRepository(),
            gongPlayer: MockMeditationGongPlayer(),
            notificationCenter: self.notificationCenter
        )
    }

    override func tearDown() {
        self.sut.cleanup()
        self.sut = nil
        self.nowPlaying = nil
        self.notificationCenter = nil
        self.coordinator = nil
        super.tearDown()
    }

    func testLockScreenShowsTheCoverOfTheBackdrop() async throws {
        // Given
        let cover = try self.roomCover(.light)
        try await self.loadMeditation()
        self.sut.configureLockScreenCover(cover)

        // When
        try self.sut.play()

        // Then
        let expected = try XCTUnwrap(LockScreenCoverRenderer.image(for: cover))
        XCTAssertEqual(try self.shownPicture().pngData(), expected.pngData())
    }

    // MARK: - Dasselbe Bild waehrend der ganzen Meditation

    func testCoverStaysTheSameAcrossPauseResumeAndJump() async throws {
        // Given
        try await self.loadMeditation()
        try self.sut.configureLockScreenCover(self.roomCover(.dark))
        try self.sut.play()
        let atStart = try self.artwork()

        // When / Then
        self.sut.pause()
        XCTAssertIdentical(try self.artwork(), atStart)

        try self.sut.play()
        XCTAssertIdentical(try self.artwork(), atStart)

        try self.sut.seek(to: 20)
        XCTAssertIdentical(try self.artwork(), atStart)
    }

    func testCoverStaysTheSameAcrossAPhoneCall() async throws {
        // Given
        try await self.loadMeditation()
        try self.sut.configureLockScreenCover(self.roomCover(.dark))
        try self.sut.play()
        let atStart = try self.artwork()

        // When / Then - der Anruf pausiert die Meditation, danach laeuft sie von selbst weiter
        await self.postInterruption(.began)
        XCTAssertEqual(self.sut.state.value, .paused)
        XCTAssertIdentical(try self.artwork(), atStart)

        await self.postInterruption(.ended)
        XCTAssertEqual(self.sut.state.value, .playing)
        XCTAssertIdentical(try self.artwork(), atStart)
    }

    func testCoverStaysTheSameAfterAPhoneCallDuringPreparation() async throws {
        // Given - die Vorbereitung laeuft
        let cover = try self.roomCover(.dark)
        try await self.loadMeditation()
        self.sut.configureLockScreenCover(cover)
        try self.sut.startSilentBackgroundAudio()

        // When - ein Anruf bricht sie ab, danach beginnt sie neu und laeuft durch
        await self.postInterruption(.began)
        self.sut.stopSilentBackgroundAudio()
        await self.postInterruption(.ended)
        try self.sut.startSilentBackgroundAudio()
        try self.sut.transitionFromSilentToPlayback()

        // Then - das beim Oeffnen festgelegte Bild, auch nach einer Pause
        let atStart = try self.artwork()
        let expected = try XCTUnwrap(LockScreenCoverRenderer.image(for: cover))
        XCTAssertEqual(try self.shownPicture().pngData(), expected.pngData())
        self.sut.pause()
        try self.sut.play()
        XCTAssertIdentical(try self.artwork(), atStart)
    }

    func testPlayingAgainAfterTheEndShowsTheSameCover() async throws {
        // Given - eine Meditation von einer Sekunde ist bis zum Ende gelaufen
        try await self.loadMeditation(trimStart: 10, trimEnd: 11)
        try self.sut.configureLockScreenCover(self.roomCover(.dark))
        try self.sut.play()
        let atStart = try self.artwork()
        await self.waitUntilFinished()
        XCTAssertNil(self.nowPlaying.nowPlayingInfo)

        // When
        try self.sut.seek(to: 10)
        try self.sut.play()

        // Then
        XCTAssertIdentical(try self.artwork(), atStart)
    }

    func testResumingAfterAnotherSoundTookOverShowsTheSameCover() async throws {
        // Given - der Timer hat den Ton uebernommen, der Sperrbildschirm ist leer
        try await self.loadMeditation()
        try self.sut.configureLockScreenCover(self.roomCover(.dark))
        try self.sut.play()
        let atStart = try self.artwork()
        _ = try self.coordinator.requestAudioSession(for: .timer)
        XCTAssertEqual(self.sut.state.value, .paused)
        XCTAssertNil(self.nowPlaying.nowPlayingInfo)

        // When
        try self.sut.play()

        // Then
        XCTAssertIdentical(try self.artwork(), atStart)
    }

    // MARK: - Das bisherige Cover der App

    func testWithoutCoverLockScreenShowsTheAppCover() async throws {
        try await self.loadMeditation()
        try self.sut.play()

        try self.assertShowsTheAppCover()
    }

    func testUnknownPictureFallsBackToTheAppCover() async throws {
        // Given
        try await self.loadMeditation()
        self.sut.configureLockScreenCover(LockScreenCover(
            imageName: "NoSuchPicture",
            crop: CoverCrop(x: 0, y: 0, width: 1, height: 1)
        ))

        // When
        try self.sut.play()

        // Then
        try self.assertShowsTheAppCover()
    }

    func testBackdropWithAnEmptyEssentialPartFallsBackToTheAppCover() async throws {
        // Given - ein vorhandenes Bild, dessen wesentlicher Bereich keine Ausdehnung hat
        let room = try XCTUnwrap(PlayerBackdrop.room.picture)
        let backdrop = PlayerBackdrop(
            id: "empty",
            picture: BackdropPicture(
                light: room.light,
                dark: room.dark,
                aspectRatio: room.aspectRatio,
                essentialWidth: 0.5...0.5,
                essentialHeight: 0.5...0.5,
                accessories: []
            ),
            floorEdge: PlayerBackdrop.room.floorEdge
        )
        try await self.loadMeditation()
        try self.sut.configureLockScreenCover(XCTUnwrap(backdrop.lockScreenCover(for: .light)))

        // When
        try self.sut.play()

        // Then
        try self.assertShowsTheAppCover()
    }

    func testNextMeditationDoesNotInheritTheCover() async throws {
        // Given - eine Meditation mit Cover ist beendet
        try await self.loadMeditation()
        try self.sut.configureLockScreenCover(self.roomCover(.light))
        try self.sut.play()
        self.sut.cleanup()

        // When - die naechste hat keines
        try await self.loadMeditation()
        try self.sut.play()

        // Then
        try self.assertShowsTheAppCover()
    }

    // MARK: - Alles Uebrige auf dem Sperrbildschirm

    func testTitleTeacherAndDurationStayAsTheyWereWithACover() async throws {
        // Given - 30 Sekunden Wiedergabe-Bereich ab Sekunde 10
        try await self.loadMeditation(trimStart: 10, trimEnd: 40)
        try self.sut.configureLockScreenCover(self.roomCover(.light))

        // When
        try self.sut.play()
        try self.sut.seek(to: 25)

        // Then
        let info = try XCTUnwrap(self.nowPlaying.nowPlayingInfo)
        XCTAssertEqual(info[MPMediaItemPropertyTitle] as? String, "Test Meditation")
        XCTAssertEqual(info[MPMediaItemPropertyArtist] as? String, "Test Teacher")
        XCTAssertEqual(info[MPMediaItemPropertyPlaybackDuration] as? TimeInterval, 30)
        let position = try XCTUnwrap(info[MPNowPlayingInfoPropertyElapsedPlaybackTime] as? TimeInterval)
        XCTAssertEqual(position, 15, accuracy: 0.01)
        XCTAssertEqual(info[MPNowPlayingInfoPropertyPlaybackRate] as? Double, 1)
    }

    // MARK: Private

    private func assertShowsTheAppCover(file: StaticString = #filePath, line: UInt = #line) throws {
        let appCover = try XCTUnwrap(UIImage(named: "LockScreenArtwork"), file: file, line: line)
        XCTAssertEqual(try self.shownPicture().pngData(), appCover.pngData(), file: file, line: line)
    }

    private func postInterruption(_ type: AVAudioSession.InterruptionType) async {
        self.notificationCenter.post(
            name: AVAudioSession.interruptionNotification,
            object: AVAudioSession.sharedInstance(),
            userInfo: [
                AVAudioSessionInterruptionTypeKey: type.rawValue,
                AVAudioSessionInterruptionOptionKey: AVAudioSession.InterruptionOptions.shouldResume.rawValue
            ]
        )
        // The service handles interruptions on the main queue — let it catch up
        await withCheckedContinuation { continuation in
            DispatchQueue.main.async { continuation.resume() }
        }
    }

    /// Plays for real, so it needs a Mac that is awake.
    private func waitUntilFinished(file: StaticString = #filePath, line: UInt = #line) async {
        for _ in 0..<100 where self.sut.state.value != .finished {
            try? await Task.sleep(nanoseconds: 100_000_000)
        }
        XCTAssertEqual(self.sut.state.value, .finished, "Meditation ends", file: file, line: line)
    }

    private func roomCover(_ appearance: ColorScheme) throws -> LockScreenCover {
        try XCTUnwrap(PlayerBackdrop.room.lockScreenCover(for: appearance))
    }

    private func artwork() throws -> MPMediaItemArtwork {
        try XCTUnwrap(self.nowPlaying.nowPlayingInfo?[MPMediaItemPropertyArtwork] as? MPMediaItemArtwork)
    }

    /// The picture iOS gets when it asks for the full size
    private func shownPicture() throws -> UIImage {
        let artwork = try self.artwork()
        return try XCTUnwrap(artwork.image(at: artwork.bounds.size))
    }

    private func loadMeditation(trimStart: TimeInterval? = nil, trimEnd: TimeInterval? = nil) async throws {
        let url = try XCTUnwrap(
            Bundle.main.url(forResource: "forest-ambience", withExtension: "mp3", subdirectory: "BackgroundAudio")
        )
        try await self.sut.load(url: url, meditation: GuidedMeditation(
            fileBookmark: Data(),
            fileName: "test.mp3",
            duration: 60,
            teacher: "Test Teacher",
            name: "Test Meditation",
            trimStart: trimStart,
            trimEnd: trimEnd
        ))
    }
}
