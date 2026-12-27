//
//  AudioPlayerService.swift
//  Still Moment
//
//  Infrastructure - Audio Player Service
//

import AVFoundation
import Combine
import MediaPlayer
import OSLog
import UIKit

/// Concrete implementation of AudioPlayerServiceProtocol
///
/// Provides audio playback with:
/// - Background audio support
/// - Lock screen controls via Remote Command Center
/// - Progress tracking
/// - Now Playing metadata display
final class AudioPlayerService: NSObject, AudioPlayerServiceProtocol {
    // MARK: Lifecycle

    // MARK: - Initialization

    init(
        coordinator: AudioSessionCoordinatorProtocol,
        nowPlayingProvider: NowPlayingInfoProvider,
        soundRepository: BackgroundSoundRepositoryProtocol,
        gongPlayer: MeditationGongPlayerProtocol,
        notificationCenter: NotificationCenter = .default
    ) {
        self.coordinator = coordinator
        self.nowPlayingProvider = nowPlayingProvider
        self.soundRepository = soundRepository
        self.gongPlayer = gongPlayer
        self.notificationCenter = notificationCenter
        super.init()
        self.setupNotifications()
        self.registerConflictHandler()
    }

    // MARK: Internal

    let state = CurrentValueSubject<PlaybackState, Never>(.idle)
    let currentTime = CurrentValueSubject<TimeInterval, Never>(0)
    let duration = CurrentValueSubject<TimeInterval, Never>(0)
    let interruptionBegan = PassthroughSubject<Void, Never>()
    let interruptionEnded = PassthroughSubject<Void, Never>()

    // MARK: - AudioPlayerServiceProtocol

    func load(url: URL, meditation: GuidedMeditation) async throws {
        self.state.send(.loading)
        self.resumesAfterInterruption = false

        // Clean up previous player
        self.cleanup()

        // Create new player
        let playerItem = AVPlayerItem(url: url)
        self.player = AVPlayer(playerItem: playerItem)

        // Store meditation for lock screen display
        self.currentMeditation = meditation

        // Wait for player to be ready
        guard self.player != nil else {
            throw AudioPlayerError.playbackFailed(reason: "Failed to create player")
        }

        // Observe player status
        do {
            let status = try await playerItem.asset.load(.duration)
            let durationSeconds = status.seconds
            guard durationSeconds.isFinite, durationSeconds > 0 else {
                throw AudioPlayerError.invalidAudioFormat
            }

            self.duration.send(durationSeconds)

            // Setup time observer for progress tracking
            self.setupTimeObserver()

            // shared-105: start playback at the trim start and finish at the trim end
            if meditation.effectiveStart > 0 {
                await self.player?.seek(
                    to: Self.playerTime(meditation.effectiveStart),
                    toleranceBefore: .zero,
                    toleranceAfter: .zero
                )
                self.currentTime.send(meditation.effectiveStart)
            }
            self.setupTrimEndObserver(for: meditation, fileDuration: durationSeconds)

            // iOS REQUIREMENT: Now Playing info MUST be set AFTER audio session is activated.
            // Setting Now Playing info before session activation can cause:
            // - Lock screen controls to not appear
            // - Metadata to not display correctly
            // - Inconsistent behavior across iOS versions
            // Solution: Defer setup to play() method where session is guaranteed active.

            self.state.send(.paused)
        } catch {
            self.state.send(.failed(AudioPlayerError.playbackFailed(reason: error.localizedDescription)))
            throw AudioPlayerError.playbackFailed(reason: error.localizedDescription)
        }

        // Observe playback end
        self.notificationCenter.publisher(for: .AVPlayerItemDidPlayToEndTime, object: playerItem)
            .sink { [weak self] _ in
                self?.handlePlaybackFinished()
            }
            .store(in: &self.cancellables)
    }

    func play() throws {
        guard let player else {
            throw AudioPlayerError.playbackFailed(reason: "No audio loaded")
        }

        // Request exclusive audio session from coordinator
        // This activates the audio session before we configure lock screen controls
        _ = try self.coordinator.requestAudioSession(for: .guidedMeditation)

        guard !self.standsAtRangeEnd else {
            self.resumesAfterInterruption = false
            self.finishAtRangeEnd()
            return
        }

        // iOS REQUIREMENT: Setup remote commands AFTER audio session is active
        // One-time configuration: Use flag to prevent duplicate setup on subsequent play calls
        // Rationale: Remote Command Center must be configured while session is active,
        // but reconfiguring on every pause/resume is unnecessary and could cause issues
        if !self.remoteCommandsConfigured {
            self.setupRemoteCommandCenter()
            self.remoteCommandsConfigured = true
            Logger.audio.info("Remote command center configured (session active)")
        }

        // iOS REQUIREMENT: Setup Now Playing info AFTER audio session is active
        // Setting Now Playing before session activation causes:
        // - Lock screen controls may not appear
        // - Metadata may not display correctly
        // This is why we deferred setup from load() to play()
        if let meditation = currentMeditation {
            self.setupNowPlayingInfo(for: meditation, duration: meditation.effectiveDuration)
            Logger.audio.info("Now Playing info configured (session active)")
        }

        player.play()
        self.resumesAfterInterruption = false
        self.state.send(.playing)
        self.updateNowPlayingPlaybackInfo()
    }

    func pause() {
        self.resumesAfterInterruption = false
        self.player?.pause()
        self.state.send(.paused)
        self.updateNowPlayingPlaybackInfo()
    }

    func stop() {
        self.resumesAfterInterruption = false
        self.player?.pause()
        let start = self.currentMeditation?.effectiveStart ?? 0
        self.standsAtRangeEnd = false
        self.jump(to: start)
        self.state.send(.idle)
        self.clearNowPlayingInfo()
        self.disableRemoteCommandCenter()
        self.coordinator.releaseAudioSession(for: .guidedMeditation)
    }

    func seek(to time: TimeInterval) throws {
        guard self.player != nil else {
            throw AudioPlayerError.playbackFailed(reason: "No audio loaded")
        }

        // Keep seeking inside the effective (trimmed) range — also covers lock screen seeks
        let lowerBound = self.currentMeditation?.effectiveStart ?? 0
        let upperBound = self.currentMeditation?.effectiveEnd ?? self.duration.value
        let clamped = min(max(time, lowerBound), upperBound)
        self.standsAtRangeEnd = clamped >= upperBound - Self.positionTick
        self.jump(to: clamped)

        if self.standsAtRangeEnd, self.state.value == .playing {
            self.finishAtRangeEnd()
        } else {
            // The lock screen counts on by itself; without this it would do so from the old position
            self.updateNowPlayingPlaybackInfo()
        }
    }

    func configureAudioSession() throws {
        // Request audio session through coordinator
        _ = try self.coordinator.requestAudioSession(for: .guidedMeditation)
    }

    // MARK: - Silent Background Audio

    func startSilentBackgroundAudio() throws {
        // Request audio session first
        _ = try self.coordinator.requestAudioSession(for: .guidedMeditation)

        // Get silent sound from repository (DRY: same source as BackgroundSound picker)
        guard let sound = self.soundRepository.getSound(byId: BackgroundSound.silentId) else {
            Logger.audio.error("Silent sound not found in repository")
            throw AudioPlayerError.fileNotAccessible
        }

        // Parse filename to get name and extension
        let (name, ext) = self.parseFilename(sound.filename)
        guard let silentURL = Bundle.main.url(
            forResource: name,
            withExtension: ext,
            subdirectory: "BackgroundAudio"
        ) else {
            Logger.audio.error("Silent audio file not found", metadata: ["filename": sound.filename])
            throw AudioPlayerError.fileNotAccessible
        }

        do {
            self.silentBackgroundPlayer = try AVAudioPlayer(contentsOf: silentURL)
            self.silentBackgroundPlayer?.numberOfLoops = -1 // Loop indefinitely
            self.silentBackgroundPlayer?.volume = 0.01 // Nearly silent
            self.silentBackgroundPlayer?.prepareToPlay()
            self.silentBackgroundPlayer?.play()

            Logger.audio.info("Silent background audio started for preparation countdown")
        } catch {
            Logger.audio.error("Failed to start silent background audio", error: error)
            throw AudioPlayerError.playbackFailed(reason: error.localizedDescription)
        }
    }

    /// Parses a filename into name and extension components
    /// - Parameter filename: The full filename (e.g., "silence.mp3")
    /// - Returns: Tuple of (name, extension) where extension may be nil
    private func parseFilename(_ filename: String) -> (name: String, ext: String?) {
        let components = filename.components(separatedBy: ".")
        let name = components.first ?? filename
        let ext = components.count > 1 ? components.last : nil
        return (name, ext)
    }

    func stopSilentBackgroundAudio() {
        guard self.silentBackgroundPlayer != nil else {
            return
        }

        self.silentBackgroundPlayer?.stop()
        self.silentBackgroundPlayer = nil
        Logger.audio.info("Silent background audio stopped")
    }

    func transitionFromSilentToPlayback() throws {
        // CRITICAL: This method prevents audio gaps when screen is locked.
        // By starting playback BEFORE stopping silent audio, we ensure
        // iOS never has a moment without active audio to suspend the app.

        guard let player else {
            throw AudioPlayerError.playbackFailed(reason: "No audio loaded")
        }

        // 1. Request exclusive audio session (already held by silent audio, but confirm)
        _ = try self.coordinator.requestAudioSession(for: .guidedMeditation)

        guard !self.standsAtRangeEnd else {
            self.stopSilentBackgroundAudio()
            self.finishAtRangeEnd()
            return
        }

        // 2. Setup remote commands and Now Playing info (same as play())
        if !self.remoteCommandsConfigured {
            self.setupRemoteCommandCenter()
            self.remoteCommandsConfigured = true
            Logger.audio.info("Remote command center configured (session active)")
        }

        if let meditation = currentMeditation {
            self.setupNowPlayingInfo(for: meditation, duration: meditation.effectiveDuration)
            Logger.audio.info("Now Playing info configured (session active)")
        }

        // 3. Start main player BEFORE stopping silent audio
        player.play()
        self.state.send(.playing)
        self.updateNowPlayingPlaybackInfo()

        // 4. NOW stop silent audio (main player already running, no gap)
        self.stopSilentBackgroundAudio()

        Logger.audio.info("Atomic transition from silent to playback completed")
    }

    func cleanup() {
        // Stop a ringing end gong and reset its configuration (shared-106)
        self.gongPlayer.stop()
        self.endGongConfiguration = nil
        self.lockScreenArtwork = nil
        self.resumesAfterInterruption = false
        self.standsAtRangeEnd = false
        self.jumpUnderway = nil

        // Stop silent background audio
        self.stopSilentBackgroundAudio()

        // Remove time observer
        if let token = timeObserverToken {
            self.player?.removeTimeObserver(token)
            self.timeObserverToken = nil
        }

        // Remove trim end observer
        if let token = trimEndObserverToken {
            self.player?.removeTimeObserver(token)
            self.trimEndObserverToken = nil
        }

        // Stop player
        self.player?.pause()
        self.player = nil

        // Clear state
        self.currentMeditation = nil
        self.cancellables.removeAll()
        self.currentTime.send(0)
        self.duration.send(0)

        // Clear now playing info
        self.nowPlayingProvider.nowPlayingInfo = nil

        // Disable remote command center to prevent ghost lock screen UI
        self.disableRemoteCommandCenter()

        // Reset flag to allow remote commands to be configured on next playback session
        // This is necessary because cleanup fully disables commands, and the next
        // load() → play() cycle needs to reconfigure them from scratch
        self.remoteCommandsConfigured = false

        // Release audio session
        self.coordinator.releaseAudioSession(for: .guidedMeditation)
    }

    // MARK: Private

    // Internal (not private) so AudioPlayerService+LockScreen.swift can read them
    let nowPlayingProvider: NowPlayingInfoProvider
    private(set) var currentMeditation: GuidedMeditation?

    // Internal (not private) so AudioPlayerService+Gong.swift can access them
    let coordinator: AudioSessionCoordinatorProtocol
    let gongPlayer: MeditationGongPlayerProtocol

    /// End gong configuration (shared-106); nil = playback ends without gong
    var endGongConfiguration: (soundId: String, volume: Float)?

    /// The cover of the loaded meditation, built once (ios-069); used by AudioPlayerService+LockScreen.swift
    var lockScreenArtwork: MPMediaItemArtwork?

    private let soundRepository: BackgroundSoundRepositoryProtocol
    private let notificationCenter: NotificationCenter
    private var player: AVPlayer?
    private var timeObserverToken: Any?
    private var trimEndObserverToken: Any?
    private var cancellables = Set<AnyCancellable>()

    /// Set when an interruption paused running playback; it resumes when the system gives the
    /// sound back. Any play, pause, stop or new meditation clears it (shared-146).
    private var resumesAfterInterruption = false

    /// Positions are handed to the player in steps of 1/600 s.
    private static let positionsPerSecond: CMTimeScale = 600

    /// A jump that lands less than one step before the end can be the end itself; anything earlier
    /// still ends by itself.
    private static let positionTick = 1 / TimeInterval(positionsPerSecond)

    private static func playerTime(_ seconds: TimeInterval) -> CMTime {
        CMTime(seconds: seconds, preferredTimescale: self.positionsPerSecond)
    }

    /// Set when a jump landed on the end of the playable range. From there the player would not
    /// report an end anymore and play the cut-off rest, so playback finishes instead (ios-068).
    private var standsAtRangeEnd = false

    /// The jump the player is still carrying out; nil when it stands where `currentTime` says.
    private var jumpUnderway: UUID?

    /// Lives as long as the service — kept apart from `cancellables`, which `cleanup()`
    /// clears on every `load()` (ios-065)
    private var interruptionObserver: AnyCancellable?

    /// Silent background audio player for keeping audio session active during countdown
    private var silentBackgroundPlayer: AVAudioPlayer?

    /// Tracks whether Remote Command Center has been configured for current playback session.
    /// Reset to false in cleanup() to allow reconfiguration after full cleanup.
    /// Prevents duplicate configuration on pause/resume cycles within same session.
    private var remoteCommandsConfigured = false

    // MARK: - Private Helpers

    private func setupTimeObserver() {
        guard let player else {
            return
        }

        // Update current time every 0.5 seconds
        let interval = CMTime(seconds: 0.5, preferredTimescale: 600)
        self.timeObserverToken = player.addPeriodicTimeObserver(
            forInterval: interval,
            queue: .main
        ) { [weak self] time in
            // While a jump is under way the player still reports the old position
            guard let self, self.jumpUnderway == nil else {
                return
            }
            self.reportPosition(time)
        }
    }

    private func reportPosition(_ time: CMTime) {
        let seconds = time.seconds
        if seconds.isFinite {
            self.currentTime.send(seconds)
            self.updateNowPlayingPlaybackInfo()
        }
    }

    private func finishAtRangeEnd() {
        self.player?.pause()
        self.handlePlaybackFinished()
    }

    private func handlePlaybackFinished() {
        // Jumping to the end of the file can report the end a second time
        guard self.state.value != .finished else {
            return
        }
        self.state.send(.finished)
        self.currentTime.send(self.currentMeditation?.effectiveEnd ?? self.duration.value)

        // Clear lock screen widget when playback finishes naturally
        self.clearNowPlayingInfo()
        self.disableRemoteCommandCenter()

        // shared-106: the end gong must ring out in the still-active session
        // before the session is released (precedent: lock screen gong bug)
        self.releaseSessionAfterEndGong()
    }

    /// Treats reaching the trim end like the natural end of the file (shared-105).
    ///
    /// Uses an AVPlayer boundary time observer so the cut also happens with the
    /// screen locked — no UI-level polling involved.
    private func setupTrimEndObserver(for meditation: GuidedMeditation, fileDuration: TimeInterval) {
        guard let trimEnd = meditation.trimEnd, trimEnd < fileDuration else {
            return
        }

        let boundary = NSValue(time: Self.playerTime(trimEnd))
        self.trimEndObserverToken = self.player?.addBoundaryTimeObserver(
            forTimes: [boundary],
            queue: .main
        ) { [weak self] in
            guard let self, self.state.value == .playing else {
                return
            }
            Logger.audio.info("Trim end reached, finishing playback", metadata: ["trimEnd": trimEnd])
            self.finishAtRangeEnd()
        }
    }

    private func setupNotifications() {
        // Handle audio session interruptions (e.g., phone call)
        self.interruptionObserver = self.notificationCenter
            .publisher(for: AVAudioSession.interruptionNotification)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] notification in
                self?.handleAudioInterruption(notification)
            }
    }

    /// Handles audio session conflict by pausing playback and clearing lock screen info
    private func stopForAudioSessionConflict() {
        self.pause()
        self.clearNowPlayingInfo()
        self.disableRemoteCommandCenter()
        // Release audio session to prevent energy waste and ensure clean ownership transfer
        self.coordinator.releaseAudioSession(for: .guidedMeditation)
    }

    /// Registers conflict handler to stop playback when another source becomes active
    private func registerConflictHandler() {
        self.coordinator.registerConflictHandler(for: .guidedMeditation) { [weak self] in
            guard let self else {
                return
            }

            Logger.audio.info("Guided meditation stopping - another source became active")
            self.stopForAudioSessionConflict()
        }
    }
}

// MARK: - Interruptions

extension AudioPlayerService {
    private func handleAudioInterruption(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let typeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: typeValue)
        else {
            return
        }

        switch type {
        case .began:
            self.handleInterruptionBegan()
        case .ended:
            let optionsValue = userInfo[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0
            let options = AVAudioSession.InterruptionOptions(rawValue: optionsValue)
            self.handleInterruptionEnded(soundGivenBack: options.contains(.shouldResume))
        @unknown default:
            return
        }
    }

    /// The system has already silenced the audio when an interruption begins. Only running
    /// playback is marked paused — a finished meditation stays finished (ios-065).
    private func handleInterruptionBegan() {
        Logger.audio.info("Guided meditation interrupted")
        if self.state.value == .playing {
            self.pause()
            self.resumesAfterInterruption = true
        }
        self.interruptionBegan.send()
    }

    /// When the system gives the sound back, playback the interruption paused goes on at the
    /// same position; without it, the meditation stays paused until the user taps Play (shared-146).
    private func handleInterruptionEnded(soundGivenBack: Bool) {
        let resumes = self.resumesAfterInterruption
        self.resumesAfterInterruption = false
        guard soundGivenBack else {
            Logger.audio.info("Interruption ended without the sound given back")
            return
        }

        if resumes {
            do {
                try self.play()
                Logger.audio.info("Guided meditation resumed after interruption")
            } catch {
                Logger.audio.error("Failed to resume after interruption", error: error)
            }
        }
        self.interruptionEnded.send()
    }
}

// MARK: - Jumping

extension AudioPlayerService {
    /// The target counts as the current position at once, so the display does not fall back and
    /// quick skips add up. Afterwards the player's own position counts again, also if the jump failed.
    private func jump(to target: TimeInterval) {
        guard let player else {
            return
        }
        let jump = UUID()
        self.jumpUnderway = jump
        self.currentTime.send(target)

        // With the default tolerance the player may land elsewhere, also past the end of the range
        player.seek(
            to: Self.playerTime(target),
            toleranceBefore: .zero,
            toleranceAfter: .zero
        ) { [weak self] _ in
            DispatchQueue.main.async {
                // A newer jump replaced this one: its target counts
                guard let self, self.jumpUnderway == jump else {
                    return
                }
                self.jumpUnderway = nil
                self.reportPosition(player.currentTime())
            }
        }
    }
}
