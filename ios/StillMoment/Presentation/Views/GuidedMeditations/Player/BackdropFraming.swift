//
//  BackdropFraming.swift
//  Still Moment
//
//  Presentation Layer - Pure rule for which part of a backdrop picture is visible (ios-068).
//

import SwiftUI

/// Decides which part of a backdrop picture the screen shows.
///
/// The picture always fills the screen. Where it has to be cropped, the visible window stays as
/// close to the picture's center as possible while keeping the essential part in full view.
/// All positions along an axis are fractions of the picture's extent (0…1).
enum BackdropFraming {
    /// Places the picture on the screen.
    ///
    /// - Parameter screen: Size of the **whole** screen area — see `screen(content:safeArea:)`.
    static func placement(of picture: BackdropPicture, on screen: CGSize) -> BackdropPlacement {
        guard screen.width > 0, screen.height > 0 else {
            return BackdropPlacement(pictureRect: .zero)
        }

        let size = CGSize(
            width: max(screen.width, screen.height * picture.aspectRatio),
            height: max(screen.height, screen.width / picture.aspectRatio)
        )
        let startX = self.windowStart(
            visible: screen.width / size.width,
            essential: picture.essentialWidth,
            accessories: picture.accessories
        )
        let startY = self.windowStart(visible: screen.height / size.height, essential: picture.essentialHeight)

        return BackdropPlacement(pictureRect: CGRect(
            x: -startX * size.width,
            y: -startY * size.height,
            width: size.width,
            height: size.height
        ))
    }

    /// The whole screen area behind the content, including the safe area.
    ///
    /// The safe area changes when the tab bar fades out, the whole area does not — so neither the
    /// picture nor the floor edge jumps.
    static func screen(content: CGSize, safeArea: EdgeInsets) -> CGSize {
        CGSize(
            width: content.width + safeArea.leading + safeArea.trailing,
            height: content.height + safeArea.top + safeArea.bottom
        )
    }

    /// Screen position at which the wall meets the floor.
    static func floorEdge(of backdrop: PlayerBackdrop, on screen: CGSize) -> CGFloat {
        guard let picture = backdrop.picture else {
            return screen.height * backdrop.floorEdge
        }
        return self.placement(of: picture, on: screen).y(atPictureHeight: backdrop.floorEdge)
    }

    /// Start of the visible window `[start, start + visible]` along one axis.
    ///
    /// - Parameters:
    ///   - visible: Fraction of the picture the screen shows along this axis.
    ///   - essential: Part of the picture that must not be cropped. If it is larger than the
    ///     window, the window is centered on it.
    ///   - accessories: Parts that should be fully visible or fully outside, never cropped.
    static func windowStart(
        visible: CGFloat,
        essential: ClosedRange<CGFloat>,
        accessories: [ClosedRange<CGFloat>] = []
    ) -> CGFloat {
        guard visible < 1 else {
            return 0
        }
        let lastStart = 1 - visible

        guard essential.upperBound - essential.lowerBound <= visible else {
            return (essential.lowerBound + essential.upperBound - visible) / 2
        }

        let earliest = max(0, essential.upperBound - visible)
        let latest = min(lastStart, essential.lowerBound)
        let center = lastStart / 2

        // Besides the center only those positions matter where an accessory just leaves
        // or just enters the window.
        let edges = accessories.flatMap { accessory in
            [
                accessory.lowerBound - visible,
                accessory.upperBound,
                accessory.upperBound - visible,
                accessory.lowerBound
            ]
        }
        let candidates = ([center] + edges).map { min(max($0, earliest), latest) }

        /// Fewest cropped accessories first, then closest to the center. If two positions are
        /// equally good, the one further left (or up) wins.
        func rank(_ start: CGFloat) -> [CGFloat] {
            let cropped = accessories.filter { self.isCropped($0, start: start, visible: visible) }
            return [CGFloat(cropped.count), abs(start - center), start]
        }
        return candidates.min { rank($0).lexicographicallyPrecedes(rank($1)) } ?? center
    }

    private static func isCropped(_ part: ClosedRange<CGFloat>, start: CGFloat, visible: CGFloat) -> Bool {
        let end = start + visible
        let isInside = part.lowerBound >= start - self.tolerance && part.upperBound <= end + self.tolerance
        let isOutside = part.upperBound <= start + self.tolerance || part.lowerBound >= end - self.tolerance
        return !isInside && !isOutside
    }

    /// Absorbs rounding errors where a part touches the window's edge exactly; far below one pixel.
    private static let tolerance: CGFloat = 0.000001
}

/// Where a backdrop picture lies on the screen, in screen coordinates.
struct BackdropPlacement: Equatable {
    /// Covers the whole screen and usually reaches beyond it.
    let pictureRect: CGRect

    /// Screen position of a height in the picture (0 = top edge, 1 = bottom edge).
    func y(atPictureHeight fraction: CGFloat) -> CGFloat {
        self.pictureRect.minY + fraction * self.pictureRect.height
    }
}
