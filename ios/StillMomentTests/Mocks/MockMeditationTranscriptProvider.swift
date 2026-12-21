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
    /// Every library handed to `keepTranscribed`, in call order
    private(set) var keptLibraries: [[GuidedMeditation]] = []
    private(set) var removedIds: [UUID] = []

    var snapshotPublisher: AnyPublisher<TranscriptSnapshot, Never> {
        self.snapshotSubject.eraseToAnyPublisher()
    }

    func keepTranscribed(_ library: [GuidedMeditation]) {
        self.keptLibraries.append(library)
    }

    func remove(id: UUID) {
        self.removedIds.append(id)
    }

    /// Simulates that spoken text became available (or changed).
    func publish(_ snapshot: TranscriptSnapshot) {
        self.snapshotSubject.send(snapshot)
    }
}
