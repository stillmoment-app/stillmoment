//
//  DeviceConditions.swift
//  Still Moment
//
//  Domain Model - Ob das Geraet gerade gesprochenen Text erkennen darf (ios-067)
//

import Foundation

/// Der Zustand des Geraets, soweit er fuer die Erkennung zaehlt.
struct DeviceConditions: Equatable {
    /// Wie warm das Geraet ist, von unauffaellig bis kritisch.
    enum ThermalState: Int, Comparable {
        case nominal
        case fair
        case serious
        case critical

        // MARK: Internal

        static func < (lhs: ThermalState, rhs: ThermalState) -> Bool {
            lhs.rawValue < rhs.rawValue
        }
    }

    /// Die App ist im Vordergrund, auch wenn Kontrollzentrum oder ein Hinweis des Systems sie
    /// gerade verdecken.
    let isAppInForeground: Bool
    /// Timer, gefuehrte Meditation oder Vorschau halten gerade die Audio-Session.
    let isAudioSessionActive: Bool
    let isLowPowerModeEnabled: Bool
    let thermalState: ThermalState

    /// Ob jetzt erkannt werden darf. Nie im Stromsparmodus und nie bei warmem Geraet.
    /// Sonst im Vordergrund, egal was spielt, oder solange ein Timer oder eine gefuehrte
    /// Meditation die Audio-Session haelt: die Hintergrund-Wiedergabe haelt die App dann auch bei
    /// gesperrtem Bildschirm am Laufen. Ist eine gefuehrte Meditation im Hintergrund pausiert,
    /// kann das System die App anhalten; der Auftrag steht dann still und geht spaeter weiter
    /// oder beginnt von vorn.
    var allowsTranscription: Bool {
        !self.isLowPowerModeEnabled
            && self.thermalState < .serious
            && (self.isAppInForeground || self.isAudioSessionActive)
    }

    /// Derselbe Zustand mit einzelnen geaenderten Angaben.
    func with(
        isAppInForeground: Bool? = nil,
        isAudioSessionActive: Bool? = nil,
        isLowPowerModeEnabled: Bool? = nil,
        thermalState: ThermalState? = nil
    ) -> DeviceConditions {
        DeviceConditions(
            isAppInForeground: isAppInForeground ?? self.isAppInForeground,
            isAudioSessionActive: isAudioSessionActive ?? self.isAudioSessionActive,
            isLowPowerModeEnabled: isLowPowerModeEnabled ?? self.isLowPowerModeEnabled,
            thermalState: thermalState ?? self.thermalState
        )
    }
}
