//
//  SpeechAnalyzerTranscriptionService.swift
//  Still Moment
//
//  Infrastructure - Erkennung des gesprochenen Texts mit der Spracherkennung des Systems (ios-067)
//

import AVFoundation
import OSLog
import Speech

/// Erkennt gesprochenen Text auf dem Geraet mit `SpeechAnalyzer` und `SpeechTranscriber`.
///
/// Ein duenner Adapter ohne eigene Entscheidungen: was wann in welcher Sprache erkannt wird,
/// bestimmen `MeditationTranscriptProvider` und die Domain. Laeuft nicht im Simulator
/// (dort gibt es keine Sprachmodelle) und wird deshalb nur am Geraet geprueft.
///
/// Ohne eigenen Zustand; alle Arbeit laeuft abseits des Main-Threads.
@available(iOS 26.0, *)
final class SpeechAnalyzerTranscriptionService: TranscriptionServiceProtocol, Sendable {
    // MARK: Internal

    func availability(for language: TranscriptLanguage) async -> TranscriptionAvailability {
        guard SpeechTranscriber.isAvailable, let locale = await Self.supportedLocale(for: language) else {
            return .never
        }
        switch await AssetInventory.status(forModules: [Self.makeTranscriber(locale: locale)]) {
        case .installed:
            return .ready
        case .supported,
             .downloading:
            return .languageModelMissing
        case .unsupported:
            return .never
        @unknown default:
            return .never
        }
    }

    func transcribe(
        fileURL: URL,
        language: TranscriptLanguage,
        upTo timeLimit: TimeInterval?
    ) async throws -> TranscriptionResult {
        guard SpeechTranscriber.isAvailable, let locale = await Self.supportedLocale(for: language) else {
            throw TranscriptionError.languageModelUnavailable
        }
        let transcriber = Self.makeTranscriber(locale: locale)
        try await Self.installLanguageModelIfNeeded(for: transcriber)
        try Task.checkCancellation()

        let audioFile = try AVAudioFile(forReading: fileURL)
        let analyzer = SpeechAnalyzer(
            modules: [transcriber],
            options: SpeechAnalyzer.Options(priority: .utility, modelRetention: .whileInUse)
        )
        // Collects next to the analysis. Once the results reach the time limit (counted from
        // the first recognized speech) it finishes the analyzer early, which also ends reading
        // the file.
        let collector = Task(priority: .utility) {
            var collected = CollectedSpeech(timeLimit: TranscriptionTimeLimit(seconds: timeLimit))
            for try await result in transcriber.results {
                collected.add(result)
                if collected.hasReachedLimit {
                    break
                }
            }
            if collected.hasReachedLimit {
                await analyzer.cancelAndFinishNow()
            }
            return collected
        }

        return try await withTaskCancellationHandler {
            let analysisError = await Self.analyze(audioFile, with: analyzer)
            let collected = await collector.result
            // A cancelled run surfaces as cancellation, whatever the analyzer threw meanwhile
            try Task.checkCancellation()
            let speech = try collected.get()
            if let analysisError, !speech.hasReachedLimit {
                throw analysisError
            }
            return speech.result
        } onCancel: {
            // Stops the analyzer promptly instead of running on to the end of the file
            collector.cancel()
            Task {
                await analyzer.cancelAndFinishNow()
            }
        }
    }

    // MARK: Private

    /// Deutsch und Englisch als feste Regionen; das System nennt dazu die Sprache, die es
    /// tatsaechlich erkennt, oder keine.
    private static func supportedLocale(for language: TranscriptLanguage) async -> Locale? {
        let identifier = switch language {
        case .german: "de-DE"
        case .english: "en-US"
        }
        return await SpeechTranscriber.supportedLocale(equivalentTo: Locale(identifier: identifier))
    }

    /// Without `.volatileResults` the transcriber reports final results only.
    private static func makeTranscriber(locale: Locale) -> SpeechTranscriber {
        SpeechTranscriber(
            locale: locale,
            transcriptionOptions: [],
            reportingOptions: [],
            attributeOptions: [.audioTimeRange, .transcriptionConfidence]
        )
    }

    /// Laedt das Sprachmodell still ueber das System nach. Geht das nicht, ist das
    /// "nicht jetzt" (`TranscriptionError.languageModelUnavailable`), kein Fehlversuch.
    private static func installLanguageModelIfNeeded(for transcriber: SpeechTranscriber) async throws {
        guard await AssetInventory.status(forModules: [transcriber]) != .installed else {
            return
        }
        do {
            if let request = try await AssetInventory.assetInstallationRequest(supporting: [transcriber]) {
                try await request.downloadAndInstall()
            }
        } catch {
            try Task.checkCancellation()
            Logger.infrastructure.error("Failed to install language model for transcription", error: error)
            throw TranscriptionError.languageModelUnavailable
        }
        guard await AssetInventory.status(forModules: [transcriber]) == .installed else {
            throw TranscriptionError.languageModelUnavailable
        }
    }

    /// Feeds the whole file to the analyzer and lets it finish.
    ///
    /// - Returns: The error the analysis ended with. The analyzer is finished in any case,
    ///   so the results end and the collector returns.
    private static func analyze(_ audioFile: AVAudioFile, with analyzer: SpeechAnalyzer) async -> Error? {
        do {
            if let lastSample = try await analyzer.analyzeSequence(from: audioFile) {
                try await analyzer.finalizeAndFinish(through: lastSample)
            } else {
                await analyzer.cancelAndFinishNow()
            }
            return nil
        } catch {
            await analyzer.cancelAndFinishNow()
            return error
        }
    }
}

/// What a recognition run has collected so far.
@available(iOS 26.0, *)
private struct CollectedSpeech {
    // MARK: Lifecycle

    init(timeLimit: TranscriptionTimeLimit) {
        self.timeLimit = timeLimit
    }

    // MARK: Internal

    /// Whether the results have reached the time limit of the run.
    var hasReachedLimit: Bool {
        self.timeLimit.isReached
    }

    var result: TranscriptionResult {
        TranscriptionResult(
            segments: self.segments,
            meanConfidence: self.confidenceWeight > 0 ? self.weightedConfidence / self.confidenceWeight : 0
        )
    }

    /// Takes a result with recognized speech as long as the time limit admits it. A result
    /// without text is no speech: it neither starts nor ends the limited stretch.
    mutating func add(_ result: SpeechTranscriber.Result) {
        let text = String(result.text.characters).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else {
            return
        }
        let rangeStart = result.range.start.seconds
        let rangeEnd = result.range.end.seconds
        let start = rangeStart.isFinite ? max(0, rangeStart) : 0
        guard self.timeLimit.admits(speechFrom: start, to: rangeEnd.isFinite ? rangeEnd : start) else {
            return
        }
        self.segments.append(TranscriptSegment(start: start, text: text))
        // Confidence is an attribute of each run of the text; weighted by the run's length
        for run in result.text.runs {
            guard let confidence = run[AttributeScopes.SpeechAttributes.ConfidenceAttribute.self] else {
                continue
            }
            let weight = Double(result.text[run.range].characters.count)
            self.weightedConfidence += confidence * weight
            self.confidenceWeight += weight
        }
    }

    // MARK: Private

    private var timeLimit: TranscriptionTimeLimit
    private var segments: [TranscriptSegment] = []
    private var weightedConfidence = 0.0
    private var confidenceWeight = 0.0
}
