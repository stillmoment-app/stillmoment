//
//  DeviceConditionsProviderProtocol.swift
//  Still Moment
//
//  Domain Service Protocol - Zustand des Geraets fuer die Erkennung (ios-067)
//

import Combine
import Foundation

/// Meldet, unter welchen Bedingungen das Geraet gerade laeuft.
@MainActor
protocol DeviceConditionsProviderProtocol: AnyObject {
    /// Liefert beim Abonnieren sofort den aktuellen Zustand und danach jede Aenderung.
    var conditionsPublisher: AnyPublisher<DeviceConditions, Never> { get }
}
