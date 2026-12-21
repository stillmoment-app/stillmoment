//
//  SystemDeviceConditionsProvider.swift
//  Still Moment
//
//  Infrastructure - Zustand des Geraets fuer die Erkennung (ios-067)
//

import Combine
import Foundation
import UIKit

/// Liest den Zustand des Geraets, der ueber die Erkennung entscheidet: App im Vordergrund,
/// laufende Audio-Session, Stromsparmodus und Waerme.
///
/// Der Audio-Koordinator wird nur beobachtet, nie aufgerufen: er meldet `activeSource`
/// aus seiner eigenen Warteschlange heraus, ein Rueckruf von dort wuerde sie blockieren.
/// Deshalb kommt jede Meldung erst ueber die Main-Queue an. Beobachtet wird erst ab dem
/// ersten Abonnenten, nie beim Aufbau des Objektgraphen.
@MainActor
final class SystemDeviceConditionsProvider: DeviceConditionsProviderProtocol {
    // MARK: Lifecycle

    /// - Parameters:
    ///   - coordinator: Der eine Audio-Koordinator der App; seine `activeSource` zeigt Timer,
    ///     gefuehrte Meditation und Vorschau an.
    ///   - notificationCenter: Woher die Meldungen des Systems kommen.
    ///   - applicationState: Liest den Zustand der App beim ersten Abonnenten.
    init(
        coordinator: AudioSessionCoordinatorProtocol,
        notificationCenter: NotificationCenter = .default,
        applicationState: @escaping @MainActor () -> UIApplication.State = { UIApplication.shared.applicationState }
    ) {
        self.coordinator = coordinator
        self.notificationCenter = notificationCenter
        self.applicationState = applicationState
    }

    // MARK: Internal

    var conditionsPublisher: AnyPublisher<DeviceConditions, Never> {
        let subject = self.subject ?? self.startObserving()
        return subject.eraseToAnyPublisher()
    }

    // MARK: Private

    private let coordinator: AudioSessionCoordinatorProtocol
    private let notificationCenter: NotificationCenter
    private let applicationState: @MainActor () -> UIApplication.State
    private var subject: CurrentValueSubject<DeviceConditions, Never>?
    private var cancellables = Set<AnyCancellable>()

    private static func thermalState(of processInfo: ProcessInfo) -> DeviceConditions.ThermalState {
        switch processInfo.thermalState {
        case .nominal:
            .nominal
        case .fair:
            .fair
        case .serious:
            .serious
        case .critical:
            .critical
        @unknown default:
            // An unknown state is treated as warm: better no recognition than a hot device
            .serious
        }
    }

    private func startObserving() -> CurrentValueSubject<DeviceConditions, Never> {
        let subject = CurrentValueSubject<DeviceConditions, Never>(DeviceConditions(
            // A launch counts as foreground until the system says otherwise; inactive is not background
            isAppInForeground: self.applicationState() != .background,
            isAudioSessionActive: self.coordinator.activeSource.value != nil,
            isLowPowerModeEnabled: ProcessInfo.processInfo.isLowPowerModeEnabled,
            thermalState: Self.thermalState(of: .processInfo)
        ))
        self.subject = subject

        self.coordinator.activeSource
            .map { $0 != nil }
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isActive in
                self?.update { $0.with(isAudioSessionActive: isActive) }
            }
            .store(in: &self.cancellables)
        // Not did/willResignActive: Control Center or a system alert make the app inactive,
        // but it keeps running and a job need not start over
        self.observe(UIApplication.willEnterForegroundNotification) { $0.with(isAppInForeground: true) }
        self.observe(UIApplication.didEnterBackgroundNotification) { $0.with(isAppInForeground: false) }
        self.observe(.NSProcessInfoPowerStateDidChange) {
            $0.with(isLowPowerModeEnabled: ProcessInfo.processInfo.isLowPowerModeEnabled)
        }
        self.observe(ProcessInfo.thermalStateDidChangeNotification) {
            $0.with(thermalState: Self.thermalState(of: .processInfo))
        }
        return subject
    }

    /// The system posts some of these off the main thread — they all arrive on the main queue.
    private func observe(
        _ name: Notification.Name,
        change: @escaping (DeviceConditions) -> DeviceConditions
    ) {
        self.notificationCenter.publisher(for: name)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.update(change)
            }
            .store(in: &self.cancellables)
    }

    private func update(_ change: (DeviceConditions) -> DeviceConditions) {
        guard let subject = self.subject else {
            return
        }
        let conditions = change(subject.value)
        if conditions != subject.value {
            subject.send(conditions)
        }
    }
}
