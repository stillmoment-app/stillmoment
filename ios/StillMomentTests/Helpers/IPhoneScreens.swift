//
//  IPhoneScreens.swift
//  Still Moment
//
//  Bildschirmformate fuer Tests, die eine Kulisse oder Anordnung auf jedem iPhone pruefen.
//

import CoreGraphics

/// Ein iPhone im Hochformat
struct IPhoneScreen {
    // MARK: Lifecycle

    init(_ width: CGFloat, _ height: CGFloat, contentTop: CGFloat) {
        self.size = CGSize(width: width, height: height)
        self.contentTop = contentTop
    }

    // MARK: Internal

    let size: CGSize
    /// Beginn des Inhaltsbereichs: Statusleiste plus 44 pt Navigationsleiste
    let contentTop: CGFloat

    /// Ab iOS 26 ist die Navigationsleiste 54 statt 44 pt hoch (am Simulator gemessen).
    var withTallNavigationBar: IPhoneScreen {
        IPhoneScreen(self.size.width, self.size.height, contentTop: self.contentTop + 10)
    }
}

enum IPhoneScreens {
    static let iPhoneSE = IPhoneScreen(375, 667, contentTop: 64)
    static let iPhone14 = IPhoneScreen(390, 844, contentTop: 91)
    /// iPhone SE mit Anzeigezoom
    static let zoomed = IPhoneScreen(320, 568, contentTop: 64)

    /// Alle iPhones ab iOS 16 ohne Anzeigezoom
    static let standard: [IPhoneScreen] = [
        iPhoneSE,
        iPhone14,
        IPhoneScreen(375, 812, contentTop: 94),
        IPhoneScreen(393, 852, contentTop: 103),
        IPhoneScreen(402, 874, contentTop: 106),
        IPhoneScreen(414, 736, contentTop: 64),
        IPhoneScreen(414, 896, contentTop: 92),
        IPhoneScreen(420, 912, contentTop: 112),
        IPhoneScreen(428, 926, contentTop: 91),
        IPhoneScreen(430, 932, contentTop: 103),
        IPhoneScreen(440, 956, contentTop: 106)
    ]

    /// Groessen aller iPhones ab iOS 16, auch mit Anzeigezoom
    static let all: [CGSize] = (standard + [zoomed]).map(\.size)
}
