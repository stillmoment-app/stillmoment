//
//  BackdropPicture.swift
//  Still Moment
//
//  Presentation Layer - A picture behind a screen with everything that only holds for this one
//  picture. Shared by the backdrops of the player and the running timer.
//

import SwiftUI

/// A picture behind a screen together with everything that only holds for this picture.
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
}

extension BackdropPicture {
    /// The version for the given appearance. The same `colorScheme` also picks the theme colors.
    func version(for colorScheme: ColorScheme) -> Version {
        colorScheme == .dark ? self.dark : self.light
    }
}
