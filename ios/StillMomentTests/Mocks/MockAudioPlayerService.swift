//
//  MockAudioPlayerService.swift
//  Still Moment
//

import Combine
import Foundation
@testable import StillMoment

final class MockAudioPlayerService: AudioPlayerServiceProtocol {
    var state = CurrentValueSubject<PlaybackState, Never>(.idle)
    var currentTime = CurrentValueSubject<TimeInterval, Never>(0)
    var duration = CurrentValueSubject<TimeInterval, Never>(0)
    let interruptionBegan = PassthroughSubject<Void, Never>()
    let interruptionEnded = PassthroughSubject<Void, Never>()

    var loadedMeditation: GuidedMeditation?
    var loadedURL: URL?
    var loadShouldThrow = false
    /// Loading takes its time: `load` waits until the test calls `finishLoading()` or
    /// `failLoading()` (ios-071)
    var holdsLoading = false
    /// Called once `load` waits — from then on the test decides how loading ends
    var onLoadingHeld: (() -> Void)?
    /// Resumed with whether the held load fails
    private var heldLoading: CheckedContinuation<Bool, Never>?
    /// Like the real service: without a loaded file nothing can play
    private var hasAudioLoaded = false
    var playCalled = false
    private(set) var playCallCount = 0
    var pauseCalled = false
    var stopCalled = false
    var seekTime: TimeInterval?
    var cleanupCalled = false
    private(set) var cleanupCallCount = 0
    var setupRemoteCommandCenterCalled = false
    var silentBackgroundAudioStarted = false
    /// Never reset — also counts starts after `cleanup()`
    private(set) var silentBackgroundAudioStartCount = 0
    var silentBackgroundAudioStopped = false
    /// Simulates a phone call still holding the sound: the audio session cannot be activated
    var startSilentBackgroundAudioShouldThrow = false
    /// Called when the silent audio is asked to start, before it runs — to check what came first
    var onSilentBackgroundAudioStart: (() -> Void)?
    var transitionFromSilentToPlaybackCalled = false
    private(set) var transitionFromSilentToPlaybackCallCount = 0
    var configureEndGongCalled = false
    var endGongSoundId: String?
    var endGongVolume: Float?
    private(set) var lockScreenCover: LockScreenCover?
    private(set) var lockScreenCoverCallCount = 0
    /// `.paused` means: after loading and before playback, as the real service demands (ios-069)
    private(set) var stateWhenCoverWasSet: PlaybackState?
    private var resumesAfterInterruption = false
    /// Like the real service: from the end of the playable range, playback finishes (ios-068)
    private var standsAtRangeEnd = false

    @MainActor
    func load(url: URL, meditation: GuidedMeditation) async throws {
        // Like the real service: loading lets go of the meditation before, with its cover (ios-069)
        self.state.send(.loading)
        self.lockScreenCover = nil
        self.hasAudioLoaded = false
        let cleanupsBefore = self.cleanupCallCount
        var fails = self.loadShouldThrow
        if self.holdsLoading {
            let heldFailed = await withCheckedContinuation { continuation in
                self.heldLoading = continuation
                self.onLoadingHeld?()
            }
            fails = fails || heldFailed
        }
        // Like the real service: closed while loading, loading has no effect anymore and
        // reports no failure either (ios-071)
        guard self.cleanupCallCount == cleanupsBefore else {
            return
        }
        if fails {
            let error = AudioPlayerError.playbackFailed(reason: "Mock error")
            self.state.send(.failed(error))
            throw error
        }
        self.loadedURL = url
        self.loadedMeditation = meditation
        self.hasAudioLoaded = true
        self.standsAtRangeEnd = false
        self.currentTime.send(meditation.effectiveStart)
        self.state.send(.paused)
        self.duration.send(600) // 10 minutes
    }

    /// The file held back by `holdsLoading` is loaded now.
    func finishLoading() {
        let held = self.heldLoading
        self.heldLoading = nil
        held?.resume(returning: false)
    }

    /// The file held back by `holdsLoading` turns out to be unplayable.
    func failLoading() {
        let held = self.heldLoading
        self.heldLoading = nil
        held?.resume(returning: true)
    }

    func play() throws {
        guard self.hasAudioLoaded else {
            throw AudioPlayerError.playbackFailed(reason: "No audio loaded")
        }
        self.playCalled = true
        self.playCallCount += 1
        self.resumesAfterInterruption = false
        self.state.send(self.standsAtRangeEnd ? .finished : .playing)
    }

    func pause() {
        self.pauseCalled = true
        self.resumesAfterInterruption = false
        self.state.send(.paused)
    }

    func stop() {
        self.stopCalled = true
        self.standsAtRangeEnd = false
        self.state.send(.idle)
        self.currentTime.send(self.loadedMeditation?.effectiveStart ?? 0)
    }

    func seek(to time: TimeInterval) throws {
        self.seekTime = time
        self.currentTime.send(time)
        self.standsAtRangeEnd = self.loadedMeditation.map { time >= $0.effectiveEnd } ?? false
        if self.standsAtRangeEnd, self.state.value == .playing {
            self.state.send(.finished)
        }
    }

    func configureAudioSession() throws {
        // Mock implementation
    }

    func setupRemoteCommandCenter() {
        self.setupRemoteCommandCenterCalled = true
    }

    func startSilentBackgroundAudio() throws {
        self.onSilentBackgroundAudioStart?()
        if self.startSilentBackgroundAudioShouldThrow {
            throw AudioPlayerError.audioSessionFailed
        }
        self.silentBackgroundAudioStarted = true
        self.silentBackgroundAudioStartCount += 1
    }

    func stopSilentBackgroundAudio() {
        self.silentBackgroundAudioStopped = true
    }

    func transitionFromSilentToPlayback() throws {
        guard self.hasAudioLoaded else {
            throw AudioPlayerError.playbackFailed(reason: "No audio loaded")
        }
        self.transitionFromSilentToPlaybackCalled = true
        self.transitionFromSilentToPlaybackCallCount += 1
        // Real implementation starts playback then stops silent audio
        self.playCalled = true
        self.state.send(self.standsAtRangeEnd ? .finished : .playing)
        self.silentBackgroundAudioStopped = true
    }

    func configureEndGong(soundId: String, volume: Float) {
        self.configureEndGongCalled = true
        self.endGongSoundId = soundId
        self.endGongVolume = volume
    }

    func configureLockScreenCover(_ cover: LockScreenCover) {
        self.lockScreenCover = cover
        self.lockScreenCoverCallCount += 1
        self.stateWhenCoverWasSet = self.state.value
    }

    /// Simulates a phone call like the real service: running playback pauses, then the
    /// interruption is reported (ios-065).
    func simulateInterruption() {
        if self.state.value == .playing {
            self.pause()
            self.resumesAfterInterruption = true
        }
        self.interruptionBegan.send()
    }

    /// Simulates the end of a phone call like the real service (shared-146): when the system
    /// gives the sound back, playback the call paused resumes, then the end is reported.
    func simulateInterruptionEnded(withResume: Bool) {
        if withResume {
            if self.resumesAfterInterruption {
                try? self.play()
            }
            self.interruptionEnded.send()
        }
        self.resumesAfterInterruption = false
    }

    func cleanup() {
        self.cleanupCalled = true
        self.cleanupCallCount += 1
        self.hasAudioLoaded = false
        self.standsAtRangeEnd = false
        self.currentTime.send(0)
        self.duration.send(0)
        self.silentBackgroundAudioStarted = false
        self.silentBackgroundAudioStopped = false
        self.transitionFromSilentToPlaybackCalled = false
    }
}
