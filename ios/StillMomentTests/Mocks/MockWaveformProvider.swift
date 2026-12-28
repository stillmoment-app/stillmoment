//
//  MockWaveformProvider.swift
//  Still Moment
//

import Foundation
@testable import StillMoment

@MainActor
final class MockWaveformProvider: WaveformProviderProtocol {
    var fixedWaveform: MeditationWaveform?
    var waveformShouldThrow = false
    /// What an earlier opening left behind; `nil` = never generated.
    var cachedWaveform: MeditationWaveform?
    private(set) var waveformCallCount = 0
    private(set) var precomputedMeditationIds: [UUID] = []
    private(set) var removedCachedIds: [UUID] = []

    func waveform(for meditation: GuidedMeditation) async throws -> MeditationWaveform {
        self.waveformCallCount += 1
        if self.waveformShouldThrow {
            throw WaveformGenerationError.decodingFailed(reason: "mock failure")
        }
        return self.fixedWaveform ?? MeditationWaveform(
            samples: [Float](repeating: 0.5, count: MeditationWaveform.sampleCount)
        )
    }

    func cachedWaveform(for _: GuidedMeditation) -> MeditationWaveform? {
        self.cachedWaveform
    }

    func precompute(for meditation: GuidedMeditation) {
        self.precomputedMeditationIds.append(meditation.id)
    }

    func removeCached(id: UUID) {
        self.removedCachedIds.append(id)
    }
}
