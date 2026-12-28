//
//  TimerSkyStage.swift
//  Still Moment
//
//  Presentation Layer - Arranges the running timer in the sky of its backdrop (ios-073).
//

import SwiftUI

/// Shows a text block and a round below it (moon or countdown ring) in the free sky of the
/// backdrop. Where they stand is decided by `TimerSkyArrangement`.
///
/// Counts in coordinates of the whole screen, so nothing jumps while the tab bar fades out.
struct TimerSkyStage<TextBlock: View, Round: View>: View {
    // MARK: Internal

    /// Diameter of the round for a screen height
    let diameter: (_ screenHeight: CGFloat) -> CGFloat
    /// Both receive the diameter of the round
    @ViewBuilder let text: (CGFloat) -> TextBlock
    @ViewBuilder let round: (CGFloat) -> Round

    var body: some View {
        GeometryReader { proxy in
            let screen = BackdropFraming.screen(content: proxy.size, safeArea: proxy.safeAreaInsets)
            let diameter = self.diameter(screen.height)

            TimerSkyLayout(
                screenHeight: screen.height,
                contentTop: proxy.safeAreaInsets.top,
                skyEnd: BackdropFraming.skyEnd(of: self.backdrop, on: screen),
                roundDiameter: diameter
            ) {
                VStack(spacing: 0) { self.text(diameter) }
                ZStack { self.round(diameter) }
            }
        }
        // Even larger text would not fit above the moon on small iPhones. `DisplayNumeral` stops
        // growing at the same size.
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    // MARK: Private

    @Environment(\.timerBackdrop)
    private var backdrop
}

/// Measures the text and places exactly two subviews: text block and round.
private struct TimerSkyLayout: Layout {
    let screenHeight: CGFloat
    /// Top of the content area on the screen; the bounds of this layout begin there
    let contentTop: CGFloat
    let skyEnd: CGFloat
    /// Not measured: the glow of the moon makes its view larger than the moon.
    let roundDiameter: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews _: Subviews, cache _: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal _: ProposedViewSize, subviews: Subviews, cache _: inout ()) {
        guard let text = subviews.first, let round = subviews.last, subviews.count == 2 else {
            return
        }
        let natural = ProposedViewSize(width: bounds.width, height: nil)
        let textHeight = text.sizeThatFits(natural).height
        let arrangement = TimerSkyArrangement(
            screenHeight: self.screenHeight,
            contentTop: self.contentTop,
            skyEnd: self.skyEnd,
            textHeight: textHeight,
            roundDiameter: self.roundDiameter
        )
        let screenTop = bounds.minY - self.contentTop

        text.place(
            at: CGPoint(x: bounds.midX, y: screenTop + arrangement.textTop),
            anchor: .top,
            proposal: ProposedViewSize(width: bounds.width, height: textHeight)
        )
        round.place(
            at: CGPoint(x: bounds.midX, y: screenTop + (arrangement.roundTop + arrangement.roundBottom) / 2),
            anchor: .center,
            proposal: .unspecified
        )
    }
}
