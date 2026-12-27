//
//  WaveformTransportButton.swift
//  Still Moment
//
//  Presentation Layer — glass play/pause button of the player (shared-109, ios-068).
//

import SwiftUI

/// The 74×74 play/pause button on the floor of the backdrop: dark, translucent glass with a fine
/// bright border. Looks the same in both appearances because the floor is dark wood in both
/// versions of the picture.
struct WaveformTransportButton: View {
    // MARK: Internal

    let isPlaying: Bool
    let action: () -> Void

    var body: some View {
        Button {
            HapticFeedback.impact(.soft)
            self.action()
        } label: {
            ZStack {
                Circle()
                    .fill(.ultraThinMaterial)
                    .environment(\.colorScheme, .dark)
                Circle()
                    .fill(self.theme.glassFill)
                Circle()
                    .strokeBorder(self.theme.glassBorder, lineWidth: 1)

                Image(systemName: self.isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 28, weight: .medium))
                    .foregroundColor(self.theme.glassSymbol)
                    // Optical centering: the play triangle is right-heavy.
                    .offset(x: self.isPlaying ? 0 : 2)
            }
            .frame(width: Self.diameter, height: Self.diameter)
        }
        .buttonStyle(.plain)
    }

    // MARK: Private

    @Environment(\.themeColors)
    private var theme

    private static let diameter: CGFloat = 74
}
