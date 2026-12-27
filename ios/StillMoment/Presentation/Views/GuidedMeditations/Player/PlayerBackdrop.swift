//
//  PlayerBackdrop.swift
//  Still Moment
//
//  Presentation Layer - What lies behind the player: a picture with everything that only
//  holds for this one picture (ios-068).
//

import SwiftUI

/// A picture behind the player together with everything that only holds for this picture.
///
/// Positions are fractions of the picture's width or height, measured from the top left corner.
struct BackdropPicture: Equatable {
    /// One of the two versions of the same scene. Image and scrim belong together.
    struct Version: Equatable {
        /// Name in the asset catalog
        let imageName: String
        /// Opacity of the scrim from top to bottom
        let scrim: [ScrimStop]
    }

    /// Opacity of the background color at a height of the screen (0 = top, 1 = bottom)
    struct ScrimStop: Equatable {
        let location: CGFloat
        let opacity: Double
    }

    let light: Version
    let dark: Version

    /// Width divided by height
    let aspectRatio: CGFloat

    /// Horizontal part of the picture that must never be cropped
    let essentialWidth: ClosedRange<CGFloat>
    /// Vertical part of the picture that must never be cropped
    let essentialHeight: ClosedRange<CGFloat>

    /// Horizontal extent of single objects that are shown fully or not at all
    let accessories: [ClosedRange<CGFloat>]

    /// Height at which the wall meets the floor: the waveform floats above, the button lies below
    let floorEdge: CGFloat
}

extension BackdropPicture {
    /// The version for the given appearance. The same `colorScheme` also picks the theme colors.
    func version(for colorScheme: ColorScheme) -> Version {
        colorScheme == .dark ? self.dark : self.light
    }
}

/// What lies behind the player of a guided meditation ("Kulisse").
///
/// To replace the picture, put the new pair of images into the asset catalog, measure them and
/// adjust the values of `room` and the measured edges in `PlayerBackdropTests`. The tests notice a
/// missing image and a different aspect ratio, but not a different scene.
///
/// The interface expects a dark floor (glass button) and a wall that is bright in the light and
/// dark in the dark version (text, light point).
struct PlayerBackdrop: Equatable {
    let id: String
    /// Without a picture the player shows the background gradient of the app.
    let picture: BackdropPicture?

    /// Height at which the wall ends and the floor begins, as a fraction of the picture's height
    /// or, without a picture, of the screen's.
    var floorEdge: CGFloat {
        self.picture?.floorEdge ?? Self.floorEdgeWithoutPicture
    }

    /// Splits the screen without a picture roughly like the room does.
    private static let floorEdgeWithoutPicture: CGFloat = 0.645
}

// MARK: - Lock Screen Cover

extension PlayerBackdrop {
    /// The part of the picture iOS shows as cover with the playing meditation (ios-069).
    ///
    /// Derived from the same picture and the same essential part as the crop in the player, so a
    /// new picture reaches the lock screen by itself. Without a picture there is no cover.
    func lockScreenCover(for colorScheme: ColorScheme) -> LockScreenCover? {
        self.picture.map { picture in
            LockScreenCover(
                imageName: picture.version(for: colorScheme).imageName,
                crop: CoverCrop.square(
                    essentialWidth: Self.fractions(picture.essentialWidth),
                    essentialHeight: Self.fractions(picture.essentialHeight),
                    accessories: picture.accessories.map(Self.fractions),
                    aspectRatio: Double(picture.aspectRatio)
                )
            )
        }
    }

    private static func fractions(_ range: ClosedRange<CGFloat>) -> ClosedRange<Double> {
        Double(range.lowerBound)...Double(range.upperBound)
    }
}

// MARK: - Shipped Backdrops

extension PlayerBackdrop {
    /// The one place that decides which backdrop the player shows.
    static let standard = PlayerBackdrop.room

    /// The background gradient, no picture
    static let plain = PlayerBackdrop(id: "plain", picture: nil)

    /// A quiet room with cushion, mat and candles in front of a plain wall
    static let room = PlayerBackdrop(id: "room", picture: BackdropPicture(
        light: BackdropPicture.Version(
            imageName: "PlayerBackdropRoomLight",
            scrim: [
                BackdropPicture.ScrimStop(location: 0, opacity: 0.68),
                BackdropPicture.ScrimStop(location: 0.30, opacity: 0.50),
                BackdropPicture.ScrimStop(location: 0.60, opacity: 0)
            ]
        ),
        dark: BackdropPicture.Version(
            imageName: "PlayerBackdropRoomDark",
            scrim: [
                BackdropPicture.ScrimStop(location: 0, opacity: 0.72),
                BackdropPicture.ScrimStop(location: 0.30, opacity: 0.45),
                BackdropPicture.ScrimStop(location: 0.61, opacity: 0.45),
                BackdropPicture.ScrimStop(location: 0.66, opacity: 0),
                BackdropPicture.ScrimStop(location: 0.84, opacity: 0),
                BackdropPicture.ScrimStop(location: 1, opacity: 0.50)
            ]
        ),
        aspectRatio: 1,
        // Measured: candle dish from 0.215, right corner of the mat at 0.653. The rest is air,
        // so that the dish does not touch the edge of the screen. The narrowest iPhones show
        // 0.460 of the width — the range must stay below that.
        essentialWidth: 0.204...0.655,
        // Measured: tip of the tallest flame 0.664, lower edge of the mat 0.815
        essentialHeight: 0.66...0.82,
        // Candle on the right including both dishes, measured 0.698 to 0.772
        accessories: [0.697...0.773],
        // Measured: the wall ends at the skirting board
        floorEdge: 0.645
    ))
}

// MARK: - Environment

private struct PlayerBackdropKey: EnvironmentKey {
    static let defaultValue = PlayerBackdrop.standard
}

extension EnvironmentValues {
    var playerBackdrop: PlayerBackdrop {
        get { self[PlayerBackdropKey.self] }
        set { self[PlayerBackdropKey.self] = newValue }
    }
}
