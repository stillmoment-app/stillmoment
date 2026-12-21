//
//  UnavailableTranscriptionService.swift
//  Still Moment
//
//  Infrastructure - Erkennung auf Geraeten ohne Unterstuetzung (ios-067)
//

import Foundation

/// Die Erkennung auf Geraeten und iOS-Versionen, die keinen gesprochenen Text erkennen
/// koennen: meldet fuer jede Sprache "nie", es wird also nie ein Auftrag begonnen.
final class UnavailableTranscriptionService: TranscriptionServiceProtocol {
    func availability(for _: TranscriptLanguage) async -> TranscriptionAvailability {
        .never
    }

    func transcribe(
        fileURL _: URL,
        language _: TranscriptLanguage,
        upTo _: TimeInterval?
    ) async throws -> TranscriptionResult {
        throw TranscriptionError.languageModelUnavailable
    }
}
