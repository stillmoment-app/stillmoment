//
//  RemainingTimeWording.swift
//  Still Moment
//
//  Presentation Layer - Wortlaut der Restzeit im Player (ios-068).
//
//  „noch 12 Minuten" / „12 minutes left". Ob Minuten oder Sekunden zaehlen, entscheidet
//  `RemainingTimeInWords`; Einzahl und Mehrzahl waehlt die `Localizable.stringsdict`.
//  Gegenstueck zu `MinuteWording` und `SecondWording`.
//

import Foundation

enum RemainingTimeWording {
    /// Satz unter der Meditation: die Restzeit oder „beendet".
    static func text(for state: RemainingLineState, bundle: Bundle = .main) -> String {
        switch state {
        case let .remaining(.minutes(minutes)):
            self.format("guided_meditations.player.remaining.minutes", count: minutes, bundle: bundle)
        case let .remaining(.seconds(seconds)):
            self.format("guided_meditations.player.remaining.seconds", count: seconds, bundle: bundle)
        case .finished:
            bundle.localizedString(forKey: "guided_meditations.player.remaining.finished", value: nil, table: nil)
        }
    }

    private static func format(_ key: String, count: Int, bundle: Bundle) -> String {
        String.localizedStringWithFormat(
            bundle.localizedString(forKey: key, value: nil, table: nil),
            count
        )
    }
}
