//
//  MockDeviceConditionsProvider.swift
//  Still Moment
//

import Combine
import Foundation
@testable import StillMoment

@MainActor
final class MockDeviceConditionsProvider: DeviceConditionsProviderProtocol {
    // MARK: Lifecycle

    init(_ conditions: DeviceConditions = MockDeviceConditionsProvider.favourable) {
        self.subject = CurrentValueSubject(conditions)
    }

    // MARK: Internal

    /// App open, nothing playing, no Low Power Mode, cool device
    nonisolated static let favourable = DeviceConditions(
        isAppInForeground: true,
        isAudioSessionActive: false,
        isLowPowerModeEnabled: false,
        thermalState: .nominal
    )

    /// The user left the app and nothing plays
    nonisolated static let inBackground = DeviceConditions(
        isAppInForeground: false,
        isAudioSessionActive: false,
        isLowPowerModeEnabled: false,
        thermalState: .nominal
    )

    /// A timer or guided meditation runs with the screen locked
    nonisolated static let meditationWithScreenLocked = DeviceConditions(
        isAppInForeground: false,
        isAudioSessionActive: true,
        isLowPowerModeEnabled: false,
        thermalState: .nominal
    )

    var conditionsPublisher: AnyPublisher<DeviceConditions, Never> {
        self.subject.eraseToAnyPublisher()
    }

    /// Simulates that the conditions changed.
    func change(to conditions: DeviceConditions) {
        self.subject.send(conditions)
    }

    // MARK: Private

    private let subject: CurrentValueSubject<DeviceConditions, Never>
}
