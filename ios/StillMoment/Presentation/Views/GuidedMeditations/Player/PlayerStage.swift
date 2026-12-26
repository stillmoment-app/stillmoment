//
//  PlayerStage.swift
//  Still Moment
//
//  Presentation Layer - Arranges the player in front of the wall and on the floor of the
//  backdrop (ios-068).
//

import SwiftUI

/// Splits the screen at the floor edge of the backdrop: `wall` fills the space above it,
/// `floor` rests at the bottom of the screen.
///
/// The floor edge moves with the picture, so the waveform floats in front of the wall and the
/// button lies on the floor on every iPhone.
struct PlayerStage<Wall: View, Floor: View>: View {
    // MARK: Internal

    @ViewBuilder let wall: () -> Wall
    @ViewBuilder let floor: () -> Floor

    var body: some View {
        GeometryReader { proxy in
            let screen = BackdropFraming.screen(content: proxy.size, safeArea: proxy.safeAreaInsets)
            let floorEdge = BackdropFraming.floorEdge(of: self.backdrop, on: screen)

            PlayerStageLayout(floorEdge: floorEdge - proxy.safeAreaInsets.top) {
                VStack(spacing: 0) { self.wall() }
                VStack(spacing: 0) { self.floor() }
            }
        }
    }

    // MARK: Private

    @Environment(\.playerBackdrop)
    private var backdrop
}

/// Places exactly two subviews: wall content from the top, floor content at the bottom.
struct PlayerStageLayout: Layout {
    /// Floor edge measured from the top of the content area
    let floorEdge: CGFloat

    /// The wall content ends at the floor edge. If it needs more room (large text), it reaches
    /// below, but never into the floor content.
    static func wallHeight(
        floorEdge: CGFloat,
        needed: CGFloat,
        available: CGFloat,
        floorContent: CGFloat
    ) -> CGFloat {
        max(0, min(max(floorEdge, needed), available - floorContent))
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews _: Subviews, cache _: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal _: ProposedViewSize, subviews: Subviews, cache _: inout ()) {
        guard let wall = subviews.first, let floor = subviews.last, subviews.count == 2 else {
            return
        }
        let natural = ProposedViewSize(width: bounds.width, height: nil)
        let floorHeight = floor.sizeThatFits(natural).height
        let wallHeight = Self.wallHeight(
            floorEdge: self.floorEdge,
            needed: wall.sizeThatFits(natural).height,
            available: bounds.height,
            floorContent: floorHeight
        )

        wall.place(
            at: CGPoint(x: bounds.midX, y: bounds.minY),
            anchor: .top,
            proposal: ProposedViewSize(width: bounds.width, height: wallHeight)
        )
        floor.place(
            at: CGPoint(x: bounds.midX, y: bounds.maxY),
            anchor: .bottom,
            proposal: ProposedViewSize(width: bounds.width, height: floorHeight)
        )
    }
}
