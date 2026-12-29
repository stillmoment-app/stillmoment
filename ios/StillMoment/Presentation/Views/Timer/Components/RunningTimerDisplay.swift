//
//  RunningTimerDisplay.swift
//  Still Moment
//
//  Presentation Layer — Hauptphase des Timers: Zeit-Block oben, Mondphase
//  unten (shared-095).
//

import SwiftUI

/// Layout-Komponente fuer die laufende Sitzung: Zeit-Block oben, Mondphase darunter — beide im
/// Himmel der Kulisse, siehe `TimerSkyStage`.
///
/// Die Komponente liest die Anzeige-Werte vom uebergeordneten View und
/// ist rein praesentational.
struct RunningTimerDisplay: View {
    // MARK: Internal

    let progress: Double
    let remainingTimeText: String
    let durationLabel: String
    let accessibilityTimeValue: String
    let reduceMotion: Bool

    var body: some View {
        TimerSkyStage(diameter: TimerSkyArrangement.moonDiameter(screenHeight:)) { moonDiameter in
            self.textColumn(moonDiameter: moonDiameter)
        } round: { moonDiameter in
            MoonPhaseView(
                progress: self.progress,
                reduceMotion: self.reduceMotion,
                outerSize: moonDiameter
            )
        }
    }

    // MARK: Private

    @Environment(\.themeColors)
    private var theme

    private func textColumn(moonDiameter: CGFloat) -> some View {
        VStack(spacing: 0) {
            Text("timer.running.remaining", bundle: .main)
                .textStyle(.eyebrow, color: \.backdropTextSmall)
                .accessibilityHidden(true)

            DisplayNumeral(text: self.remainingTimeText, containerDiameter: moonDiameter)
                .foregroundColor(self.theme.textPrimary)
                .padding(.top, 6)
                .accessibilityIdentifier("timer.display.time")
                .accessibilityLabel("guided_meditations.player.remainingTime")
                .accessibilityValue(self.accessibilityTimeValue)

            Text(self.durationLabel)
                .textStyle(.caption, color: \.backdropTextSmall)
                .padding(.top, 12)
                .accessibilityHidden(true)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 24)
    }
}

// MARK: - Previews

#if DEBUG
private func previewDisplay(progress: Double, remaining: String, colorScheme: ColorScheme) -> some View {
    RunningTimerDisplay(
        progress: progress,
        remainingTimeText: remaining,
        durationLabel: "von 10 Minuten",
        accessibilityTimeValue: remaining,
        reduceMotion: false
    )
    .background(BackdropView(picture: TimerBackdrop.standard.picture))
    .environment(\.themeColors, .resolve(colorScheme: colorScheme))
    .preferredColorScheme(colorScheme)
}

@available(iOS 17.0, *)
#Preview("Running — Start (Dark)") {
    previewDisplay(progress: 0, remaining: "10:00", colorScheme: .dark)
}

@available(iOS 17.0, *)
#Preview("Running — Halbzeit (Light)") {
    previewDisplay(progress: 0.5, remaining: "05:00", colorScheme: .light)
}

@available(iOS 17.0, *)
#Preview("Running — Ende (Light)") {
    previewDisplay(progress: 1, remaining: "00:00", colorScheme: .light)
}
#endif
