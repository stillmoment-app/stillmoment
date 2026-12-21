//
//  TranscriptLanguageChoice.swift
//  Still Moment
//
//  Domain Service - Welche Sprache fuer eine Meditation gewaehlt wird (ios-067)
//

import Foundation

/// Waehlt aus den angetesteten Sprachen die, in der die ganze Meditation erkannt wird.
///
/// Bewusst eine einzige kleine Regel: sie wird nach Geraetetests nachgestellt.
enum TranscriptLanguageChoice {
    /// Die Sprachen, die das Geraet erkennen kann, in der Reihenfolge, in der angetestet wird.
    ///
    /// Sprachen, deren Sprachmodell noch fehlt, kommen zuerst: laesst sich das Modell nicht
    /// laden, zeigt sich das, bevor eine andere Sprache umsonst angetestet wurde. Unter
    /// Sprachen mit gleicher Verfuegbarkeit steht die Sprache der App vorn.
    static func probeOrder(
        appLanguage: TranscriptLanguage,
        availabilities: [TranscriptLanguage: TranscriptionAvailability]
    ) -> [TranscriptLanguage] {
        let candidates = TranscriptLanguage.candidates(appLanguageFirst: appLanguage)
        return candidates.filter { availabilities[$0] == .languageModelMissing }
            + candidates.filter { availabilities[$0] == .ready }
    }

    /// Die sicherer erkannte Sprache gewinnt, bei Gleichstand die Sprache der App.
    /// Wurde nur eine Sprache angetestet, wird sie genommen.
    ///
    /// - Returns: `nil`, wenn keine Sprache angetestet wurde.
    static func language(for probes: [TranscriptProbe], appLanguage: TranscriptLanguage) -> TranscriptLanguage? {
        guard let best = probes.map(\.confidence).max() else {
            return nil
        }
        let winners = probes.filter { $0.confidence == best }.map(\.language)
        return winners.contains(appLanguage) ? appLanguage : winners.first
    }
}
