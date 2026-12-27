//
//  PlayerWallArrangement.swift
//  Still Moment
//
//  Presentation Layer - Pure rules for what stands where in front of the wall (ios-068).
//

import CoreGraphics

/// A vertical stretch in front of the wall, measured from the top of the content area
struct WallSpan: Equatable {
    let top: CGFloat
    let height: CGFloat

    var bottom: CGFloat {
        self.top + self.height
    }

    var center: CGFloat {
        self.top + self.height / 2
    }
}

/// Playback: the title at the top, the progress line with the remaining time just above the floor
/// edge, the waveform exactly halfway between the two.
///
/// "Halfway" is what the eye sees: from the baseline of the last title line to the drawn progress
/// line. The room for descenders and the invisible touch area of the line do not count.
struct PlayerWallArrangement: Equatable {
    /// What was measured from the texts
    struct Content {
        let titleHeight: CGFloat
        /// Baseline of the last title line
        let titleBaseline: CGFloat
        /// Progress line with its touch area and the remaining time below it
        let progressHeight: CGFloat
        /// Place of the drawn line below the top of that block
        let lineOffset: CGFloat

        /// Kept free above and below the waveform: neither the title nor the touch area of the
        /// line reaches into it.
        fileprivate var clearance: CGFloat {
            max(self.titleHeight - self.titleBaseline + Self.minGapBelowTitle, self.lineOffset)
        }

        private static let minGapBelowTitle: CGFloat = 12
    }

    let title: WallSpan
    let waveform: WallSpan
    let progress: WallSpan

    init(content: Content, height: CGFloat) {
        // Where even the lowest waveform does not fit, the texts keep their place.
        let line = max(
            height - Self.gapAboveFloor - content.progressHeight + content.lineOffset,
            content.titleBaseline + 2 * content.clearance
        )
        let waveformHeight = min(Self.maxWaveformHeight, line - content.titleBaseline - 2 * content.clearance)
        let center = (content.titleBaseline + line) / 2

        self.title = WallSpan(top: 0, height: content.titleHeight)
        self.waveform = WallSpan(top: center - waveformHeight / 2, height: waveformHeight)
        self.progress = WallSpan(top: line - content.lineOffset, height: content.progressHeight)
    }

    /// The smallest height that still shows a recognizable waveform between the texts
    static func neededHeight(for content: Content) -> CGFloat {
        content.titleBaseline + 2 * content.clearance + self.minWaveformHeight
            + content.progressHeight - content.lineOffset + self.gapAboveFloor
    }

    // MARK: Private

    private static let maxWaveformHeight: CGFloat = 140
    private static let minWaveformHeight: CGFloat = 60
    private static let gapAboveFloor: CGFloat = 20
}

/// Preparation: the title at the top, the ring below it, ending above the floor edge.
struct PreRollWallArrangement: Equatable {
    let title: WallSpan
    let ring: WallSpan

    init(titleHeight: CGFloat, height: CGFloat) {
        let room = height - titleHeight
        let gaps = min(max(room - Self.diameterBeforeGapsShrink, Self.minGaps), Self.maxGaps)
        let diameter = min(Self.maxDiameter, max(0, room - gaps))

        self.title = WallSpan(top: 0, height: titleHeight)
        self.ring = WallSpan(top: titleHeight + Self.shareOfGapAbove * gaps, height: diameter)
    }

    /// The smallest height at which the countdown in the ring stays readable
    static func neededHeight(titleHeight: CGFloat) -> CGFloat {
        titleHeight + self.minGaps + self.minDiameter
    }

    // MARK: Private

    private static let maxDiameter: CGFloat = 280
    private static let minDiameter: CGFloat = 120
    /// Gaps above and below the ring together. Where room is short they give way first, then
    /// the ring gets smaller.
    private static let maxGaps: CGFloat = 40
    private static let minGaps: CGFloat = 20
    private static let diameterBeforeGapsShrink: CGFloat = 220
    private static let shareOfGapAbove: CGFloat = 0.7
}
