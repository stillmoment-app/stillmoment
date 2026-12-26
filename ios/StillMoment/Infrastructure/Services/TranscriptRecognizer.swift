//
//  TranscriptRecognizer.swift
//  Still Moment
//
//  Infrastructure - Eine Audiodatei erkennen, in der Sprache, die am besten passt (ios-067)
//

import Foundation
import OSLog

/// Erkennt den gesprochenen Text einer einzelnen Datei und sagt, wie es ausging.
///
/// Weiss nichts von Warteschlange, Bedingungen oder Ablage: fragt vor jedem Auftrag, welche
/// Sprachen das Geraet kann, testet bei zweien beide an, erkennt die ganze Datei in der
/// gewinnenden und unterscheidet einen Fehlversuch von "nicht jetzt".
@MainActor
struct TranscriptRecognizer {
    // MARK: Lifecycle

    /// - Parameters:
    ///   - transcriptionService: Erkennt eine Audiodatei in einer Sprache.
    ///   - appLanguage: Die Sprache der App — sie wird zuerst angetestet und gewinnt bei Gleichstand.
    init(transcriptionService: TranscriptionServiceProtocol, appLanguage: TranscriptLanguage) {
        self.transcriptionService = transcriptionService
        self.appLanguage = appLanguage
    }

    // MARK: Internal

    /// Wie ein Auftrag endete.
    enum Outcome {
        case recognized(MeditationTranscript)
        /// Zaehlt als Fehlversuch
        case failed
        /// Keine Audiodatei — es gibt nichts zu erkennen
        case skipped
        /// Gerade kann nichts erkannt werden (keine Sprache, kein Sprachmodell) — spaeter wieder
        case notNow
        /// Abgebrochen; beginnt spaeter von vorn
        case cancelled

        var label: String {
            switch self {
            case .recognized: "recognized"
            case .failed: "failed"
            case .skipped: "skipped"
            case .notNow: "notNow"
            case .cancelled: "cancelled"
            }
        }
    }

    /// Erkennt die Datei.
    ///
    /// - Parameters:
    ///   - fileURL: Die Audiodatei; `nil`, wenn sie nicht auffindbar ist.
    ///   - id: Nur fuers Protokoll.
    func recognize(_ fileURL: URL?, id: UUID) async -> Outcome {
        // Asked again before every job: what the device can recognize may change at any time
        let languages = await self.probeOrder()
        guard !languages.isEmpty else {
            return .notNow
        }
        guard let fileURL else {
            return .skipped
        }
        do {
            return try await .recognized(self.recognize(fileURL, in: languages))
        } catch {
            return Self.outcome(of: error, for: id)
        }
    }

    // MARK: Private

    /// How much of a file is recognized to probe a language: three minutes from the first
    /// spoken word (`TranscriptionTimeLimit`), so intro music does not use up the probe.
    /// Short enough that a job, which starts over after every interruption, still gets through.
    private static let probeDuration: TimeInterval = 180

    private let transcriptionService: TranscriptionServiceProtocol
    private let appLanguage: TranscriptLanguage

    /// Tells a failed attempt from "not now": a cancelled job and a missing language model
    /// never count against the meditation.
    private static func outcome(of error: Error, for id: UUID) -> Outcome {
        if Task.isCancelled {
            return .cancelled
        }
        if error is CancellationError || error as? TranscriptionError == .languageModelUnavailable {
            return .notNow
        }
        Logger.infrastructure.error("Transcription failed", error: error, metadata: ["id": id.uuidString])
        return .failed
    }

    private func probeOrder() async -> [TranscriptLanguage] {
        var availabilities: [TranscriptLanguage: TranscriptionAvailability] = [:]
        for language in TranscriptLanguage.candidates(appLanguageFirst: self.appLanguage) {
            availabilities[language] = await self.transcriptionService.availability(for: language)
        }
        let languages = TranscriptLanguageChoice.probeOrder(
            appLanguage: self.appLanguage,
            availabilities: availabilities
        )
        Logger.infrastructure.info("Transcription languages", metadata: [
            "availabilities": availabilities.map { "\($0.key.rawValue)=\($0.value)" }.sorted().joined(separator: ","),
            "probeOrder": languages.map(\.rawValue).joined(separator: ",")
        ])
        return languages
    }

    /// Recognizes the file in the language that fits best.
    ///
    /// With two languages both are probed on the first minutes of speech, in the order given,
    /// then the whole file is recognized once, in the winner. A single language is taken
    /// without probing. A file without speech is done after the first probe.
    private func recognize(
        _ fileURL: URL,
        in languages: [TranscriptLanguage]
    ) async throws -> MeditationTranscript {
        var probes: [TranscriptProbe] = []
        if languages.count > 1 {
            for language in languages {
                try Task.checkCancellation()
                let probe = try await self.transcriptionService.transcribe(
                    fileURL: fileURL,
                    language: language,
                    upTo: Self.probeDuration
                )
                probes.append(TranscriptProbe(language: language, confidence: probe.meanConfidence))
                Logger.infrastructure.info("Transcription probe done", metadata: [
                    "language": language.rawValue,
                    "confidence": probe.meanConfidence,
                    "segments": probe.segments.count
                ])
                if probes.count == 1, probe.segments.isEmpty {
                    // A probe counts from the first spoken word, so one without any segment has
                    // been through the whole file: there is no speech, and nothing more to find
                    return MeditationTranscript(
                        language: languages.contains(self.appLanguage) ? self.appLanguage : language,
                        probes: probes,
                        segments: []
                    )
                }
            }
        }
        let chosen = TranscriptLanguageChoice.language(for: probes, appLanguage: self.appLanguage)
        guard let language = chosen ?? languages.first else {
            throw TranscriptionError.languageModelUnavailable
        }
        try Task.checkCancellation()
        let result = try await self.transcriptionService.transcribe(fileURL: fileURL, language: language, upTo: nil)
        if probes.isEmpty {
            probes = [TranscriptProbe(language: language, confidence: result.meanConfidence)]
        }
        return MeditationTranscript(
            language: language,
            probes: self.inStoredOrder(probes),
            segments: result.segments
        )
    }

    /// The probes as they are stored: app language first, whatever order they were run in.
    private func inStoredOrder(_ probes: [TranscriptProbe]) -> [TranscriptProbe] {
        TranscriptLanguage.candidates(appLanguageFirst: self.appLanguage).compactMap { language in
            probes.first { $0.language == language }
        }
    }
}
