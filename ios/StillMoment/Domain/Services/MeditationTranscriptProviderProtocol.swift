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

    /// Holt nach: liest die gespeicherte Bibliothek, und was noch keinen Text hat, wird nach
    /// und nach erkannt. Kehrt sofort zurueck.
    ///
    /// Einmal beim Start der App und nach jeder gespeicherten Aenderung der Bibliothek (Import,
    /// Bearbeiten, Umstellung) — erst nachdem die Aenderung gespeichert ist, denn gelesen wird
    /// der gespeicherte Stand.
    ///
    /// Loescht nie: eine Meditation, die in der Bibliothek fehlt oder sich nicht lesen laesst,
    /// behaelt ihren gespeicherten Text.
    func catchUp()

    /// Loescht den gespeicherten Text einer Meditation — der einzige Weg, einen Text zu entfernen.
    func remove(id: UUID)
}
