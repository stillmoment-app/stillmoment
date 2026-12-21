//
//  TranscriptionServiceProtocol.swift
//  Still Moment
//
//  Domain Service Protocol - Erkennung des gesprochenen Texts einer Audiodatei (ios-067)
//

import Foundation

/// Ob das Geraet eine Sprache erkennen kann. Wird vor jedem Auftrag neu erfragt und nie gespeichert.
enum TranscriptionAvailability: Equatable {
    /// Geraet oder iOS-Version koennen diese Sprache nicht erkennen.
    case never
    /// Die Sprache wird unterstuetzt, ihr Sprachmodell ist aber noch nicht geladen.
    case languageModelMissing
    /// Es kann sofort erkannt werden.
    case ready
}

/// Fehler der Erkennung, die kein Fehlversuch sind.
enum TranscriptionError: Error, LocalizedError, Equatable {
    /// Das Sprachmodell ist (noch) nicht da — spaeter noch einmal versuchen.
    case languageModelUnavailable

    // MARK: Internal

    var errorDescription: String? {
        switch self {
        case .languageModelUnavailable:
            "The language model for speech recognition is not available yet."
        }
    }
}

/// Das Ergebnis eines Erkennungslaufs in einer Sprache.
struct TranscriptionResult: Equatable {
    let segments: [TranscriptSegment]
    /// Mittlere Sicherheit der Erkennung ueber den erkannten Teil (0…1).
    let meanConfidence: Double
}

/// Erkennt den gesprochenen Text einer Audiodatei auf dem Geraet.
///
/// "Nicht jetzt" melden `TranscriptionError.languageModelUnavailable` und `CancellationError`;
/// jeder andere Fehler gilt als Fehlversuch fuer diese Datei.
protocol TranscriptionServiceProtocol: AnyObject {
    /// Ob diese Sprache hier erkannt werden kann.
    func availability(for language: TranscriptLanguage) async -> TranscriptionAvailability

    /// Erkennt die Datei in einer Sprache.
    ///
    /// Fehlt das Sprachmodell, laedt der Dienst es nach oder wirft
    /// `TranscriptionError.languageModelUnavailable`. Bricht ab, sobald der aufrufende Task
    /// abgebrochen wird.
    ///
    /// - Parameter timeLimit: Zum Antesten einer Sprache: erkannt wird nur, bis so viele
    ///   Sekunden Audio seit dem Beginn des ersten erkannten Sprechens vergangen sind
    ///   (`TranscriptionTimeLimit`). Musik oder Stille davor zaehlt nicht mit; ein Lauf ohne
    ///   jeden Abschnitt hat deshalb die ganze Datei gesehen. `nil` erkennt die ganze Datei.
    func transcribe(
        fileURL: URL,
        language: TranscriptLanguage,
        upTo timeLimit: TimeInterval?
    ) async throws -> TranscriptionResult
}
