//
//  PreviewMeditationTranscriptProvider.swift
//  Still Moment
//
//  Preview-only transcript provider for the library (ios-067).
//

import Combine
import Foundation

#if DEBUG
/// Preview transcript provider — serves a fixed snapshot and never transcribes.
@MainActor
final class PreviewMeditationTranscriptProvider: MeditationTranscriptProviderProtocol {
    // MARK: Lifecycle

    init(snapshot: TranscriptSnapshot = .empty) {
        self.snapshot = snapshot
    }

    // MARK: Internal

    var snapshotPublisher: AnyPublisher<TranscriptSnapshot, Never> {
        Just(self.snapshot).eraseToAnyPublisher()
    }

    func keepTranscribed(_: [GuidedMeditation]) {}

    func remove(id _: UUID) {}

    // MARK: Private

    private let snapshot: TranscriptSnapshot
}
#endif
