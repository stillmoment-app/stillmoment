//
//  GuidedMeditationPlayerViewModel.swift
//  Still Moment
//
//  Application Layer - Guided Meditation Player ViewModel
//

import Combine
import Foundation
import OSLog

/// State of the preparation countdown
enum PreparationCountdownState: Equatable {
    case idle
    case active(PreparationCountdown)
    case finished
}

/// ViewModel for the Guided Meditation Player View
///
/// Manages:
/// - Audio playback state and controls
/// - Progress tracking and seeking
/// - Background audio and lock screen integration
/// - Preparation countdown before playback
@MainActor
final class GuidedMeditationPlayerViewModel: ObservableObject {
    // MARK: Lifecycle

    // MARK: - Initialization

    init(
        meditation: GuidedMeditation,
        preparationTimeSeconds: Int? = nil,
        playerService: AudioPlayerServiceProtocol,
        meditationService: GuidedMeditationServiceProtocol,
        waveformProvider: WaveformProviderProtocol,
        clock: ClockProtocol,
        gongPlayer: MeditationGongPlayerProtocol,
        praxisRepository: PraxisRepository
    ) {
        self.meditation = meditation
        self.preparationTimeSeconds = preparationTimeSeconds
        self.playerService = playerService
        self.meditationService = meditationService
        self.waveformProvider = waveformProvider
        self.clock = clock
        self.gongPlayer = gongPlayer
        self.praxisRepository = praxisRepository
        self.currentTime = meditation.effectiveStart

        self.setupBindings()
        // Remote controls will be configured in play() after audio session is activated
        // This ensures iOS properly registers lock screen controls
    }

    // MARK: Internal

    // MARK: - Published Properties

    @Published var meditation: GuidedMeditation
    @Published var playbackState: PlaybackState = .idle
    @Published var currentTime: TimeInterval = 0
    @Published var duration: TimeInterval = 0
    @Published var errorMessage: String?
    @Published private(set) var completionEvent: CompletionEvent?

    // MARK: - Waveform (shared-109)

    // Waveform and scrub state are written only by GuidedMeditationPlayerViewModel+Scrub.swift;
    // internal (not private(set)) so that file can do it.

    /// Precomputed waveform of the whole file (nil while loading or after a failure).
    /// The samples span the full `meditation.duration`, not the trimmed range.
    @Published var waveform: MeditationWaveform?

    /// True when waveform generation failed (e.g. exotic format). The player stays fully
    /// functional — the window renders a plain baseline instead of amplitudes.
    @Published var waveformLoadFailed = false

    // MARK: - Scrub (shared-109)

    /// True while the user is dragging the wave to scrub. Replaces the
    /// remaining-time line with the live position.
    @Published var isDragging = false

    /// Live position during a drag (absolute file time, clamped to the trim range).
    /// Drives the window center and the live-position readout while dragging.
    @Published var dragPosition: TimeInterval = 0

    // MARK: - Preparation Countdown

    @Published private(set) var countdownState: PreparationCountdownState = .idle

    /// True while the start gong rings and during the following breath pause (shared-106).
    /// The view keeps the calm pre-roll ring then, without a countdown number (shared-143).
    @Published private(set) var isStartGongSequenceActive = false

    /// Where the pre-roll and the loading of the audio meet: the audio begins once both are
    /// done (ios-071). Changed only through `advancePlaybackStart(_:)`.
    @Published private(set) var playbackStart = PlaybackStart()

    /// Preparation time in seconds before MP3 starts (nil = disabled)
    private let preparationTimeSeconds: Int?

    /// Tracks whether the session has started (countdown or playback began)
    /// Used to prevent countdown from triggering again on resume
    private(set) var hasSessionStarted = false

    // MARK: - Public Methods

    /// Loads and prepares the audio for playback
    ///
    /// - Parameter lockScreenCover: What iOS shows with this meditation until the player closes;
    ///   nil for the app's own cover (ios-069).
    func loadAudio(lockScreenCover: LockScreenCover? = nil) async {
        guard !self.playbackStart.isClosed else {
            return
        }
        self.errorMessage = nil
        self.completionEvent = nil
        self.advancePlaybackStart(.loadingStarted)

        Logger.audioPlayer.info("Loading audio", metadata: [
            "meditation": self.meditation.name,
            "teacher": self.meditation.teacher
        ])

        // Get local file URL via service (resolves path and verifies file exists)
        guard let fileURL = meditationService.fileURL(for: meditation) else {
            Logger.audioPlayer.error("No file URL for meditation or file missing")
            self.advancePlaybackStart(.loadFailed(.fileMissing))
            return
        }

        do {
            try await self.playerService.load(url: fileURL, meditation: self.meditation)
        } catch {
            Logger.audioPlayer.error("Failed to load audio", error: error)
            self.advancePlaybackStart(.loadFailed(.unreadable))
            return
        }
        // Closed while loading: the service has let go of the file, nothing is set up anymore
        guard !self.playbackStart.isClosed else {
            return
        }
        // The bindings arrive a moment later; until then the values before loading would show
        self.takeOverPlaybackState()
        self.showPosition(self.playerService.currentTime.value)
        self.duration = self.playerService.duration.value
        // shared-106: end gong plays at the trim end / file end on the lock screen;
        // the sound is chosen per meditation, the volume follows the timer settings
        if self.meditation.endGongEnabled {
            self.playerService.configureEndGong(
                soundId: self.meditation.gongSoundId,
                volume: self.praxisRepository.load().gongVolume
            )
        }
        if let lockScreenCover {
            self.playerService.configureLockScreenCover(lockScreenCover)
        }
        Logger.audioPlayer.info("Audio loaded successfully")
        // Last: with the pre-roll already over, the audio begins right here — cover and end
        // gong must be set up by then
        self.advancePlaybackStart(.audioReady)
    }

    /// Toggles play/pause
    ///
    /// Ignored before the meditation audio begins — a tap during preparation, start gong or
    /// breath pause must not start the meditation early (shared-143). The sequence starts
    /// it exactly once itself. After an interruption aborted that sequence, it starts over
    /// when the system gives the sound back, or with the next tap — whichever comes first
    /// (ios-065, shared-146).
    func togglePlayPause() {
        guard !self.playbackStart.isClosed, !self.isBeforeAudio else {
            return
        }
        guard self.hasSessionStarted else {
            self.startPlayback()
            return
        }
        do {
            switch self.playbackState {
            case .playing:
                self.playerService.pause()
                Logger.audioPlayer.debug("Paused playback")
            case .paused,
                 .idle:
                try self.playerService.play()
                Logger.audioPlayer.debug("Started playback")
            case .finished:
                // Reset to the effective beginning (skips a trimmed intro) and play
                try self.playerService.seek(to: self.meditation.effectiveStart)
                try self.playerService.play()
                Logger.audioPlayer.debug("Restarted playback")
            default:
                break
            }
        } catch {
            Logger.audioPlayer.error("Failed to toggle playback", error: error)
            self.errorMessage = NSLocalizedString("error.playbackFailed", comment: "Playback error")
        }
    }

    /// Stops playback and returns to beginning
    func stop() {
        self.playerService.stop()
        Logger.audioPlayer.debug("Stopped playback")
    }

    /// Leaves the player for good (X, incoming file): playback stops and nothing that is still
    /// under way — pre-roll, loading — can begin the meditation anymore, also not while the
    /// view is still sliding away.
    func close() {
        self.stop()
        // The binding would deliver "stopped" only after it is cut; the view leaves as before
        self.takeOverPlaybackState()
        self.cleanup()
    }

    /// Seeks to a specific time
    ///
    /// Ignored before the meditation audio begins (shared-143): the meditation always
    /// starts at the beginning of its playable range.
    ///
    /// - Parameter time: Time in seconds to seek to
    func seek(to time: TimeInterval) {
        guard self.canMovePosition else {
            return
        }
        do {
            try self.playerService.seek(to: time)
            // The binding arrives a moment later; until then the old position would show
            self.showPosition(self.playerService.currentTime.value)
            Logger.audioPlayer.debug("Seeked to \(time)s")
        } catch {
            Logger.audioPlayer.error("Failed to seek", error: error)
            self.errorMessage = NSLocalizedString("error.seekFailed", comment: "Seek error")
        }
    }

    /// Skips forward by a given number of seconds (stops at the trim end)
    ///
    /// - Parameter seconds: Seconds to skip forward
    func skipForward(by seconds: TimeInterval = 10) {
        let newTime = min(currentTime + seconds, self.meditation.effectiveEnd)
        self.seek(to: newTime)
    }

    /// Skips backward by a given number of seconds (stops at the trim start)
    ///
    /// - Parameter seconds: Seconds to skip backward
    func skipBackward(by seconds: TimeInterval = 10) {
        let newTime = max(currentTime - seconds, self.meditation.effectiveStart)
        self.seek(to: newTime)
    }

    /// Cleans up resources when done. Final: afterwards starting, loading and play/pause do
    /// nothing anymore (ios-071). A second call does nothing either.
    func cleanup() {
        guard !self.playbackStart.isClosed else {
            return
        }
        self.advancePlaybackStart(.closed)
        self.restartsPreRollAfterInterruption = false
        self.countdownTimer?.cancel()
        self.countdownTimer = nil
        self.breathPauseTimer?.cancel()
        self.breathPauseTimer = nil
        self.gongPlayer.stop()
        self.playerService.cleanup()
        self.cancellables.removeAll()
        Logger.audioPlayer.debug("Cleaned up player resources")
    }

    // MARK: - Preparation Countdown Methods

    /// Starts playback (with countdown if configured)
    ///
    /// - First call with preparation time: starts countdown, then plays
    /// - First call without preparation time: plays as soon as the audio is loaded
    /// - Subsequent calls: toggles play/pause (no countdown)
    ///
    /// Works before `loadAudio()` has finished: the pre-roll runs at once, and the audio begins
    /// when both are done (ios-071). After loading failed, it shows the error again instead.
    func startPlayback() {
        // Don't start if already counting down or while the start gong sequence runs
        guard !self.playbackStart.isClosed, !self.isBeforeAudio else {
            return
        }
        let isRestartAfterInterruption = self.restartsPreRollAfterInterruption
        self.restartsPreRollAfterInterruption = false

        // If session already started, just toggle play/pause (no countdown on resume)
        guard !self.hasSessionStarted else {
            self.togglePlayPause()
            return
        }

        // Loading failed: no pre-roll, the model reports the failure again
        guard self.playbackStart.loadFailure == nil else {
            self.advancePlaybackStart(.audioRequested)
            return
        }

        if self.hasPreRoll, !self.startPreRollKeepAlive(isRestartAfterInterruption: isRestartAfterInterruption) {
            return
        }

        // Mark session as started
        self.hasSessionStarted = true

        // First start - use countdown if configured
        if let prepTime = preparationTimeSeconds {
            self.startCountdown(seconds: prepTime)
        } else if self.meditation.startGongEnabled {
            self.startGongSequence()
        } else {
            self.advancePlaybackStart(.audioRequested)
        }
    }

    /// Whether a preparation time or a start gong comes before the meditation audio.
    var hasPreRoll: Bool {
        self.preparationTimeSeconds != nil || self.meditation.startGongEnabled
    }

    // Internal (not private) so GuidedMeditationPlayerViewModel+Scrub.swift can use them
    let playerService: AudioPlayerServiceProtocol
    let waveformProvider: WaveformProviderProtocol

    /// Position at which the current drag began (absolute file time, clamped to the trim
    /// range). The view maps the cumulative drag translation against this fixed anchor.
    var dragStartTime: TimeInterval = 0

    /// Whether playback was running when the current drag began — decides whether to resume
    /// on release.
    var dragWasPlaying = false

    /// Not before the meditation audio begins, and not while an aborted pre-roll waits to start over:
    /// it leads to the beginning of the meditation, not to a position chosen in between.
    var canMovePosition: Bool {
        !self.isBeforeAudio && !self.restartsPreRollAfterInterruption
    }

    // MARK: Private

    // MARK: - Dependencies

    /// Breath pause between start gong and meditation audio (shared-106)
    private static let breathPauseSeconds: TimeInterval = 2.0

    private let meditationService: GuidedMeditationServiceProtocol
    private let clock: ClockProtocol
    private let gongPlayer: MeditationGongPlayerProtocol
    private let praxisRepository: PraxisRepository
    private var cancellables = Set<AnyCancellable>()
    private var countdownTimer: AnyCancellable?
    private var breathPauseTimer: AnyCancellable?

    /// Set when an interruption aborted the pre-roll; it starts over when the system gives
    /// the sound back (shared-146). A tap on Play or closing the player clears it.
    private var restartsPreRollAfterInterruption = false

    // MARK: - Private Methods

    private func setupBindings() {
        // Bind playback state; emit completionEvent once on natural end
        self.playerService.state
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self else {
                    return
                }
                self.takeOverPlaybackState()
                if state == .finished, self.completionEvent == nil {
                    self.completionEvent = CompletionEvent(
                        meditationId: self.meditation.id,
                        completedAt: self.clock.now()
                    )
                }
            }
            .store(in: &self.cancellables)

        // Bind current time
        self.playerService.currentTime
            .receive(on: DispatchQueue.main)
            .sink { [weak self] time in
                self?.showPosition(time)
            }
            .store(in: &self.cancellables)

        // Bind duration
        self.playerService.duration
            .receive(on: DispatchQueue.main)
            .assign(to: &self.$duration)

        self.playerService.interruptionBegan
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in
                self?.handleInterruption()
            }
            .store(in: &self.cancellables)

        self.playerService.interruptionEnded
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in
                self?.handleInterruptionEnded()
            }
            .store(in: &self.cancellables)
    }

    /// The shown position never lies before the playable range: while the file loads or is
    /// let go, the service reports 0 — with a trimmed beginning that is the cut-off part.
    private func showPosition(_ time: TimeInterval) {
        self.currentTime = max(time, self.meditation.effectiveStart)
    }

    /// Shows the state the player is in right now.
    ///
    /// What the binding delivers is one step of the main queue old. Taken over directly, or
    /// overtaken by a newer state, it would show a state for a moment that no longer holds.
    private func takeOverPlaybackState() {
        let current = self.playerService.state.value
        if self.playbackState != current {
            self.playbackState = current
        }
    }

    // MARK: - Countdown Methods

    /// Starts the silent background audio that keeps the app active during the pre-roll.
    ///
    /// If that fails right after an interruption aborted the pre-roll, the call still holds
    /// the sound: the pre-roll does not start, and it starts once the system gives the sound
    /// back (shared-146). Otherwise the pre-roll runs anyway, as before.
    ///
    /// - Returns: Whether the pre-roll may start
    private func startPreRollKeepAlive(isRestartAfterInterruption: Bool) -> Bool {
        do {
            try self.playerService.startSilentBackgroundAudio()
            return true
        } catch {
            Logger.audioPlayer.error("Failed to start silent background audio", error: error)
            guard isRestartAfterInterruption else {
                return true
            }
            self.restartsPreRollAfterInterruption = true
            return false
        }
    }

    private func startCountdown(seconds: Int) {
        let countdown = PreparationCountdown(totalSeconds: seconds)
        self.countdownState = .active(countdown)

        self.countdownTimer = self.clock.schedule(interval: 1.0) { [weak self] in
            self?.tickCountdown()
        }
    }

    private func tickCountdown() {
        guard case let .active(countdown) = countdownState else {
            return
        }

        let ticked = countdown.tick()

        if ticked.isFinished {
            self.countdownTimer?.cancel()
            self.countdownTimer = nil
            if self.meditation.startGongEnabled {
                // Hand over to the start gong before the countdown ends, in the same
                // main-actor turn, so the playing view never flashes up in between (shared-143)
                self.isStartGongSequenceActive = true
                self.countdownState = .finished
                // shared-106: gong rings in the still-active silent-audio session,
                // then the breath pause and the atomic transition follow
                self.playStartGongThenTransition()
            } else {
                self.countdownState = .finished
                self.advancePlaybackStart(.audioRequested)
            }
        } else {
            self.countdownState = .active(ticked)
        }
    }

    // MARK: - Start Gong Sequence (shared-106)

    /// Starts the meditation with a gong: silent keep-alive → gong → breath pause → audio.
    ///
    /// Reuses the countdown machinery (silent background audio + atomic transition)
    /// so the whole sequence survives a locked screen.
    private func startGongSequence() {
        self.isStartGongSequenceActive = true
        self.playStartGongThenTransition()
    }

    private func playStartGongThenTransition() {
        self.gongPlayer.play(
            soundId: self.meditation.gongSoundId,
            volume: self.praxisRepository.load().gongVolume
        ) { [weak self] in
            // An interruption may have aborted the sequence before this completion arrived
            guard let self, self.isStartGongSequenceActive else {
                return
            }
            self.startBreathPause()
        }
    }

    private func startBreathPause() {
        self.breathPauseTimer = self.clock.schedule(interval: Self.breathPauseSeconds) { [weak self] in
            self?.finishBreathPause()
        }
    }

    private func finishBreathPause() {
        self.breathPauseTimer?.cancel()
        self.breathPauseTimer = nil
        self.isStartGongSequenceActive = false
        self.advancePlaybackStart(.audioRequested)
    }
}

// MARK: - Playback Start (ios-071)

extension GuidedMeditationPlayerViewModel {
    private func advancePlaybackStart(_ event: PlaybackStart.Event) {
        let transition = self.playbackStart.reduce(event)
        if transition.next != self.playbackStart {
            self.playbackStart = transition.next
        }
        switch transition.effect {
        case .beginPlayback:
            self.beginPlayback()
        case let .reportLoadFailure(failure):
            self.reportLoadFailure(failure)
        case nil:
            break
        }
    }

    /// After a pre-roll the atomic transition prevents an audio gap when the screen is locked:
    /// playback starts BEFORE silent audio stops, so iOS never suspends the app.
    private func beginPlayback() {
        do {
            if self.hasPreRoll {
                try self.playerService.transitionFromSilentToPlayback()
            } else {
                try self.playerService.play()
            }
            Logger.audioPlayer.debug("Started playback")
        } catch {
            Logger.audioPlayer.error("Failed to begin playback", error: error)
            self.errorMessage = NSLocalizedString("error.playbackFailed", comment: "Playback error")
        }
        // The binding arrives a moment later; until then the play button would flash up
        self.takeOverPlaybackState()
    }

    /// The meditation cannot begin: a pre-roll that already runs ends, the app no longer
    /// keeps itself alive, and the player waits paused behind the message.
    private func reportLoadFailure(_ failure: AudioLoadFailure) {
        self.stopPreRoll()
        self.playerService.stop()
        self.restartsPreRollAfterInterruption = false
        self.errorMessage = Self.message(for: failure)
    }

    private static func message(for failure: AudioLoadFailure) -> String {
        switch failure {
        case .fileMissing:
            NSLocalizedString("error.audioFileNotFound", comment: "Audio file not found error")
        case .unreadable:
            NSLocalizedString("error.audioLoadFailed", comment: "Failed to load audio")
        }
    }
}

// MARK: - Interruption (ios-065, shared-146)

extension GuidedMeditationPlayerViewModel {
    /// During playback the service has already paused (and resumes by itself when the system
    /// gives the sound back); a scrub in progress must not resume on release. Before the
    /// meditation audio begins, the pre-roll is aborted.
    private func handleInterruption() {
        self.dragWasPlaying = false
        if self.isBeforeAudio {
            self.abortPreRoll()
        }
    }

    /// The system gave the sound back: an aborted pre-roll starts over, so the meditation
    /// still begins exactly once.
    private func handleInterruptionEnded() {
        guard self.restartsPreRollAfterInterruption else {
            return
        }
        Logger.audioPlayer.info("Restarting pre-roll after interruption")
        self.startPlayback()
    }

    /// Preparation, start gong and breath pause stop and the player waits paused at the
    /// beginning, until the interruption ends with the sound given back or the user taps Play.
    private func abortPreRoll() {
        self.stopPreRoll()
        self.restartsPreRollAfterInterruption = true
        Logger.audioPlayer.info("Pre-roll aborted by interruption")
    }

    /// Back to before the start: nothing counts, rings or waits anymore, and the silent audio ends.
    private func stopPreRoll() {
        self.countdownTimer?.cancel()
        self.countdownTimer = nil
        self.breathPauseTimer?.cancel()
        self.breathPauseTimer = nil
        self.gongPlayer.stop()
        self.playerService.stopSilentBackgroundAudio()
        self.countdownState = .idle
        self.isStartGongSequenceActive = false
        self.hasSessionStarted = false
        self.advancePlaybackStart(.requestWithdrawn)
    }
}
