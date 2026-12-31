//
//  ThemeColors.swift
//  Still Moment
//
//  Presentation Layer - Resolved color values for the active theme.
//
//  Views read colors via @Environment(\.themeColors). This enables
//  SwiftUI's observation system to re-render when the theme changes,
//  unlike static Color properties which are not reactive.
//

import SwiftUI

struct ThemeColors: Equatable, Hashable {
    // MARK: - Text Colors

    let textPrimary: Color
    let textSecondary: Color
    let textOnInteractive: Color

    // MARK: - Interactive Colors

    let interactive: Color
    let progress: Color
    let controlTrack: Color

    // MARK: - Background Colors

    let backgroundPrimary: Color
    let backgroundSecondary: Color
    let cardBackground: Color
    let cardBorder: Color
    let ringTrack: Color
    let accentBackground: Color

    // MARK: - Refinement Tokens (shared-094)

    /// Trennlinien-Farbe in warmer Akzent-Familie. Gleichzeitig Quelle fuer
    /// `settingsDivider` und `listRowSeparatorTint` zwischen mehreren Tracks
    /// derselben Lehrerin. Light: warmer Kupfer-Hauch, Dark: helles Cream
    /// mit niedriger Opacity.
    let divider: Color

    /// Oberer Stop des vertikalen Verlaufs auf dem plastischen Play-Button.
    let playGradientTop: Color

    /// Unterer Stop des vertikalen Verlaufs auf dem plastischen Play-Button.
    let playGradientBot: Color

    /// Schatten unter gehobenen Capsule-Pillen und Karten in Light Mode.
    /// In Dark Mode `.clear` — dort traegt die Karte stattdessen einen
    /// `cardBorder`-Stroke (Border-Strategie), weil Shadows auf dunklem
    /// Hintergrund keinen sichtbaren Effekt haben.
    let cardShadow: Color

    // MARK: - Feedback Colors

    let error: Color

    // MARK: - Trim Editor Tokens (shared-107)

    /// Sage-Akzent der Abspielposition im Trim-Editor. Bewusst eine ANDERE
    /// Farbfamilie als `interactive` (Kupfer), damit Playhead und Trim-Marken
    /// auf der Spur nie verwechselbar sind (handoff "touch-robuste Punkt-Bedienung").
    let playheadAccent: Color

    /// Helle Variante des Sage-Akzents — oberer Gradient-Stop des Greifers,
    /// Playhead-Linie und Hintergrund der Zeit-Blase beim Ziehen.
    let playheadAccentHi: Color

    /// Text auf der hellen Sage-Blase. Fester dunkler Tannen-Ton — auf beiden
    /// Paletten liegt die Blase im hellen Sage, der Kontrast bleibt gleich.
    var textOnPlayhead: Color {
        Color(red: 0.075, green: 0.145, blue: 0.110)
    }

    /// Zarte Sage-Bahn in der Playhead-Lane.
    var playheadTrack: Color {
        self.playheadAccent.opacity(0.18)
    }

    // MARK: - Backdrop Tokens (ios-068, ios-073)

    /// Akzent vor der Kulisse. Player: Lehrer, gespielter Teil von Fortschrittslinie und
    /// Wellenform. Timer: Moduszeile der Vorbereitung.
    /// Hell dunkler, dunkel heller als `interactive`: Die Wand im Bild liegt naeher am Akzent
    /// als der Farbverlauf der App.
    let backdropAccent: Color

    /// Kleine Schrift und Schliessen-Knopf vor dem Himmel des laufenden Timers. Hell so dunkel
    /// wie `backdropAccent`, weil `textSecondary` vor dem hellen Himmel zu schwach ist.
    let backdropTextSmall: Color

    /// Lichtpunkt, der in der Wellenform die Gegenwart markiert. Hell bewusst dunkel —
    /// ein heller Punkt verschwindet vor der hellen Wand.
    let nowPoint: Color

    /// Weicher Schein um den Lichtpunkt; enthaelt schon seine staerkste Deckkraft.
    let nowPointGlow: Color

    // MARK: - Abstufung

    /// Ueberschriften der Abschnitte in Einstellungen und Nachweisen. Hell dunkler als
    /// `textSecondary`: Die leichte Serifenschrift wirkt auf hellem Grund sonst blass.
    let sectionHeading: Color

    /// Deckkraft abgeschalteter Zeilen der Timer-Einstellungen. Hell hoeher, weil
    /// abgeschwaechter Text auf hellem Grund schneller unlesbar wird als auf dunklem.
    let inactiveRowOpacity: Double

    /// Farbe des Schleiers. Stellen und Deckkraefte traegt die Kulisse (`BackdropPicture`).
    var backdropScrim: Color {
        self.backgroundPrimary
    }

    /// Leiserer Text vor der Kulisse: Restzeit und das Wort unter dem Countdown.
    var backdropTextQuiet: Color {
        self.textPrimary.opacity(0.90)
    }

    /// Kommende Balken der Wellenform und die Ersatzlinie ohne Wellenform.
    var waveUpcoming: Color {
        self.textPrimary.opacity(0.65)
    }

    /// Bahn der Fortschrittslinie.
    var progressLineTrack: Color {
        self.textPrimary.opacity(0.65)
    }

    /// Ring der Vorbereitung vor der Kulisse.
    var preRollRing: Color {
        self.backdropAccent.opacity(0.9)
    }

    /// Flaeche des Glas-Knopfs. In beiden Paletten dunkel, weil der Knopf in beiden
    /// Fassungen des Raumbildes auf dunklem Holz liegt.
    var glassFill: Color {
        Self.dark.backgroundPrimary.opacity(0.45)
    }

    var glassBorder: Color {
        Self.dark.textPrimary.opacity(0.50)
    }

    var glassSymbol: Color {
        Self.dark.textPrimary
    }

    // MARK: - Gradient

    var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [self.backgroundPrimary, self.backgroundSecondary, self.accentBackground],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    // MARK: - Banner Tokens (shared-039b)

    /// Akzent-getoenter Hintergrund fuer Banner-Karten im Quellen-Sheet.
    var accentBannerBackground: Color {
        self.interactive.opacity(0.10)
    }

    /// Akzent-getoenter Border fuer Banner-Karten im Quellen-Sheet.
    var accentBannerBorder: Color {
        self.interactive.opacity(0.28)
    }

    /// Akzent-getoenter Hintergrund fuer kreisrunde Icon-Bubbles
    /// (Banner-Icon links, Step-Number-Badge in Anleitungen).
    var accentBubbleBackground: Color {
        self.interactive.opacity(0.18)
    }

    // MARK: - Breath Dial Tokens (shared-086)

    /// Aktiv-Bogen des Atemkreis-Pickers. Identisch mit `interactive`,
    /// damit der Atemkreis dieselbe Akzentfarbe wie Buttons traegt — bekommt
    /// einen eigenen semantischen Namen, damit der Wert spaeter pro Palette
    /// feinjustiert werden kann ohne den View anzufassen.
    var dialActiveArc: Color {
        self.interactive
    }

    // MARK: - TabBar Tokens (shared-094)

    /// Hintergrundfarbe der TabBar. Aktuell identisch mit `cardBackground` —
    /// die TabBar liegt visuell auf derselben Materialschicht wie eine
    /// gehobene Karte. Eigener Name, damit die TabBar bei kuenftigen
    /// Refinements ohne View-Eingriff feinjustiert werden kann.
    var tabBarBackground: Color {
        self.cardBackground
    }

    // MARK: - Settings List Tokens (shared-089)

    /// Trennlinien-Farbe fuer die flache Settings-Liste auf dem Idle-Screen.
    /// Alias auf `divider` — Settings-Trenner und Library-Track-Trenner sollen
    /// denselben Hue/Helligkeitseindruck haben.
    var settingsDivider: Color {
        self.divider
    }

    /// Akzent fuer den Wert-Text rechts in der Listenzeile. Identisch mit
    /// `interactive`, aber unter eigenem Namen, damit der Wert spaeter pro
    /// Palette feinjustiert werden kann ohne View-Eingriffe (analog zu
    /// `dialActiveArc`).
    var settingsValueAccent: Color {
        self.interactive
    }
}

// MARK: - Theme Resolution

extension ThemeColors {
    static func resolve(colorScheme: ColorScheme) -> ThemeColors {
        colorScheme == .dark ? .dark : .light
    }
}

// MARK: - Environment Key

private struct ThemeColorsKey: EnvironmentKey {
    static let defaultValue: ThemeColors = .light
}

extension EnvironmentValues {
    var themeColors: ThemeColors {
        get { self[ThemeColorsKey.self] }
        set { self[ThemeColorsKey.self] = newValue }
    }
}
