//
//  StillMomentApp.swift
//  Still Moment
//
//  Created by Helmut Zechmann on 26.10.25.
//

import OSLog
import SwiftUI

/// Tab identifiers for persistence
enum AppTab: String, CaseIterable {
    case timer
    case library
    case settings

    /// Default tab on first launch (no persisted selection yet).
    /// shared-084: Meditationen-Tab ist Tab 1 — Library = Kernfeature, Timer = Add-on.
    static let defaultTab: AppTab = .library
}

@main
struct StillMomentApp: App {
    // MARK: Lifecycle

    /// Theme manager - owns theme state, injected as @EnvironmentObject
    @StateObject private var themeManager: ThemeManager

    /// Timer ViewModel
    @StateObject private var timerViewModel: TimerViewModel

    /// Guided meditations list ViewModel
    @StateObject private var guidedListViewModel: GuidedMeditationsListViewModel

    /// File open handler - manages "Open with" and Share Extension imports
    @StateObject private var fileOpenHandler: FileOpenHandler

    /// Inbox handler - processes Share Extension inbox entries
    @StateObject private var inboxHandler: InboxHandler

    /// Persisted tab selection - remembers last used tab across app launches.
    /// First launch (no stored value) lands on AppTab.defaultTab (shared-084).
    @AppStorage private var selectedTab: String

    /// Scene phase for inbox polling
    @Environment(\.scenePhase)
    private var scenePhase

    init() {
        // ios-056: the one place that decides where the app persists. Everything below
        // (services, theme, tab, Share inbox, migrations) uses this storage. Unit and UI
        // test runs get an emptied storage of their own (Debug builds only).
        let storage = StorageLocation.forCurrentLaunch()

        // Composition Root (ios-055): every service of the app is created here, exactly once,
        // and handed down through initializers. Building the graph performs no persistence
        // reads, so the launch-argument overrides and migrations below still run first.
        let dependencies = AppDependencies.live(storage: storage)
        self.dependencies = dependencies
        _themeManager = StateObject(wrappedValue: ThemeManager(store: storage.userDefaults))
        TabBarTheme.install()
        _selectedTab = AppStorage(wrappedValue: AppTab.defaultTab.rawValue, "selectedTab", store: storage.userDefaults)

        // Apply launch argument overrides before creating ViewModels
        // (UI tests use -DisablePreparation to configure preparation time behavior)
        if ProcessInfo.processInfo.arguments.contains("-DisablePreparation") {
            PreparationTimeConfigurer.disable(userDefaults: storage.userDefaults)
        }

        // UI tests use -DurationMinutes <n> to override the session duration —
        // necessary for ios-047 so the moon-phase visualisation shows progress.
        if let minutes = Self.parseDurationMinutesArgument() {
            DurationConfigurer.setDuration(minutes, repository: dependencies.praxisRepository)
        }

        #if DEBUG
        Self.dumpBundledFontsIfNeeded()
        #endif

        // One-time silent cleanup of legacy attunement data (shared-088).
        // Runs before any repository load so persisted state is already clean.
        AttunementCleanupMigration.runIfNeeded(userDefaults: storage.userDefaults, baseDirectory: storage.baseDirectory)

        // Seed test fixtures for screenshot automation (Screenshots target only).
        // Runs before the ViewModels are built, so nothing can hold a library state from
        // before seeding/clearing (the shared meditation service is the list's service).
        // -EmptyLibrary clears the library instead (for the empty-state screenshot);
        // a later launch without the flag re-seeds via seedIfNeeded.
        #if SCREENSHOTS_BUILD
        if Self.startsWithEmptyLibrary {
            try? dependencies.meditationService.saveMeditations([])
        } else {
            TestFixtureSeeder.seedIfNeeded(service: dependencies.meditationService)
        }
        #endif

        // After seeding, so the screenshot library counts as filled; before the ViewModels,
        // for the same reason as the seeding (shared-151).
        Self.deliverBundledMeditation(dependencies: dependencies, userDefaults: storage.userDefaults)

        _timerViewModel = StateObject(wrappedValue: dependencies.makeTimerViewModel())
        let guidedListViewModel = Self.makeLibrary(dependencies: dependencies, startTab: _selectedTab.wrappedValue)
        _guidedListViewModel = StateObject(wrappedValue: guidedListViewModel)

        let fileOpenHandler = dependencies.makeFileOpenHandler()
        _fileOpenHandler = StateObject(wrappedValue: fileOpenHandler)
        // shared-138: while the library is busy with an import, a newly shared entry waits.
        let hasOpenImport: @MainActor () -> Bool = { [weak guidedListViewModel] in
            guidedListViewModel?.hasOpenImport ?? false
        }
        _inboxHandler = StateObject(wrappedValue: InboxHandler(
            fileOpenHandler: fileOpenHandler,
            downloadService: dependencies.downloadService,
            episodeResolver: dependencies.episodeResolver,
            inboxDirectoryURL: storage.shareInboxDirectory,
            hasOpenImportInLibrary: hasOpenImport
        ))

        // Background work starts once, after the migrations and seeding above (ios-067: catching
        // up on spoken text, whichever tab the app opens in). The library's own legacy migration
        // runs later, in the library screen; until then the provider waits for it.
        dependencies.startLaunchWork()
    }

    // MARK: Internal

    var body: some Scene {
        WindowGroup {
            ThemeRootView {
                RootContainerView {
                    TabView(selection: self.$selectedTab) {
                        // Guided Meditations Library Tab — Library = Kernfeature (shared-084).
                        NavigationStack(path: self.$guidedListViewModel.path) {
                            GuidedMeditationsListView(
                                viewModel: self.guidedListViewModel,
                                dependencies: self.dependencies
                            )
                        }
                        .tabItem {
                            Label("tab.library", systemImage: "waveform")
                        }
                        .tag(AppTab.library.rawValue)
                        .accessibilityIdentifier("tab.library")
                        .accessibilityLabel(Text("tab.library.accessibility"))

                        // Timer Feature Tab — TimerView owns its own NavigationStack
                        // (path-based routing for the five setting detail views).
                        TimerView(viewModel: self.timerViewModel)
                            .tabItem {
                                Label("tab.timer", systemImage: "timer")
                            }
                            .tag(AppTab.timer.rawValue)
                            .accessibilityIdentifier("tab.timer")
                            .accessibilityLabel(Text("tab.timer.accessibility"))

                        // App Settings Tab
                        NavigationStack {
                            #if DEBUG
                            AppSettingsView(
                                settingsRepository: self.dependencies.guidedSettingsRepository,
                                debugTranscripts: DebugTranscriptsView.Services(
                                    transcriptProvider: self.dependencies.transcriptProvider,
                                    meditationService: self.dependencies.meditationService
                                )
                            )
                            #else
                            AppSettingsView(settingsRepository: self.dependencies.guidedSettingsRepository)
                            #endif
                        }
                        .tabItem {
                            Label("tab.settings", systemImage: "slider.horizontal.3")
                        }
                        .tag(AppTab.settings.rawValue)
                        .accessibilityIdentifier("tab.settings")
                        .accessibilityLabel(Text("tab.settings.accessibility"))
                    }
                }
            }
            .environmentObject(self.themeManager)
            .environmentObject(self.fileOpenHandler)
            .onOpenURL { url in
                self.handleOpenURL(url: url)
            }
            // iOS 16 signature — update to (oldValue, newValue) when dropping iOS 16
            .onChange(of: self.scenePhase) { newPhase in
                if newPhase == .active {
                    self.appBecameActive()
                }
            }
            // shared-138: A share that arrived during another import has waited — it starts now.
            .onChange(of: self.guidedListViewModel.hasOpenImport) { hasOpenImport in
                if !hasOpenImport {
                    self.checkInbox()
                }
            }
            // ios-041: Verlaesst der User den Library-Tab waehrend einer Suche,
            // wird die Eingabe zurueckgesetzt — die Historie bleibt erhalten.
            // shared-081: Mit dem Tab-Wechsel faellt auch der Dauer-Filter. Ein Ausflug
            // in den Player laesst ihn bestehen, weil `GuidedMeditationsListView.onDisappear`
            // ihn bewusst nicht anfasst.
            .onChange(of: self.selectedTab) { newTab in
                if newTab == AppTab.library.rawValue {
                    self.guidedListViewModel.enterTab()
                } else {
                    self.guidedListViewModel.leaveTab()
                }
            }
            // Fallback: scenePhase at App level can miss transitions on some iOS versions
            .onReceive(
                NotificationCenter.default
                    .publisher(for: UIApplication.didBecomeActiveNotification)
            ) { _ in
                self.appBecameActive()
            }
            .overlay {
                Group {
                    if self.inboxHandler.isDownloading {
                        DownloadOverlayView {
                            self.inboxHandler.cancelDownload()
                        }
                        .transition(.opacity)
                    }
                }
                .animation(
                    .easeInOut(duration: 0.2),
                    value: self.inboxHandler.isDownloading
                )
            }
            // Here and not in the library: it also shows above its pages and in every tab.
            .alert(
                NSLocalizedString("common.error", comment: ""),
                isPresented: .constant(self.guidedListViewModel.shownErrorMessage != nil)
            ) {
                Button(NSLocalizedString("common.ok", comment: "")) {
                    self.guidedListViewModel.dismissError()
                }
            } message: {
                if let error = self.guidedListViewModel.shownErrorMessage {
                    Text(error)
                }
            }
            .alert(
                NSLocalizedString(self.inboxHandler.importError?.alertTitleKey ?? "common.error", comment: ""),
                isPresented: Binding(
                    get: { self.inboxHandler.importError != nil },
                    set: { if !$0 { self.inboxHandler.importError = nil } }
                )
            ) {
                Button(NSLocalizedString("common.ok", comment: "")) {
                    self.closeMessage()
                }
            } message: {
                if let errorMessage = self.inboxHandler.importError?.localizedDescription {
                    Text(errorMessage)
                }
            }
            .alert(
                self.downloadAlertTitleKey,
                isPresented: Binding(
                    get: { self.inboxHandler.downloadError != nil },
                    set: { if !$0 { self.inboxHandler.downloadError = nil } }
                )
            ) {
                self.downloadAlertButtons
            } message: {
                Text(NSLocalizedString(self.downloadAlertMessageKey, comment: ""))
            }
        }
    }

    // MARK: Private

    /// All services of the app, held for the app's lifetime. The shared AudioService must
    /// outlive every screen: its deinit stops the timer keep-alive (lock screen).
    private let dependencies: AppDependencies

    /// Titel fuer den Download-Alert, abhaengig vom konkreten Fehler (siehe `InboxError.alertTitleKey`).
    private var downloadAlertTitleKey: String {
        NSLocalizedString(self.inboxHandler.downloadError?.alertTitleKey ?? "share.download.error.title", comment: "")
    }

    /// Message-Key fuer den Download-Alert, abhaengig vom konkreten Fehler.
    private var downloadAlertMessageKey: String {
        self.inboxHandler.downloadError?.alertMessageKey ?? "share.download.error.message"
    }

    /// Buttons fuer den Download-Alert: Retry nur, wenn ein erneuter Versuch etwas aendern kann.
    @ViewBuilder private var downloadAlertButtons: some View {
        if self.inboxHandler.downloadError?.isRetryable == true {
            Button(NSLocalizedString("share.download.error.retry", comment: "")) {
                self.retryShare()
            }
            Button(NSLocalizedString("share.download.error.cancel", comment: ""), role: .cancel) {
                self.closeMessage()
            }
        } else {
            Button(NSLocalizedString("common.close", comment: ""), role: .cancel) {
                self.closeMessage()
            }
        }
    }

    /// Handles a URL received via onOpenURL
    ///
    /// Distinguishes between:
    /// - `stillmoment://import` — Share Extension trigger, check inbox
    /// - `file://` — "Open with" file association (shared-045)
    private func handleOpenURL(url: URL) {
        if url.scheme == "stillmoment" {
            Logger.guidedMeditation.info("Received URL scheme: \(url.absoluteString)")
            self.checkInbox()
        } else {
            self.handleFileOpen(url: url)
        }
    }

    /// The user opened the app or came back to it. Can be called twice for one opening
    /// (scene phase and its fallback); both steps allow for that.
    private func appBecameActive() {
        self.checkInbox()
        self.timerViewModel.dispatch(.appBecameActive)
    }

    /// Checks the Share Extension inbox for new entries
    ///
    /// Der InboxHandler publiziert seine Meldungen selbst: Download- und Netzwerk-Fehler
    /// ueber `downloadError`, Import-Fehler (Duplikat, Metadata) ueber `importError`.
    /// Waehrend ein Import offen ist, wartet ein neu geteilter Eintrag (shared-138).
    private func checkInbox() {
        Task {
            await self.handleInboxResult(self.inboxHandler.processInbox())
        }
    }

    /// "Erneut versuchen" im Download-Alert: setzt den begonnenen Import fort
    /// (der Inbox-Eintrag ist nach dem ersten Versuch schon aufgeraeumt).
    private func retryShare() {
        Task {
            await self.handleInboxResult(self.inboxHandler.retry())
        }
    }

    /// Schliessen/OK in einer Import-Meldung: der Import ist beendet, ein wartender Eintrag startet.
    private func closeMessage() {
        Task {
            await self.handleInboxResult(self.inboxHandler.closeMessage())
        }
    }

    /// Wechselt in die Bibliothek, wenn ein Import ein Bearbeiten-Blatt oder eine Import-Meldung zeigt.
    private func handleInboxResult(_ result: InboxResult) {
        switch result {
        case .audioFile,
             .downloadCompleted:
            self.selectedTab = AppTab.library.rawValue
        case let .audioImportFailed(_, endedMeditation):
            self.selectedTab = AppTab.library.rawValue
            if endedMeditation {
                // The message appears in the same moment; an animated way back would get lost
                self.withoutAnimation { self.guidedListViewModel.closePlayer() }
            }
        case .empty,
             .downloadStarted,
             .error:
            break
        }
    }

    private func withoutAnimation(_ change: () -> Void) {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction, change)
    }

    /// UI tests and the empty-state screenshot start without any meditation.
    private static let emptyLibraryArgument = "-EmptyLibrary"

    private static var startsWithEmptyLibrary: Bool {
        ProcessInfo.processInfo.arguments.contains(self.emptyLibraryArgument)
    }

    /// The library, told if the app starts in its tab: `onChange(of: selectedTab)` only reports
    /// later changes.
    private static func makeLibrary(
        dependencies: AppDependencies,
        startTab: String
    ) -> GuidedMeditationsListViewModel {
        let library = dependencies.makeGuidedListViewModel()
        if startTab == AppTab.library.rawValue {
            library.enterTab()
        }
        return library
    }

    /// Puts the meditation that ships with the app into an empty library, once per installation.
    private static func deliverBundledMeditation(dependencies: AppDependencies, userDefaults: UserDefaults) {
        #if DEBUG
        UITestLibrary.addOwnMeditationIfRequested(to: dependencies.meditationService)
        #endif
        guard !self.startsWithEmptyLibrary else {
            return
        }
        let delivered = BundledMeditationDelivery.deliverIfNeeded(
            userDefaults: userDefaults,
            meditationService: dependencies.meditationService,
            appLocalization: Bundle.main.preferredLocalizations.first
        )
        if let delivered {
            // As after an import: the waveform is ready when the editor opens
            dependencies.waveformProvider.precompute(for: delivered)
        }
    }

    /// Parses `-DurationMinutes <n>` from launch arguments.
    /// Returns the parsed Int, or nil if the argument is missing or malformed.
    private static func parseDurationMinutesArgument() -> Int? {
        let args = ProcessInfo.processInfo.arguments
        guard
            let flagIndex = args.firstIndex(of: "-DurationMinutes"),
            args.indices.contains(flagIndex + 1),
            let minutes = Int(args[flagIndex + 1])
        else {
            return nil
        }
        return minutes
    }

    #if DEBUG
    /// Logs every PostScript-Name iOS hat für unsere zwei Custom-Familien geladen.
    /// Wenn ein erwarteter Cut hier fehlt, ist der Bundle-Eintrag schief — z.B.
    /// fehlt in `UIAppFonts` oder die Datei wurde nicht ins Target kopiert.
    /// Läuft nur einmal pro App-Lifetime (statisches Flag).
    private static var didDumpFonts = false

    /// Dumps Newsreader- und Geist-PostScript-Namen einmalig bei App-Start (DEBUG only).
    /// Erwarteter Output enthaelt: Newsreader16pt-{Light,Regular,Medium,Italic},
    /// Geist-{Light,Regular,Medium,SemiBold}.
    private static func dumpBundledFontsIfNeeded() {
        guard !self.didDumpFonts else {
            return
        }
        self.didDumpFonts = true

        let interesting = ["Newsreader", "Geist"]
        for family in UIFont.familyNames.sorted() where interesting.contains(where: { family.contains($0) }) {
            let names = UIFont.fontNames(forFamilyName: family).sorted().joined(separator: ", ")
            Logger.infrastructure.info("Bundled font family \(family): \(names)")
        }
    }
    #endif

    /// Handles a file URL received via "Open with" (CFBundleDocumentTypes).
    ///
    /// The file goes through the Share inbox like a shared one (shared-138): it waits while
    /// an import is open, otherwise its editor opens right away.
    private func handleFileOpen(url: URL) {
        Logger.guidedMeditation.info(
            "Received file open URL",
            metadata: ["file": url.lastPathComponent]
        )
        self.inboxHandler.acceptOpenedFile(url)
        self.checkInbox()
    }
}
