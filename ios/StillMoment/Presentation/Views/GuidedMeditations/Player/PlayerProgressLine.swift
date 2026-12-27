//
//  PlayerProgressLine.swift
//  Still Moment
//
//  Presentation Layer - Fine progress line with a pearl over the whole meditation (ios-068).
//

import SwiftUI

/// Shows how much of the playable range has been played. What a touch on it means is decided by
/// `ProgressLineTouch`.
struct PlayerProgressLine: View {
    // MARK: Internal

    /// Played share (0…1)
    let progress: Double
    let onTouch: (ProgressLineTouch.Action) -> Void

    var body: some View {
        ZStack(alignment: .leading) {
            Capsule()
                .fill(self.theme.progressLineTrack)
                .frame(height: 1)
            Capsule()
                .fill(self.theme.backdropAccent)
                .frame(width: Self.lineWidth * self.progress, height: 1.5)
            Circle()
                .fill(self.theme.backdropAccent)
                .frame(width: Self.pearlDiameter, height: Self.pearlDiameter)
                .offset(x: Self.lineWidth * self.progress - Self.pearlDiameter / 2)
        }
        .frame(width: Self.lineWidth)
        .padding(.horizontal, Self.touchMargin)
        .frame(height: Self.touchHeight)
        .contentShape(Rectangle())
        .interruptibleDrag(
            onChanged: { value in
                var touch = self.touch ?? Self.newTouch
                let action = touch.moved(to: value.location.x, sideways: value.translation.width)
                self.touch = touch
                action.map(self.onTouch)
            },
            onEnded: { value in
                var touch = self.touch ?? Self.newTouch
                self.touch = nil
                touch.lifted(at: value.location).map(self.onTouch)
            },
            onInterrupted: {
                var touch = self.touch ?? Self.newTouch
                self.touch = nil
                touch.interrupted().map(self.onTouch)
            }
        )
    }

    /// Height of the touch area; the line runs through its middle.
    static let touchHeight: CGFloat = 44

    // MARK: Private

    @Environment(\.themeColors)
    private var theme

    private static let lineWidth: CGFloat = 240
    private static let pearlDiameter: CGFloat = 8
    private static let touchMargin: CGFloat = 24

    @State private var touch: ProgressLineTouch?

    private static var newTouch: ProgressLineTouch {
        ProgressLineTouch(
            lineWidth: self.lineWidth,
            area: CGSize(width: self.lineWidth + 2 * self.touchMargin, height: self.touchHeight)
        )
    }
}
