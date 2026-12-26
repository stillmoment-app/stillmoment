//
//  MockTranscriptionService.swift
//  Still Moment
//

import Combine
import Foundation
@testable import StillMoment

/// A recognition engine the test drives by hand: every `transcribe` call waits until the
/// test finishes or fails it, so the order of events is fixed by the test, not by timing.
@MainActor
final class MockTranscriptionService: TranscriptionServiceProtocol {
    // MARK: Internal

    struct Call: Equatable {
        let fileName: String
        let language: TranscriptLanguage
        let timeLimit: TimeInterval?
    }

    /// What the device can recognize; a language that is missing here counts as "never".
    var availabilities: [TranscriptLanguage: TranscriptionAvailability] = [.german: .ready]

    /// Every recognition run that was started, in call order
    private(set) var calls: [Call] = []
    private(set) var availabilityQueries: [TranscriptLanguage] = []
    /// The highest number of recognition runs that were ever in progress at the same time
    private(set) var maxRunsInProgress = 0

    /// Fires whenever the engine was asked for something or a run ended.
    let activity = PassthroughSubject<Void, Never>()

    var runsInProgress: Int {
        self.pending.count
    }

    func availability(for language: TranscriptLanguage) async -> TranscriptionAvailability {
        self.availabilityQueries.append(language)
        self.activity.send()
        return self.availabilities[language] ?? .never
    }

    func transcribe(
        fileURL: URL,
        language: TranscriptLanguage,
        upTo timeLimit: TimeInterval?
    ) async throws -> TranscriptionResult {
        let run = self.calls.count
        self.calls.append(Call(fileName: fileURL.lastPathComponent, language: language, timeLimit: timeLimit))
        return try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { continuation in
                guard !Task.isCancelled else {
                    continuation.resume(throwing: CancellationError())
                    return
                }
                self.pending.append((run, continuation))
                self.maxRunsInProgress = max(self.maxRunsInProgress, self.pending.count)
                self.activity.send()
            }
        } onCancel: {
            // A cancelled run ends on its own, like the real engine
            Task { @MainActor in
                self.end(run: run, with: .failure(CancellationError()))
            }
        }
    }

    /// Lets the oldest run in progress succeed.
    ///
    /// - Parameter speechStart: Where in the file the speaker begins, in seconds. A time limit
    ///   counts from there, so a run with a limit reports speech however late it begins.
    func finish(text: String = "spoken text", confidence: Double = 0.9, speechStartsAt speechStart: TimeInterval = 0) {
        let result = TranscriptionResult(
            segments: [TranscriptSegment(start: speechStart, text: text)],
            meanConfidence: confidence
        )
        self.endOldestRun(with: .success(result))
    }

    /// Lets the oldest run in progress end without a single word: the file has no speech.
    /// Even a run with a time limit has then been through the whole file.
    func finishWithoutSpeech() {
        self.endOldestRun(with: .success(TranscriptionResult(segments: [], meanConfidence: 0)))
    }

    /// Lets the oldest run in progress fail.
    func fail(with error: Error = MockTranscriptionError.unreadableAudio) {
        self.endOldestRun(with: .failure(error))
    }

    /// Ends everything still in progress, so no run outlives its test.
    func cancelAllRuns() {
        while let run = self.pending.first?.run {
            self.end(run: run, with: .failure(CancellationError()))
        }
    }

    // MARK: Private

    private var pending: [(run: Int, continuation: CheckedContinuation<TranscriptionResult, Error>)] = []

    private func endOldestRun(with result: Result<TranscriptionResult, Error>) {
        guard let run = self.pending.first?.run else {
            return
        }
        self.end(run: run, with: result)
    }

    private func end(run: Int, with result: Result<TranscriptionResult, Error>) {
        guard let index = self.pending.firstIndex(where: { $0.run == run }) else {
            return
        }
        let continuation = self.pending.remove(at: index).continuation
        continuation.resume(with: result)
        self.activity.send()
    }
}

enum MockTranscriptionError: Error {
    case unreadableAudio
}
