//
//  SkyMeasurements.swift
//  Still Moment
//
//  Alles, was am Himmelsbild des laufenden Timers gemessen ist (ios-073). Wer das Bildpaar
//  tauscht, misst diese Werte neu.
//

import SwiftUI

/// Am Himmelsbild gemessen, Lagen in Anteilen der Bildbreite bzw. -hoehe. Bewusst unabhaengig von
/// den Angaben in `TimerBackdrop.openSky`: Wer dort etwas zu eng fasst, faellt gegen diese Werte auf.
enum SkyMeasurements {
    /// Linke Ecke der Matte bis rechter Rand des Kerzentellers
    static let groupWidth: ClosedRange<CGFloat> = 0.072...0.922
    /// Flammenspitze (dunkle Fassung) bis Unterkante der Matte mit Schatten
    static let groupHeight: ClosedRange<CGFloat> = 0.7615...0.905
    /// Hoechster Punkt von Kissen und Kerze
    static let flameTip = groupHeight.lowerBound

    /// Die unguenstigste Stelle im Himmel hinter der Schrift: hell die dunkelste, dunkel die hellste
    static let skyBehindText: [ColorScheme: Color] = [
        .light: Color(red: 217 / 255, green: 204 / 255, blue: 186 / 255),
        .dark: Color(red: 55 / 255, green: 35 / 255, blue: 28 / 255)
    ]
}
