//
//  TranscriptionState.swift
//  Still Moment
//
//  Domain Model - Wie weit die Erkennung einer Meditation ist (ios-067)
//

import Foundation

/// Wie weit die Erkennung des gesprochenen Texts einer Meditation ist.
enum TranscriptionState: Equatable {
    /// Noch zu erkennen; `attempts` zaehlt die bisherigen Fehlversuche.
    case open(attempts: Int)
    /// Erkannt, mit gewaehlter Sprache und der Sicherheit je angetesteter Sprache.
    case done(language: TranscriptLanguage, probes: [TranscriptProbe])
    /// Aufgegeben nach zu vielen Fehlversuchen.
    case failed
    /// Uebersprungen, weil die Audiodatei nicht auffindbar ist.
    case skipped
}
