//
//  PlayerWallLayout.swift
//  Still Moment
//
//  Presentation Layer - Measures the texts in front of the wall and places them (ios-068).
//

import SwiftUI

/// Playback: exactly three subviews — title, waveform, progress line with the remaining time.
/// Where they stand is decided by `PlayerWallArrangement`.
struct PlayerWallLayout: Layout {
    /// Place of the drawn progress line below the top of the third subview
    let lineOffset: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache _: inout ()) -> CGSize {
        let width = proposal.replacingUnspecifiedDimensions().width
        guard let content = self.content(of: subviews, width: width) else {
            return .zero
        }
        return CGSize(width: width, height: proposal.height ?? PlayerWallArrangement.neededHeight(for: content))
    }

    func placeSubviews(in bounds: CGRect, proposal _: ProposedViewSize, subviews: Subviews, cache _: inout ()) {
        guard let content = self.content(of: subviews, width: bounds.width) else {
            return
        }
        let arrangement = PlayerWallArrangement(content: content, height: bounds.height)
        subviews[0].place(on: arrangement.title, in: bounds)
        subviews[1].place(on: arrangement.waveform, in: bounds)
        subviews[2].place(on: arrangement.progress, in: bounds)
    }

    // MARK: Private

    private func content(of subviews: Subviews, width: CGFloat) -> PlayerWallArrangement.Content? {
        guard subviews.count == 3 else {
            return nil
        }
        let natural = ProposedViewSize(width: width, height: nil)
        let title = subviews[0].dimensions(in: natural)
        return PlayerWallArrangement.Content(
            titleHeight: title.height,
            titleBaseline: title[.lastTextBaseline],
            progressHeight: subviews[2].sizeThatFits(natural).height,
            lineOffset: self.lineOffset
        )
    }
}

/// Preparation: exactly two subviews — title and ring. Where they stand is decided by
/// `PreRollWallArrangement`.
struct PreRollWallLayout: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache _: inout ()) -> CGSize {
        let width = proposal.replacingUnspecifiedDimensions().width
        guard let titleHeight = self.titleHeight(of: subviews, width: width) else {
            return .zero
        }
        return CGSize(
            width: width,
            height: proposal.height ?? PreRollWallArrangement.neededHeight(titleHeight: titleHeight)
        )
    }

    func placeSubviews(in bounds: CGRect, proposal _: ProposedViewSize, subviews: Subviews, cache _: inout ()) {
        guard let titleHeight = self.titleHeight(of: subviews, width: bounds.width) else {
            return
        }
        let arrangement = PreRollWallArrangement(titleHeight: titleHeight, height: bounds.height)
        subviews[0].place(on: arrangement.title, in: bounds)
        subviews[1].place(on: arrangement.ring, in: bounds)
    }

    // MARK: Private

    private func titleHeight(of subviews: Subviews, width: CGFloat) -> CGFloat? {
        guard subviews.count == 2 else {
            return nil
        }
        return subviews[0].sizeThatFits(ProposedViewSize(width: width, height: nil)).height
    }
}

private extension LayoutSubview {
    func place(on span: WallSpan, in bounds: CGRect) {
        self.place(
            at: CGPoint(x: bounds.midX, y: bounds.minY + span.top),
            anchor: .top,
            proposal: ProposedViewSize(width: bounds.width, height: span.height)
        )
    }
}
