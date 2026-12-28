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

    /// Whether the tab bar is hidden for what is shown — it may still be on its way out
    var tabBarLeaves = false
    @ViewBuilder let wall: () -> Wall
    @ViewBuilder let floor: () -> Floor

    var body: some View {
        GeometryReader { proxy in
            let screen = BackdropFraming.screen(content: proxy.size, safeArea: proxy.safeAreaInsets)
            let floorEdge = BackdropFraming.floorEdge(of: self.backdrop, on: screen)

            let floorDrop = PlayerStageLayout.floorDrop(
                safeAreaBottom: proxy.safeAreaInsets.bottom,
                screenBottomInset: self.screenBottomInset,
                tabBarLeaves: self.tabBarLeaves
            )

            PlayerStageLayout(floorEdge: floorEdge - proxy.safeAreaInsets.top, floorDrop: floorDrop) {
                VStack(spacing: 0) { self.wall() }
                VStack(spacing: 0) { self.floor() }
            }
        }
    }

    // MARK: Private

    @Environment(\.playerBackdrop)
    private var backdrop
    @Environment(\.screenBottomInset)
    private var screenBottomInset
}

/// Places exactly two subviews: wall content from the top, floor content at the bottom.
struct PlayerStageLayout: Layout {
    /// Floor edge measured from the top of the content area
    let floorEdge: CGFloat
    /// How far the floor content reaches below the content area, see `floorDrop(...)`
    var floorDrop: CGFloat = 0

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

    /// How far the floor content reaches below the content area, into the room the tab bar
    /// still takes up.
    ///
    /// Up to iOS 18 the tab bar counts towards the safe area and only leaves after the player
    /// has opened. The content is there from the first frame (ios-071), so the button would
    /// first stand above the tab bar and then jump down. It takes its final place at once.
    static func floorDrop(safeAreaBottom: CGFloat, screenBottomInset: CGFloat?, tabBarLeaves: Bool) -> CGFloat {
        guard tabBarLeaves, let screenBottomInset else {
            return 0
        }
        return max(0, safeAreaBottom - screenBottomInset)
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
            available: bounds.height + self.floorDrop,
            floorContent: floorHeight
        )

        wall.place(
            at: CGPoint(x: bounds.midX, y: bounds.minY),
            anchor: .top,
            proposal: ProposedViewSize(width: bounds.width, height: wallHeight)
        )
        floor.place(
            at: CGPoint(x: bounds.midX, y: bounds.maxY + self.floorDrop),
            anchor: .bottom,
            proposal: ProposedViewSize(width: bounds.width, height: floorHeight)
        )
    }
}
