//
//  PictureWindow.swift
//  Still Moment
//
//  Domain Model - The rule for which part of a picture stays visible along one axis (ios-069).
//

import Foundation

/// Decides which part of a picture stays visible where it does not fit as a whole.
///
/// The visible window stays as close to its preferred position as possible while keeping the
/// essential part in full view. Player and lock screen cover crop the same picture to different
/// formats and with different preferences — both by this rule.
/// All positions are fractions of the picture's extent along the axis (0…1).
enum PictureWindow {
    // MARK: Internal

    /// Start of the visible window `[start, start + visible]` along one axis.
    ///
    /// - Parameters:
    ///   - visible: Fraction of the picture that is shown along this axis.
    ///   - essential: Part of the picture that must not be cropped. If it is larger than the
    ///     window, the window is centered on it.
    ///   - accessories: Parts that should be fully visible or fully outside, never cropped.
    ///   - preferredStart: Where the window starts if nothing forces it away; without a value it
    ///     is centered in the picture.
    static func start<Fraction: BinaryFloatingPoint>(
        visible: Fraction,
        essential: ClosedRange<Fraction>,
        accessories: [ClosedRange<Fraction>] = [],
        preferredStart: Fraction? = nil
    ) -> Fraction {
        guard visible < 1 else {
            return 0
        }
        let lastStart = 1 - visible

        guard essential.upperBound - essential.lowerBound <= visible else {
            return (essential.lowerBound + essential.upperBound - visible) / 2
        }

        let earliest = max(0, essential.upperBound - visible)
        let latest = min(lastStart, essential.lowerBound)
        let preferred = preferredStart ?? lastStart / 2

        // Besides the preferred position only those matter where an accessory just leaves
        // or just enters the window.
        let edges = accessories.flatMap { accessory in
            [
                accessory.lowerBound - visible,
                accessory.upperBound,
                accessory.upperBound - visible,
                accessory.lowerBound
            ]
        }
        let candidates = ([preferred] + edges).map { min(max($0, earliest), latest) }

        /// Fewest cropped accessories first, then closest to the preferred position. If two
        /// positions are equally good, the one further left (or up) wins.
        func rank(_ start: Fraction) -> [Fraction] {
            let cropped = accessories.filter { self.isCropped($0, start: start, visible: visible) }
            return [Fraction(cropped.count), abs(start - preferred), start]
        }
        return candidates.min { rank($0).lexicographicallyPrecedes(rank($1)) } ?? preferred
    }

    // MARK: Private

    /// Absorbs rounding errors where a part touches the window's edge exactly; far below one pixel.
    private static let tolerance = 0.000001

    private static func isCropped<Fraction: BinaryFloatingPoint>(
        _ part: ClosedRange<Fraction>,
        start: Fraction,
        visible: Fraction
    ) -> Bool {
        let tolerance = Fraction(self.tolerance)
        let end = start + visible
        let isInside = part.lowerBound >= start - tolerance && part.upperBound <= end + tolerance
        let isOutside = part.upperBound <= start + tolerance || part.lowerBound >= end - tolerance
        return !isInside && !isOutside
    }
}
