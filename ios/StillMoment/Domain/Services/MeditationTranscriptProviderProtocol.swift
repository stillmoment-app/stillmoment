//
//  MeditationTranscriptProviderProtocol.swift
//  Still Moment
//
//  Domain Service Protocol - Gesprochener Text der Bibliothek (ios-067)
//

import Combine
import Foundation

/// Haelt den gesprochenen Text der Meditationen bereit und sorgt dafuer, dass er entsteht.
///
/// Wo das Geraet keine Erkennung kann, bleibt die Momentaufnahme leer (oder bei dem, was
/// frueher erkannt wurde) — die Aufrufer merken davon nichts.
@MainActor
protocol MeditationTranscriptProviderProtocol: AnyObject {
    /// Die aktuelle Momentaufnahme: liefert beim Abonnieren sofort den letzten Stand und
    /// danach jede Aenderung.
    var snapshotPublisher: AnyPublisher<TranscriptSnapshot, Never> { get }

    /// Meldet die aktuelle Bibliothek: was noch keinen Text hat, wird nach und nach erkannt.
    /// Deckt Import und Nachholen ab. Kehrt sofort zurueck.
    ///
    /// Loescht nie: eine Meditation, die in `library` fehlt, behaelt ihren gespeicherten Text.
    func keepTranscribed(_ library: [GuidedMeditation])

    /// Loescht den gespeicherten Text einer Meditation — der einzige Weg, einen Text zu entfernen.
    func remove(id: UUID)
}
