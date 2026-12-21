//
//  TranscriptionServiceSpy.swift
//  Still Moment
//

import Combine
import Foundation
@testable import StillMoment

/// Watches a real recognition service: every call is passed on unchanged and noted, so a
/// test can wait for what the provider asked and see what it never asked for.
@MainActor
final class TranscriptionServiceSpy: TranscriptionServiceProtocol {
    // MARK: Lifecycle

    init(watching service: TranscriptionServiceProtocol) {
        self.service = service
    }

    // MARK: Internal

    private(set) var availabilityQueries: [TranscriptLanguage] = []
    /// The files the service was asked to recognize
    private(set) var transcribedFileNames: [String] = []

    /// Fires after every answer of the service.
    let activity = PassthroughSubject<Void, Never>()

    func availability(for language: TranscriptLanguage) async -> TranscriptionAvailability {
        let availability = await self.service.availability(for: language)
        self.availabilityQueries.append(language)
        self.activity.send()
        return availability
    }

    func transcribe(
        fileURL: URL,
        language: TranscriptLanguage,
        upTo timeLimit: TimeInterval?
    ) async throws -> TranscriptionResult {
        self.transcribedFileNames.append(fileURL.lastPathComponent)
        defer { self.activity.send() }
        return try await self.service.transcribe(fileURL: fileURL, language: language, upTo: timeLimit)
    }

    // MARK: Private

    private let service: TranscriptionServiceProtocol
}
