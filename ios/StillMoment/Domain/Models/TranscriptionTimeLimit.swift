//
//  TranscriptionTimeLimit.swift
//  Still Moment
//
//  Domain Model - Die Zeitgrenze eines Erkennungslaufs (ios-067)
//

import Foundation

/// Die Zeitgrenze eines Erkennungslaufs: so viele Sekunden Audio ab dem Beginn des ersten
/// erkannten Sprechens — nicht ab dem Anfang der Datei.
///
/// Viele Meditationen beginnen mit Musik oder Stille. Zaehlte die Grenze ab dem Dateianfang,
/// bliebe das Antesten einer Sprache bei einem langen Vorspann leer und sagte nichts aus.
struct TranscriptionTimeLimit: Equatable {
    // MARK: Lifecycle

    /// - Parameter seconds: Laenge des Laufs ab dem ersten Wort; `nil` heisst ohne Grenze.
    init(seconds: TimeInterval?) {
        self.seconds = seconds
    }

    // MARK: Internal

    /// Ob die Grenze erreicht ist — danach gehoert nichts mehr zum Lauf.
    private(set) var isReached = false

    /// Ob ein erkanntes Stueck Sprechen noch zum Lauf gehoert. Das erste Stueck setzt den
    /// Beginn; ein Stueck, das ueber die Grenze reicht, ist das letzte.
    ///
    /// - Parameters:
    ///   - start: Beginn des Stuecks in Sekunden ab Dateianfang.
    ///   - end: Ende des Stuecks in Sekunden ab Dateianfang.
    mutating func admits(speechFrom start: TimeInterval, to end: TimeInterval) -> Bool {
        guard let seconds = self.seconds else {
            return true
        }
        let limit = (self.firstSpeechStart ?? start) + seconds
        self.firstSpeechStart = self.firstSpeechStart ?? start
        guard start < limit else {
            self.isReached = true
            return false
        }
        if end >= limit {
            self.isReached = true
        }
        return true
    }

    // MARK: Private

    private let seconds: TimeInterval?
    private var firstSpeechStart: TimeInterval?
}
