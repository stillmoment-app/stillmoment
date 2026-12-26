//
//  MockMeditationTranscriptProvider.swift
//  Still Moment
//

import Combine
import Foundation
@testable import StillMoment

@MainActor
final class MockMeditationTranscriptProvider: MeditationTranscriptProviderProtocol {
    private let snapshotSubject = CurrentValueSubject<TranscriptSnapshot, Never>(.empty)
    /// How often `catchUp()` was called
    private(set) var catchUpCount = 0
    private(set) var removedIds: [UUID] = []
    /// Runs on every `catchUp()` — lets a test see what was stored at that moment.
    var onCatchUp: (() -> Void)?

    var snapshotPublisher: AnyPublisher<TranscriptSnapshot, Never> {
        self.snapshotSubject.eraseToAnyPublisher()
    }

    func catchUp() {
        self.catchUpCount += 1
        self.onCatchUp?()
    }

    func remove(id: UUID) {
        self.removedIds.append(id)
    }

    /// Simulates that spoken text became available (or changed).
    func publish(_ snapshot: TranscriptSnapshot) {
        self.snapshotSubject.send(snapshot)
    }
}
