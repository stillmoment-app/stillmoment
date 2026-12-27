//
//  LockScreenCover.swift
//  Still Moment
//
//  Domain Model - The cover iOS shows with a playing guided meditation (ios-069).
//

import Foundation

/// The cover on the lock screen: a square part of a picture that ships with the app.
struct LockScreenCover: Equatable {
    /// Name in the asset catalog
    let imageName: String
    let crop: CoverCrop
}

/// The part of a picture a cover shows, in fractions of the picture's width and height,
/// measured from the top left corner.
struct CoverCrop: Equatable {
    // MARK: Internal

    let x: Double
    let y: Double
    let width: Double
    let height: Double

    /// A square around the essential part of a picture, with air on every side.
    ///
    /// The cover is mostly seen as small as a thumbnail, so it shows the essential part closely
    /// instead of the whole picture. Near the border of the picture and next to an accessory it
    /// moves aside, at the expense of the margin. See `PictureWindow`.
    ///
    /// - Parameters:
    ///   - essentialWidth: Horizontal part of the picture that must not be cropped.
    ///   - essentialHeight: Vertical part of the picture that must not be cropped.
    ///   - accessories: Horizontal extent of objects that are shown fully or not at all.
    ///   - aspectRatio: Width of the picture divided by its height.
    static func square(
        essentialWidth: ClosedRange<Double>,
        essentialHeight: ClosedRange<Double>,
        accessories: [ClosedRange<Double>] = [],
        aspectRatio: Double
    ) -> CoverCrop {
        // Measured in heights of the picture, so that both axes share one unit
        let essentialEdge = max(self.length(essentialWidth) * aspectRatio, self.length(essentialHeight))
        let edge = min(essentialEdge / (1 - 2 * self.margin), aspectRatio, 1)
        let width = edge / aspectRatio

        return CoverCrop(
            x: self.start(visible: width, around: essentialWidth, accessories: accessories),
            y: self.start(visible: edge, around: essentialHeight),
            width: width,
            height: edge
        )
    }

    // MARK: Private

    /// Air between the essential part and each side, as a fraction of the cover's edge
    private static let margin = 0.125

    private static func start(
        visible: Double,
        around essential: ClosedRange<Double>,
        accessories: [ClosedRange<Double>] = []
    ) -> Double {
        PictureWindow.start(
            visible: visible,
            essential: essential,
            accessories: accessories,
            preferredStart: (essential.lowerBound + essential.upperBound - visible) / 2
        )
    }

    private static func length(_ range: ClosedRange<Double>) -> Double {
        range.upperBound - range.lowerBound
    }
}
