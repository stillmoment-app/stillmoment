//
//  ThemeColors+Palettes.swift
//  Still Moment
//
//  Presentation Layer - Concrete color values for the single theme in light + dark mode.
//
//  All colors are inline RGB (sRGB color space). The dark values match the
//  "Kerzenschein 2.0" handover (shared-094); the light values are an experiment:
//  - Light: Ruhiges Papier — fast einfarbiger Sandgrund, dunkle Tinte, sattes Terrakotta.
//  - Dark: Lifted Warm — warm card lift gegen alle drei Gradient-Stops, warmer Border.
//

import SwiftUI

extension ThemeColors {
    /// Ruhiges Papier — fast einfarbiger Sandgrund; Karten und Akzent tragen die Farbe.
    static let light = ThemeColors(
        // textPrimary #2B1A12 — dunkle warme Tinte
        textPrimary: Color(red: 0.169, green: 0.102, blue: 0.071),
        // textSecondary #6B5146 — gedecktes Erdbraun
        textSecondary: Color(red: 0.420, green: 0.318, blue: 0.275),
        // textOnInteractive #FFFDF9 (= cardBackground)
        textOnInteractive: Color(red: 1.000, green: 0.992, blue: 0.976),
        // interactive #A83F27 — sattes Terrakotta
        interactive: Color(red: 0.659, green: 0.247, blue: 0.153),
        // progress = interactive
        progress: Color(red: 0.659, green: 0.247, blue: 0.153),
        controlTrack: Color(red: 0.580, green: 0.490, blue: 0.435),
        // backgroundPrimary #F9F1E4 — helles Papier
        backgroundPrimary: Color(red: 0.976, green: 0.945, blue: 0.894),
        // backgroundSecondary #F5E3CC
        backgroundSecondary: Color(red: 0.961, green: 0.890, blue: 0.800),
        // cardBackground #FFFDF9 — fast weiss, traegt den Lift
        cardBackground: Color(red: 1.000, green: 0.992, blue: 0.976),
        // cardBorder rgba(70, 40, 25, 0.10)
        cardBorder: Color(red: 70 / 255, green: 40 / 255, blue: 25 / 255, opacity: 0.10),
        // ringTrack #DCCBB8
        ringTrack: Color(red: 0.863, green: 0.796, blue: 0.722),
        // accentBackground #EBC6A0 — warmer Sand, unterer Stop des Verlaufs
        accentBackground: Color(red: 0.922, green: 0.776, blue: 0.627),
        // divider rgba(70, 40, 25, 0.14)
        divider: Color(red: 70 / 255, green: 40 / 255, blue: 25 / 255, opacity: 0.14),
        // playGradientTop #C2553A
        playGradientTop: Color(red: 0.761, green: 0.333, blue: 0.227),
        // playGradientBot #9A3620
        playGradientBot: Color(red: 0.604, green: 0.212, blue: 0.125),
        // cardShadow rgba(70, 40, 25, 0.08)
        cardShadow: Color(red: 70 / 255, green: 40 / 255, blue: 25 / 255, opacity: 0.08),
        error: Color(red: 0.729, green: 0.102, blue: 0.102),
        // playheadAccent #5E7A6B — tiefes Sage, lesbar auf hellem Grund
        playheadAccent: Color(red: 0.369, green: 0.478, blue: 0.420),
        // playheadAccentHi #7FA08E
        playheadAccentHi: Color(red: 0.498, green: 0.627, blue: 0.557),
        // backdropAccent #7E3A2D — traegt kleine Schrift vor der hellen Wand
        backdropAccent: Color(red: 0.494, green: 0.227, blue: 0.176),
        // backdropTextSmall #7E3A2D (= backdropAccent)
        backdropTextSmall: Color(red: 0.494, green: 0.227, blue: 0.176),
        // nowPoint #5A2519 — dunkles Kupferrot, dunkler als die gespielten Balken
        nowPoint: Color(red: 0.353, green: 0.145, blue: 0.098),
        // nowPointGlow rgba(184, 95, 70, 0.40)
        nowPointGlow: Color(red: 184 / 255, green: 95 / 255, blue: 70 / 255, opacity: 0.40),
        // sectionHeading #2B1A12 (= textPrimary) — die leichte Serifenschrift braucht die volle Tinte
        sectionHeading: Color(red: 0.169, green: 0.102, blue: 0.071),
        inactiveRowOpacity: 0.78
    )

    /// Lifted Warm — Karten heben sich gegen alle drei Gradient-Stops,
    /// warmer Border statt neutraler Edge.
    static let dark = ThemeColors(
        // textPrimary #E5DCCD (unchanged)
        textPrimary: Color(red: 0.898, green: 0.863, blue: 0.804),
        // textSecondary #A68A80 (unchanged)
        textSecondary: Color(red: 0.651, green: 0.541, blue: 0.502),
        // textOnInteractive #1A100C (unchanged)
        textOnInteractive: Color(red: 0.102, green: 0.063, blue: 0.047),
        // interactive #C77D63 (unchanged)
        interactive: Color(red: 0.780, green: 0.490, blue: 0.388),
        progress: Color(red: 0.780, green: 0.490, blue: 0.388),
        controlTrack: Color(red: 0.510, green: 0.412, blue: 0.376),
        // backgroundPrimary #1A100C (unchanged)
        backgroundPrimary: Color(red: 0.102, green: 0.063, blue: 0.047),
        // backgroundSecondary #321F19 (unchanged)
        backgroundSecondary: Color(red: 0.196, green: 0.122, blue: 0.098),
        // cardBackground #2E211A — warm, lifted (NEU)
        cardBackground: Color(red: 0.180, green: 0.129, blue: 0.102),
        // cardBorder #4E382C — warm (NEU)
        cardBorder: Color(red: 0.306, green: 0.220, blue: 0.173),
        ringTrack: Color(red: 0.632, green: 0.377, blue: 0.307),
        // accentBackground #5D3A2F (unchanged)
        accentBackground: Color(red: 0.365, green: 0.227, blue: 0.184),
        // divider rgba(242, 228, 211, 0.10) — verstaerkter Trenner
        divider: Color(red: 242 / 255, green: 228 / 255, blue: 211 / 255, opacity: 0.10),
        // playGradientTop #D68A6E
        playGradientTop: Color(red: 0.839, green: 0.541, blue: 0.431),
        // playGradientBot #B06A4F
        playGradientBot: Color(red: 0.690, green: 0.416, blue: 0.310),
        // cardShadow .clear — Dark Mode nutzt Border-Strategie statt Shadow
        cardShadow: .clear,
        error: Color(red: 0.878, green: 0.380, blue: 0.318),
        // playheadAccent #8AA896 — Sage aus dem Handoff
        playheadAccent: Color(red: 0.541, green: 0.659, blue: 0.588),
        // playheadAccentHi #A7C2B1
        playheadAccentHi: Color(red: 0.655, green: 0.761, blue: 0.694),
        // backdropAccent #D68A6E (= playGradientTop)
        backdropAccent: Color(red: 0.839, green: 0.541, blue: 0.431),
        // backdropTextSmall #A68A80 (= textSecondary)
        backdropTextSmall: Color(red: 0.651, green: 0.541, blue: 0.502),
        // nowPoint #FFE3C2 — warmes Kerzenlicht
        nowPoint: Color(red: 1.000, green: 0.890, blue: 0.761),
        // nowPointGlow rgba(255, 214, 170, 0.60)
        nowPointGlow: Color(red: 255 / 255, green: 214 / 255, blue: 170 / 255, opacity: 0.60),
        // sectionHeading #A68A80 (= textSecondary)
        sectionHeading: Color(red: 0.651, green: 0.541, blue: 0.502),
        inactiveRowOpacity: 0.45
    )
}
