//
//  GuidedMeditationPlayerView.swift
//  Still Moment
//
//  Presentation Layer - Guided Meditation Player View
//

import SwiftUI

/// Waveform-Player fuer Guided Meditations.
///
/// Hinter allem liegt die Kulisse (`PlayerBackdrop`). Vor ihrer Wand stehen Lehrer und Titel,
/// darunter ein scrollendes Waveform-Fenster (±30 s) mit Scrub-Geste, die Fortschrittslinie und
/// die Restzeit; auf dem Boden liegt der Pause/Play-Button, oben links Schliessen.
/// Auto-Start beim Oeffnen — Pre-Roll oder Audio startet sofort, kein initialer Play-Tap.
struct GuidedMeditationPlayerView: View {
    // MARK: Lifecycle

    init(
        meditation: GuidedMeditation,
        preparationTimeSeconds: Int? = nil,
        dependencies: AppDependencies,
        onClose: @escaping () -> Void = {}
    ) {
        self.onClose = onClose
        _viewModel = StateObject(wrappedValue: dependencies.makePlayerViewModel(
            meditation: meditation,
            preparationTimeSeconds: preparationTimeSeconds
        ))
    }

    init(viewModel: GuidedMeditationPlayerViewModel) {
        self.onClose = {}
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    // MARK: Internal

    var body: some View {
        ZStack {
            // Die Abschlussansicht steht auf dem Farbverlauf — das Bild blendet dabei aus.
            BackdropView(picture: self.viewModel.isCompleted ? nil : self.backdrop.picture)

            if self.viewModel.isCompleted {
                MeditationCompletionView { self.leave() }
                    .transition(.asymmetric(
                        insertion: .move(edge: .bottom).combined(with: .opacity),
                        removal: .opacity
                    ))
                    .zIndex(2)
            } else if self.didKickOff {
                // Eigene Ebene: Beim Ausblenden laege der Inhalt sonst sofort hinter der Kulisse.
                // Er kommt mit der Kulisse, ohne Einblenden (ios-071); nur das Entfernen blendet.
                ZStack { self.playerContent }
                    .transition(.asymmetric(insertion: .identity, removal: .opacity))
                    .zIndex(1)
            }
        }
        .animation(.easeInOut(duration: 0.7), value: self.viewModel.isCompleted)
        .animation(.easeInOut(duration: 0.4), value: self.viewModel.phase)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbar {
            self.closeToolbarItem
        }
        .accessibilityAction(.escape) { self.leave() }
        .alert(
            NSLocalizedString("common.error", comment: ""),
            isPresented: .constant(self.viewModel.errorMessage != nil)
        ) {
            Button(NSLocalizedString("common.ok", comment: "")) {
                self.viewModel.errorMessage = nil
            }
        } message: {
            if let error = viewModel.errorMessage {
                Text(error)
            }
        }
        .onAppear {
            // Nur das erste Erscheinen startet. Ein Player, der schon verschwunden war, ist
            // geschlossen (Tab-Wechsel beendet die Sitzung) und verlaesst sich; sonst tut ein
            // weiteres Erscheinen nichts — es darf eine laufende Meditation nicht anhalten.
            guard !self.hasAppeared else {
                if self.viewModel.isClosed {
                    self.onClose()
                }
                return
            }
            self.hasAppeared = true
            // Clear any stale completion marker so a new session starts fresh
            self.marker.clear()
            // iOS kennt fuer das Cover nur ein Bild: Es zaehlt die Darstellung beim Oeffnen. Spaetere
            // Wechsel, auch die beim Verlassen der App, erreichen den Sperrbildschirm nicht (ios-069).
            let lockScreenCover = self.backdrop.lockScreenCover(for: self.colorScheme)
            // Auto-Start: kein initialer Play-Tap. Die erste Phase (Vorbereitung, Start-Gong
            // oder laufende Meditation) steht fest, bevor das erste Bild erscheint — der Inhalt
            // kommt zusammen mit der Kulisse (ios-071). Der Ton der Meditation beginnt, sobald
            // Vorlauf und Laden beide fertig sind; das regelt das ViewModel.
            self.viewModel.startPlayback()
            // Eine schon einmal geoeffnete Meditation zeigt ihre Wellenform im ersten Bild.
            self.viewModel.showCachedWaveform()
            self.didKickOff = true
            Task {
                await self.viewModel.loadAudio(lockScreenCover: lockScreenCover)
            }
            // Fehlt die Wellenform noch (erstes Oeffnen), entsteht sie neben dem Ton — das darf
            // den Audio-Start nicht blockieren. Bis dahin und bei einem Fehler zeigt das Fenster
            // die schlichte Mittellinie, der Player bleibt nutzbar.
            Task {
                await self.viewModel.loadWaveform()
            }
        }
        .onDisappear {
            self.viewModel.cleanup()
        }
        .onChange(of: self.viewModel.completionEvent) { event in
            guard let event else {
                return
            }
            self.marker.record(event)
        }
        .toolbar(self.isZenMode ? .hidden : .visible, for: .tabBar)
        .animation(.easeInOut(duration: 0.35), value: self.isZenMode)
        .onChange(of: self.fileOpenHandler.shouldStopMeditation) { shouldStop in
            guard shouldStop
            else { return }
            self.viewModel.close()
            // An incoming file interrupts the session and takes us to the
            // import flow — the completion screen is done with (shared-080).
            // The library takes the player off its stack once the file has been read;
            // Closing it here first would break the stack (see `closePlayer()`).
            self.marker.clear()
        }
    }

    // MARK: Private

    /// Takes the player — and only the player — off the library's stack. `dismiss()` would close
    /// whatever page is on top by then, such as the editor of an arriving file.
    private let onClose: () -> Void
    @Environment(\.themeColors)
    private var theme
    @Environment(\.dynamicTypeSize)
    private var dynamicTypeSize
    @Environment(\.colorScheme)
    private var colorScheme
    @Environment(\.playerBackdrop)
    private var backdrop
    @EnvironmentObject private var fileOpenHandler: FileOpenHandler
    @StateObject private var viewModel: GuidedMeditationPlayerViewModel

    @SceneStorage("completion.completedAt")
    private var completedAtRaw: Double = 0
    @SceneStorage("completion.meditationId")
    private var meditationIdRaw: String = ""

    /// In `onAppear` gesetzt, direkt nach `startPlayback()` — vor dem ersten Bild. Der erste
    /// Durchlauf von `body` liegt davor; dort stuende noch die laufende Meditation mit
    /// Play-Knopf. So blitzt sie nicht auf, bevor die erste Phase greift.
    @State private var didKickOff = false

    /// `onAppear` kann mehrfach laufen; gestartet wird nur beim ersten Mal.
    @State private var hasAppeared = false

    /// Visible distance from the progress line to the remaining time. The touch area of the line
    /// reaches into it.
    private static let gapBelowProgressLine: CGFloat = 18

    /// Every transition of the persisted completion marker runs through here —
    /// including the dismissal of the in-place completion screen, which would
    /// otherwise leave the marker behind (shared-080 AK-2).
    private var marker: CompletionMarkerWriter {
        CompletionMarkerWriter(
            completedAt: self.$completedAtRaw,
            meditationId: self.$meditationIdRaw
        )
    }

    /// Leaves the player: ends a running meditation, or acknowledges the completion screen.
    /// Same way for the X, "Fertig" and the VoiceOver escape gesture.
    private func leave() {
        if self.viewModel.isCompleted {
            self.marker.dismissCompletionScreen { self.onClose() }
        } else {
            // Sofort schliessen: Waehrend die View noch hinausgleitet, darf weder der letzte
            // Tick der Vorbereitung noch das Ladeende die Meditation beginnen lassen.
            self.viewModel.close()
            self.onClose()
        }
    }

    /// On iOS 26 the toolbar puts a glass disc behind the X. In front of the light wall it would be
    /// the brightest spot on the screen, so it is switched off.
    @ToolbarContentBuilder private var closeToolbarItem: some ToolbarContent {
        let item = ToolbarItem(placement: .navigationBarLeading) {
            if !self.viewModel.isCompleted {
                Button { self.leave() } label: {
                    Image(systemName: "xmark")
                        .foregroundColor(self.theme.textSecondary)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("player.button.close")
                .accessibilityLabel("accessibility.backToLibrary")
            }
        }
        if #available(iOS 26, *) {
            item.sharedBackgroundVisibility(.hidden)
        } else {
            item
        }
    }

    private var isZenMode: Bool {
        self.viewModel.isZenMode
    }

    /// Large text may shrink further before it is cut off. At the lowest scale even the largest
    /// setting is still about as big as the standard one, so whatever fits there fits here.
    private var minimumTextScale: CGFloat {
        self.dynamicTypeSize.isAccessibilitySize ? 0.4 : 0.8
    }

    /// Lehrer + Titel — in beiden Phasen oben.
    private var titleBlock: some View {
        VStack(spacing: 8) {
            Text(self.viewModel.meditation.teacher)
                .textStyle(.bodyItalic, color: \.backdropAccent)
                .lineLimit(1)
                .minimumScaleFactor(self.minimumTextScale)
                .accessibilityLabel("guided_meditations.player.teacher")
                .accessibilityValue(self.viewModel.meditation.teacher)

            Text(self.viewModel.meditation.name)
                .textStyle(.title, color: \.textPrimary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(self.minimumTextScale)
                .accessibilityLabel("guided_meditations.player.title")
                .accessibilityValue(self.viewModel.meditation.name)
                .accessibilityAddTraits(.isHeader)
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
    }

    @ViewBuilder private var playerContent: some View {
        switch self.viewModel.phase {
        case .preRoll:
            self.preRollContent
                .transition(.opacity)
        case .playing:
            self.waveformContent
                .transition(.opacity)
        }
    }

    // MARK: Pre-Roll — calm ring until the meditation audio begins (shared-143)

    /// Calm view until the meditation audio begins: preparation countdown, then start gong
    /// and breath pause (empty ring) — no play button, no waveform, nothing to scrub.
    private var preRollContent: some View {
        PlayerStage(tabBarLeaves: self.isZenMode) {
            PreRollWallLayout {
                self.titleBlock
                GeometryReader { proxy in
                    self.preRollRing(diameter: min(proxy.size.height, proxy.size.width))
                        .frame(maxWidth: .infinity)
                }
            }
        } floor: {
            EmptyView()
        }
    }

    private func preRollRing(diameter: CGFloat) -> some View {
        PlayerRingView(phase: .preRoll, progress: self.viewModel.progress, outerSize: diameter) {
            if self.viewModel.isPreparing {
                self.countdownRingContent(ringDiameter: diameter)
                    .transition(.opacity)
            } else {
                self.startGongRingContent
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: self.viewModel.isPreparing)
    }

    /// Preparation: the remaining seconds inside the ring.
    private func countdownRingContent(ringDiameter: CGFloat) -> some View {
        VStack(spacing: 6) {
            DisplayNumeral(
                text: "\(self.viewModel.remainingCountdownSeconds)",
                containerDiameter: ringDiameter
            )
            .foregroundColor(self.theme.textPrimary)
            .accessibilityIdentifier("player.countdown")
            .accessibilityLabel(SecondWording.countdown(for: self.viewModel.remainingCountdownSeconds))

            Text("guided_meditations.player.preroll.label")
                .textStyle(.micro, color: \.backdropTextQuiet)
                .lineLimit(1)
                .minimumScaleFactor(0.4)
                .frame(maxWidth: ringDiameter * 0.6)
        }
    }

    /// Start gong and breath pause: the ring stays empty — no number, no text (shared-143).
    /// The invisible area tells VoiceOver that the meditation is still being prepared (same
    /// word as during the countdown) and lets UI tests find the phase.
    private var startGongRingContent: some View {
        Color.clear
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .accessibilityElement()
            .accessibilityLabel("guided_meditations.player.preroll.label")
            .accessibilityIdentifier("player.startGong")
    }

    // MARK: Playing — text and waveform in front of the wall, button on the floor

    private var waveformContent: some View {
        PlayerStage(tabBarLeaves: self.isZenMode) {
            PlayerWallLayout(lineOffset: PlayerProgressLine.touchHeight / 2) {
                self.titleBlock
                self.waveform
                VStack(spacing: Self.gapBelowProgressLine - PlayerProgressLine.touchHeight / 2) {
                    self.progressLine
                    self.timeLine
                        .padding(.horizontal, 24)
                }
            }
        } floor: {
            // Symbol und Label folgen derselben Eigenschaft — auch solange der Ton noch laedt
            WaveformTransportButton(isPlaying: self.viewModel.showsPauseButton) {
                self.viewModel.togglePlayPause()
            }
            .accessibilityLabel(self.viewModel.showsPauseButton
                ? "guided_meditations.player.pause"
                : "guided_meditations.player.play")
            .padding(.bottom, 10)
        }
    }

    private var waveform: some View {
        WaveformWindowView(viewModel: self.viewModel)
            .accessibilityElement()
            .accessibilityLabel("guided_meditations.player.scrub.a11y.label")
            .accessibilityValue(self.spokenPosition)
            .accessibilityAddTraits(.allowsDirectInteraction)
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: self.viewModel.skipForward()
                case .decrement: self.viewModel.skipBackward()
                @unknown default: break
                }
            }
    }

    private var progressLine: some View {
        PlayerProgressLine(progress: self.viewModel.displayProgress) { action in
            switch action {
            case let .jump(share): self.viewModel.seek(toFraction: share)
            case let .drag(share): self.viewModel.scrub(toFraction: share)
            case .drop: self.viewModel.endScrub()
            case .cancel: self.viewModel.cancelScrub()
            }
        }
        .accessibilityElement()
        .accessibilityLabel("guided_meditations.player.progressLine.a11y.label")
        .accessibilityValue(self.spokenPosition)
        .accessibilityIdentifier("player.progressLine")
        // Read-only for assistive technologies; the waveform above is the adjustable control.
        // The empty action keeps a VoiceOver double tap from becoming a tap on the middle; without
        // the removed trait it would make VoiceOver announce a button.
        .accessibilityAction {}
        .accessibilityRemoveTraits(.isButton)
        .accessibilityRespondsToUserInteraction(false)
    }

    /// Position and length of the playable range as VoiceOver reads them
    private var spokenPosition: String {
        String(
            format: NSLocalizedString("guided_meditations.player.livePosition.value", comment: ""),
            self.viewModel.formattedPosition,
            self.viewModel.formattedEffectiveDuration
        )
    }

    /// The remaining time in words, while dragging the exact position. The line keeps its full
    /// height when its text has to shrink, so nothing moves under the finger.
    private var timeLine: some View {
        ZStack {
            Text(verbatim: " ")
                .textStyle(.bodyItalic, color: \.backdropTextQuiet)
                .hidden()
            self.timeText
        }
    }

    @ViewBuilder private var timeText: some View {
        if self.viewModel.isDragging {
            Text(verbatim: [
                self.viewModel.formattedPosition,
                self.viewModel.formattedEffectiveDuration
            ].joined(separator: " / "))
                .textStyle(.bodyItalic, monospacedDigits: true, color: \.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(self.minimumTextScale)
                .accessibilityLabel(self.spokenPosition)
        } else {
            // VoiceOver reads the sentence as it stands: "noch 15 Minuten", "beendet".
            Text(RemainingTimeWording.text(for: self.viewModel.remainingLineState))
                .textStyle(.bodyItalic, color: \.backdropTextQuiet)
                .lineLimit(1)
                .minimumScaleFactor(self.minimumTextScale)
                .accessibilityIdentifier("player.text.remainingTime")
        }
    }
}
