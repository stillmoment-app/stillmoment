//
//  TimerSkyArrangement.swift
//  Still Moment
//
//  Presentation Layer - Where text and moon of the running timer stand in the sky (ios-073).
//

import SwiftUI

/// Places the text block and the round below it (moon or countdown ring) in the free sky.
///
/// The text hangs from the top, the round stands above the end of the sky. Moon and ring share
/// the same lower line as long as there is room for it: on every iPhone at the standard text size.
/// Where room is short (large text on a small iPhone, display zoom) the larger ring may end a
/// little lower than the moon.
/// All positions are coordinates of the **whole** screen — see `BackdropFraming.screen(...)`.
struct TimerSkyArrangement: Equatable {
    // MARK: Lifecycle

    /// - Parameters:
    ///   - screenHeight: Height of the whole screen.
    ///   - contentTop: Where the content area begins, below the navigation bar.
    ///   - skyEnd: Where the free sky ends — see `BackdropFraming.skyEnd(of:on:)`.
    ///   - textHeight: Measured height of the text block.
    ///   - roundDiameter: Diameter of the moon or the countdown ring.
    init(
        screenHeight: CGFloat,
        contentTop: CGFloat,
        skyEnd: CGFloat,
        textHeight: CGFloat,
        roundDiameter: CGFloat
    ) {
        let textTop = contentTop + Self.spaceAboveText
        let roundBottom = skyEnd - Self.freeSkyFraction * screenHeight

        // Where the room is too short, the space above the text gives way first, then the free
        // sky. Only then does the round reach into the text; cushion and candle stay clear.
        let needed = textTop + textHeight + Self.spaceBelowText + roundDiameter
        let missing = max(0, needed - roundBottom)
        let fromTop = min(missing, Self.spaceAboveText - Self.minimumSpaceAboveText)
        let fromSky = min(missing - fromTop, max(0, skyEnd - Self.minimumFreeSky - roundBottom))

        self.textTop = textTop - fromTop
        self.roundBottom = roundBottom + fromSky
        self.roundTop = self.roundBottom - roundDiameter
    }

    // MARK: Internal

    let textTop: CGFloat
    let roundTop: CGFloat
    let roundBottom: CGFloat

    static func moonDiameter(screenHeight: CGFloat) -> CGFloat {
        self.isSmall(screenHeight) ? 180 : 220
    }

    static func countdownDiameter(screenHeight: CGFloat) -> CGFloat {
        self.isSmall(screenHeight) ? 240 : 280
    }

    /// Largest text size that still fits above the round. Limited only where the sky is scarce.
    static func largestTextSize(screenHeight: CGFloat) -> DynamicTypeSize {
        self.isSmall(screenHeight) ? .accessibility2 : .accessibility5
    }

    // MARK: Private

    private static let spaceAboveText: CGFloat = 30
    private static let minimumSpaceAboveText: CGFloat = 12
    private static let spaceBelowText: CGFloat = 12
    /// Sky between the round and the end of the sky, as a fraction of the screen height
    private static let freeSkyFraction: CGFloat = 0.11
    private static let minimumFreeSky: CGFloat = 16

    /// Decided by the whole screen, because the content area grows while the tab bar fades out.
    private static func isSmall(_ screenHeight: CGFloat) -> Bool {
        screenHeight < 820
    }
}
