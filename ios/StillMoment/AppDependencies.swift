//
//  AppDependencies.swift
//  Still Moment
//
//  Composition Root (ios-055): the only place outside StillMomentApp where services
//  are created. Everything below is handed down through initializers (Pure DI).
//

import Foundation

/// All services of the app, created once in `live()` and passed down from `StillMomentApp`.
///
/// Rules (see `.claude/rules/ios-dependency-injection.md`):
/// - Only views that build a ViewModel receive this struct. ViewModels and services
///   never receive it — they get their individual dependencies.
/// - Services with app-wide state (audio conflict handling, keep-alive, waveform
///   de-duplication, in-memory library) exist exactly once.
/// - Services whose state belongs to one playback are created per player through the
///   `make…` factories, but still only here.
struct AppDependencies {
    // MARK: Internal

    // MARK: Timer & audio

    let audioService: AudioServiceProtocol
    let timerService: TimerServiceProtocol
    let clock: ClockProtocol
    let praxisRepository: PraxisRepository
    let backgroundSoundRepository: BackgroundSoundRepositoryProtocol
    let customAudioRepository: CustomAudioRepositoryProtocol
    let soundscapeResolver: SoundscapeResolverProtocol
    /// The card on the Lock Screen during a silent meditation (ios-074)
    let lockScreenCardService: LockScreenCardServiceProtocol

    // MARK: Library

    let meditationService: GuidedMeditationServiceProtocol
    let metadataService: AudioMetadataServiceProtocol
    let meditationSourceRepository: MeditationSourceRepositoryProtocol
    let searchHistoryStore: SearchHistoryStore
    let guidedSettingsRepository: GuidedSettingsRepository
    let waveformProvider: WaveformProviderProtocol
    /// The spoken text of the library for the search (ios-067)
    let transcriptProvider: MeditationTranscriptProviderProtocol
    let downloadService: AudioDownloadServiceProtocol
    /// Resolves a shared Apple Podcasts episode to its audio file (shared-128)
    let episodeResolver: PodcastEpisodeResolverProtocol

    // MARK: Per-player services

    /// A fresh end-gong player for each opened player.
    let makeGongPlayer: () -> MeditationGongPlayerProtocol

    /// A fresh playback service for each opened player (holds that player's AVPlayer,
    /// remote commands and now-playing info).
    let makeAudioPlayerService: () -> AudioPlayerServiceProtocol

    /// Builds the production dependency graph. Call exactly once per app launch.
    ///
    /// - Parameter storage: Where every service persists (ios-056) — the app's own storage,
    ///   or a separate one for tests.
    @MainActor
    static func live(storage: StorageLocation) -> AppDependencies {
        let userDefaults = storage.userDefaults
        let baseDirectory = storage.baseDirectory
        let coordinator = AudioSessionCoordinator.shared
        let clock = SystemClock()
        let backgroundSoundRepository = BackgroundSoundRepository()
        let customAudioRepository = CustomAudioRepository(userDefaults: userDefaults, baseDirectory: baseDirectory)
        let soundscapeResolver = SoundscapeResolver(
            soundRepository: backgroundSoundRepository,
            customAudioRepository: customAudioRepository
        )
        let meditationService = GuidedMeditationService(userDefaults: userDefaults, baseDirectory: baseDirectory)
        let makeGongPlayer: () -> MeditationGongPlayerProtocol = { MeditationGongPlayer() }

        return AppDependencies(
            audioService: Self.makeAudioService(coordinator, backgroundSoundRepository, soundscapeResolver),
            timerService: TimerService(clock: clock),
            clock: clock,
            praxisRepository: UserDefaultsPraxisRepository(userDefaults: userDefaults),
            backgroundSoundRepository: backgroundSoundRepository,
            customAudioRepository: customAudioRepository,
            soundscapeResolver: soundscapeResolver,
            lockScreenCardService: Self.makeLockScreenCardService(),
            meditationService: meditationService,
            metadataService: AudioMetadataService(),
            meditationSourceRepository: MeditationSourceRepository(),
            searchHistoryStore: UserDefaultsSearchHistoryStore(userDefaults: userDefaults),
            guidedSettingsRepository: GuidedMeditationSettingsRepository(userDefaults: userDefaults),
            waveformProvider: Self.makeWaveformProvider(meditationService, baseDirectory: baseDirectory),
            transcriptProvider: Self.makeTranscriptProvider(meditationService, coordinator, baseDirectory),
            downloadService: AudioDownloadService(),
            episodeResolver: ApplePodcastsEpisodeResolver(),
            makeGongPlayer: makeGongPlayer,
            makeAudioPlayerService: Self.audioPlayerServiceFactory(
                coordinator: coordinator,
                soundRepository: backgroundSoundRepository,
                makeGongPlayer: makeGongPlayer
            )
        )
    }

    // MARK: Private

    private static func makeAudioService(
        _ coordinator: AudioSessionCoordinatorProtocol,
        _ soundRepository: BackgroundSoundRepositoryProtocol,
        _ soundscapeResolver: SoundscapeResolverProtocol
    ) -> AudioService {
        AudioService(
            coordinator: coordinator,
            soundRepository: soundRepository,
            soundscapeResolver: soundscapeResolver
        )
    }

    @MainActor
    private static func makeWaveformProvider(
        _ meditationService: GuidedMeditationServiceProtocol,
        baseDirectory: URL
    ) -> WaveformProvider {
        WaveformProvider(
            generationService: WaveformGenerationService(),
            cacheService: WaveformCacheService(baseDirectory: baseDirectory),
            meditationService: meditationService
        )
    }

    /// The one provider of spoken text (ios-067). Builds nothing but the object graph: it starts
    /// working on first use, at the latest with `startLaunchWork()`.
    @MainActor
    private static func makeTranscriptProvider(
        _ meditationService: GuidedMeditationServiceProtocol,
        _ coordinator: AudioSessionCoordinatorProtocol,
        _ baseDirectory: URL
    ) -> MeditationTranscriptProvider {
        // The only availability check of the feature: everything else asks the service at
        // runtime what the device can recognize (ADR-005)
        let transcriptionService: TranscriptionServiceProtocol =
            if #available(iOS 26.0, *) {
                SpeechAnalyzerTranscriptionService()
            } else {
                UnavailableTranscriptionService()
            }
        return MeditationTranscriptProvider(
            transcriptionService: transcriptionService,
            conditionsProvider: SystemDeviceConditionsProvider(coordinator: coordinator),
            meditationService: meditationService,
            baseDirectory: baseDirectory,
            appLanguage: TranscriptLanguage(appLocalization: Bundle.main.preferredLocalizations.first)
        )
    }

    /// The only availability check for the card in the app: below iOS 18 the system has no
    /// minute display that keeps counting on its own.
    @MainActor
    private static func makeLockScreenCardService() -> LockScreenCardServiceProtocol {
        if #available(iOS 18.0, *) {
            LiveActivityLockScreenCardService()
        } else {
            UnavailableLockScreenCardService()
        }
    }

    private static func audioPlayerServiceFactory(
        coordinator: AudioSessionCoordinatorProtocol,
        soundRepository: BackgroundSoundRepositoryProtocol,
        makeGongPlayer: @escaping () -> MeditationGongPlayerProtocol
    ) -> () -> AudioPlayerServiceProtocol {
        {
            AudioPlayerService(
                coordinator: coordinator,
                nowPlayingProvider: SystemNowPlayingInfoProvider(),
                soundRepository: soundRepository,
                gongPlayer: makeGongPlayer()
            )
        }
    }
}

// MARK: - Wiring

/// How the app hands the shared services to its screens. `StillMomentApp` and the views
/// call these instead of picking fields themselves, so the wiring is one place and testable.
@MainActor
extension AppDependencies {
    /// What the app sets going once at launch, after migrations and before any screen shows.
    /// `live()` itself does no work; this is the one place where background work begins.
    ///
    /// Catching up on spoken text (ios-067) starts here, not when the library screen appears:
    /// the app opens in the last used tab, and recognition is meant to run during a timer
    /// meditation too, by people who may never open the library.
    func startLaunchWork() {
        self.transcriptProvider.catchUp()
        // A card of an earlier run stays on the Lock Screen when the app is ended (ios-074)
        self.lockScreenCardService.remove()
    }

    func makeTimerViewModel() -> TimerViewModel {
        TimerViewModel(
            timerService: self.timerService,
            audioService: self.audioService,
            soundRepository: self.backgroundSoundRepository,
            praxisRepository: self.praxisRepository,
            customAudioRepository: self.customAudioRepository,
            soundscapeResolver: self.soundscapeResolver,
            lockScreenCardService: self.lockScreenCardService,
            clock: self.clock
        )
    }

    func makeGuidedListViewModel() -> GuidedMeditationsListViewModel {
        GuidedMeditationsListViewModel(
            meditationService: self.meditationService,
            metadataService: self.metadataService,
            audioService: self.audioService,
            meditationSourceRepository: self.meditationSourceRepository,
            searchHistoryStore: self.searchHistoryStore,
            waveformProvider: self.waveformProvider,
            transcriptProvider: self.transcriptProvider
        )
    }

    func makeFileOpenHandler() -> FileOpenHandler {
        FileOpenHandler(
            meditationService: self.meditationService,
            metadataService: self.metadataService
        )
    }

    /// A player gets fresh per-playback services and the shared library, waveforms and settings.
    func makePlayerViewModel(
        meditation: GuidedMeditation,
        preparationTimeSeconds: Int?
    ) -> GuidedMeditationPlayerViewModel {
        GuidedMeditationPlayerViewModel(
            meditation: meditation,
            preparationTimeSeconds: preparationTimeSeconds,
            playerService: self.makeAudioPlayerService(),
            meditationService: self.meditationService,
            waveformProvider: self.waveformProvider,
            clock: self.clock,
            gongPlayer: self.makeGongPlayer(),
            praxisRepository: self.praxisRepository
        )
    }
}
