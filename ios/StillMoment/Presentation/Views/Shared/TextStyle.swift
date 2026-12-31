//
//  TextStyle.swift
//  Still Moment
//
//  Presentation Layer — Typography 2.1 (Quelle: handoffs/Typografie 2.1 - Plan.html)
//
//  10 Tokens, jedes an eine Dynamic-Type-Basis gebunden. Custom-Fonts skalieren ueber
//  `Font.custom(_:size:relativeTo:)` mit den System-Einstellungen mit.
//  Ausnahme: `.display` ist container-relativ — siehe `DisplayNumeral`.
//

import SwiftUI

/// Die zehn Tokens des Typografie-Systems.
///
/// Reihenfolge folgt der Plan-Tabelle (Display → Eyebrow). Jede Rolle bindet eine
/// Schriftfamilie + ein Gewicht + eine Dynamic-Type-Basis. Italic ist eine eigene
/// Rolle (`.bodyItalic`), kein orthogonaler Modifier.
enum TextStyle: CaseIterable {
    /// Container-relativ — Timer-Countdown, Dial-Value. Siehe `DisplayNumeral`.
    case display
    /// Newsreader Light, .largeTitle-Basis — Player-Track-Title, Cover-Headlines.
    case title
    /// Newsreader Light, .title-Basis — Screen-Header (Large-Title, Inline-NavBar).
    case screenTitle
    /// Newsreader Light, auf hellem Grund Regular, .title3-Basis — List-Section-Title, Dialog-Title.
    case section
    /// Geist Regular, .body-Basis — Standardtext, List-Row-Title, Settings-Label.
    case body
    /// Geist Medium, .body-Basis — primaere CTAs, Tab-Bar-aktiv, List-Action-Label.
    case bodyEmphasis
    /// Newsreader Italic, .body-Basis — Lehrer-Name, Eigennamen, Akzent (`<em>`).
    case bodyItalic
    /// Geist Regular, .subheadline-Basis — List-Subtitle, Settings-Description.
    case caption
    /// Geist Regular, .caption2-Basis — Timestamps, Units, Card-Labels.
    case micro
    /// Geist Regular UPPER tracked, .caption2-Basis — Tracked-Caps-Labels, Section-Eyebrows.
    case eyebrow

    // MARK: - Dynamic-Type-Basis

    /// iOS-TextStyle, an die der Token via `UIFontMetrics` gebunden ist. Bestimmt
    /// die Skalierungsachse fuer Dynamic Type.
    var textStyle: Font.TextStyle {
        switch self {
        case .display,
             .title:
            .largeTitle
        case .screenTitle:
            .title
        case .section:
            .title3
        case .body,
             .bodyEmphasis,
             .bodyItalic:
            .body
        case .caption:
            .subheadline
        case .micro,
             .eyebrow:
            .caption2
        }
    }

    // MARK: - Base Size

    /// Basis-Groesse bei Dynamic-Type-Einstellung "Large" (Default, AX aus).
    /// `Font.custom(_:size:relativeTo:)` skaliert davon ausgehend.
    /// Bei `.display` wird dieser Wert ueberschrieben — Container berechnet selbst.
    var baseSize: CGFloat {
        switch self {
        case .display: 88
        case .title: 30
        case .screenTitle: 26
        case .section: 20
        case .body,
             .bodyEmphasis,
             .bodyItalic: 17
        case .caption: 14
        case .micro,
             .eyebrow: 11
        }
    }

    // MARK: - Tracking

    /// Letter-Spacing in pt @ Basis-Groesse. Default 0 — nur Rollen mit bewusstem
    /// Tracking-Bedarf weichen ab.
    /// `.eyebrow`: 2.4 pt = ~0.22em @ 11pt (tracked caps).
    /// `.title` / `.screenTitle`: -0.4 (leicht enger fuer grosse Display-Buchstaben).
    var tracking: CGFloat {
        switch self {
        case .title,
             .screenTitle: -0.4
        case .eyebrow: 2.4
        default: 0
        }
    }

    // MARK: - Uppercase

    /// Nur `.eyebrow` ist tracked caps. Wird ueber `.textCase(.uppercase)` gesetzt.
    var uppercase: Bool {
        self == .eyebrow
    }

    // MARK: - Schnitt

    /// PostScript-Name des Schnitts, in dem der Token gerendert wird. Newsreader heisst im
    /// Bundle `Newsreader16pt-*` (16pt-Optical-Size-Variante), Geist schlicht `Geist-*`.
    ///
    /// Bei „Fetter Text" in den Bedienungshilfen ist es der naechstschwerere Schnitt, analog
    /// zu Apples System-Schrift. Kursiv bleibt kursiv: Einen fetteren Schnitt gibt es im
    /// Bundle nicht.
    func effectiveFontName(legibility: LegibilityWeight?, colorScheme: ColorScheme) -> String {
        let cut = self.baseCut(colorScheme: colorScheme)
        return (legibility == .bold ? cut.heavier : cut).rawValue
    }

    /// `.section` steht auf hellem Grund in Regular: Duenne dunkle Striche wirken auf Hell
    /// schmaler als helle auf Dunkel, die kleine Ueberschrift wird sonst blass.
    private func baseCut(colorScheme: ColorScheme) -> FontCut {
        switch self {
        case .display,
             .title,
             .screenTitle:
            .newsreaderLight
        case .section:
            colorScheme == .light ? .newsreaderRegular : .newsreaderLight
        case .body,
             .caption,
             .micro,
             .eyebrow:
            .geistRegular
        case .bodyEmphasis:
            .geistMedium
        case .bodyItalic:
            .newsreaderItalic
        }
    }
}

/// Die Schnitte im Bundle, benannt nach ihrem PostScript-Namen.
private enum FontCut: String {
    case newsreaderLight = "Newsreader16pt-Light"
    case newsreaderRegular = "Newsreader16pt-Regular"
    case newsreaderMedium = "Newsreader16pt-Medium"
    case newsreaderItalic = "Newsreader16pt-Italic"
    case geistRegular = "Geist-Regular"
    case geistMedium = "Geist-Medium"
    case geistSemiBold = "Geist-SemiBold"

    /// Der naechstschwerere Schnitt derselben Schrift; ohne einen solchen derselbe.
    var heavier: FontCut {
        switch self {
        case .newsreaderLight: .newsreaderRegular
        case .newsreaderRegular,
             .newsreaderMedium: .newsreaderMedium
        case .newsreaderItalic: .newsreaderItalic
        case .geistRegular: .geistMedium
        case .geistMedium,
             .geistSemiBold: .geistSemiBold
        }
    }
}
