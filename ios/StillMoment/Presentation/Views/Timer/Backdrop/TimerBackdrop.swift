//
//  TimerBackdrop.swift
//  Still Moment
//
//  Presentation Layer - What lies behind the running timer: a picture and where its free sky
//  ends (ios-073).
//

import SwiftUI

/// What lies behind the running timer ("Kulisse"), from the preparation to the closing gong.
///
/// To replace the picture, put the new pair of images into the asset catalog and adjust `openSky`.
/// Everything the tests know about the picture is measured in one place, `SkyMeasurements` in the
/// test helpers — measure it anew. The tests notice a missing image and a different aspect ratio,
/// but not a different scene.
///
/// The interface expects a calm upper part that is bright in the light and dark in the dark
/// version (text, moon).
struct TimerBackdrop: Equatable {
    /// Without a picture the running timer shows the background gradient of the app.
    let picture: BackdropPicture?

    /// Height at which the free sky ends, as a fraction of the picture's height or, without a
    /// picture, of the screen's. Text and moon stay above — see `TimerSkyArrangement`.
    let skyEnd: CGFloat
}

extension BackdropFraming {
    /// Screen position at which the free sky ends.
    static func skyEnd(of backdrop: TimerBackdrop, on screen: CGSize) -> CGFloat {
        self.y(atHeight: backdrop.skyEnd, of: backdrop.picture, on: screen)
    }
}

// MARK: - Shipped Backdrops

extension TimerBackdrop {
    /// The one place that decides which backdrop the running timer shows.
    static let standard = TimerBackdrop.openSky

    /// The background gradient, no picture. Leaves as much room for text and moon as the sky does.
    static let plain = TimerBackdrop(picture: nil, skyEnd: 0.76)

    /// Cushion, mat and candle on a wooden floor under the open sky: at night with a burning
    /// candle, in the morning with the candle out
    static let openSky = TimerBackdrop(
        picture: BackdropPicture(
            light: BackdropPicture.Version(
                imageName: "TimerBackdropSkyLight",
                scrim: [
                    BackdropPicture.ScrimStop(location: 0, opacity: 0.60),
                    BackdropPicture.ScrimStop(location: 0.35, opacity: 0.35),
                    BackdropPicture.ScrimStop(location: 0.60, opacity: 0)
                ]
            ),
            dark: BackdropPicture.Version(
                imageName: "TimerBackdropSkyDark",
                scrim: [
                    BackdropPicture.ScrimStop(location: 0, opacity: 0.55),
                    BackdropPicture.ScrimStop(location: 0.35, opacity: 0.20),
                    BackdropPicture.ScrimStop(location: 0.60, opacity: 0)
                ]
            ),
            aspectRatio: 1320.0 / 2868.0,
            // Measured: left corner of the mat 0.072, right edge of the candle dish 0.922
            essentialWidth: 0.07...0.925,
            // From the tip of the flame down to the lower edge of the picture. Reaching the edge
            // anchors the picture at the bottom: where it is too tall, only sky is cropped.
            essentialHeight: 0.76...1,
            accessories: []
        ),
        // Measured: tip of the flame, the highest point of cushion and candle
        skyEnd: 0.7615
    )
}

// MARK: - Environment

private struct TimerBackdropKey: EnvironmentKey {
    static let defaultValue = TimerBackdrop.standard
}

extension EnvironmentValues {
    var timerBackdrop: TimerBackdrop {
        get { self[TimerBackdropKey.self] }
        set { self[TimerBackdropKey.self] = newValue }
    }
}
