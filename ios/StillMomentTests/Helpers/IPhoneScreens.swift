//
//  IPhoneScreens.swift
//  Still Moment
//
//  Bildschirmformate fuer Tests, die eine Kulisse oder Anordnung auf jedem iPhone pruefen.
//

import CoreGraphics

enum IPhoneScreens {
    /// Hochformat-Groessen aller iPhones ab iOS 16, dazu 320 x 568 (Anzeigezoom)
    static let all: [CGSize] = [
        CGSize(width: 320, height: 568),
        CGSize(width: 375, height: 667),
        CGSize(width: 375, height: 812),
        CGSize(width: 390, height: 844),
        CGSize(width: 393, height: 852),
        CGSize(width: 402, height: 874),
        CGSize(width: 414, height: 736),
        CGSize(width: 414, height: 896),
        CGSize(width: 420, height: 912),
        CGSize(width: 428, height: 926),
        CGSize(width: 430, height: 932),
        CGSize(width: 440, height: 956)
    ]
}
