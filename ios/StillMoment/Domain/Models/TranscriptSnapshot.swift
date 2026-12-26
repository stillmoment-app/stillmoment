//
//  TranscriptSnapshot.swift
//  Still Moment
//
//  Domain Model - Der gesprochene Text der Bibliothek, wie ihn die Suche sieht (ios-067)
//

import Foundation

/// Momentaufnahme des gesprochenen Texts aller Meditationen, die bereits erkannt sind.
///
/// Fehlt eine Meditation, gibt es (noch) keinen Text fuer sie — die Suche verhaelt sich
/// fuer sie wie ohne das Feature.
struct TranscriptSnapshot: Equatable {
    // MARK: Lifecycle

    init(spokenTexts: [UUID: SpokenText] = [:], states: [UUID: TranscriptionState] = [:]) {
        self.spokenTexts = spokenTexts
        self.states = states
    }

    // MARK: Internal

    /// Kein einziger erkannter Text — der Zustand auf Geraeten ohne Unterstuetzung.
    static let empty = TranscriptSnapshot()

    /// Gesprochener Text je Meditation.
    let spokenTexts: [UUID: SpokenText]

    /// Wie weit die Erkennung je Meditation ist. Fehlt eine Meditation, wurde sie noch
    /// nicht angefasst.
    let states: [UUID: TranscriptionState]
}
