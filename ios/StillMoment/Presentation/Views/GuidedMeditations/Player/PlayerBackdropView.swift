//
//  PlayerBackdropView.swift
//  Still Moment
//
//  Presentation Layer - Draws the backdrop of the player (ios-068).
//

import SwiftUI

/// Fills the whole screen with the backdrop: the background gradient of the app and, if the
/// backdrop has one, its picture with the scrim on top.
///
/// Depends on nothing but the backdrop, so the crop is not recalculated with every position tick.
/// Purely decorative — hidden from VoiceOver.
struct PlayerBackdropView: View {
    // MARK: Internal

    let backdrop: PlayerBackdrop

    var body: some View {
        ZStack {
            self.theme.backgroundGradient

            if let picture = self.backdrop.picture {
                GeometryReader { proxy in
                    self.pictureLayer(picture, screen: proxy.size)
                }
                .transition(.opacity)
                // While fading out a view loses its place in the stack; without this the gradient
                // would cover the picture at once.
                .zIndex(1)
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    // MARK: Private

    @Environment(\.themeColors)
    private var theme
    @Environment(\.colorScheme)
    private var colorScheme

    /// - Parameter screen: The whole screen, because this view ignores the safe area.
    private func pictureLayer(_ picture: BackdropPicture, screen: CGSize) -> some View {
        let version = picture.version(for: self.colorScheme)
        let rect = BackdropFraming.placement(of: picture, on: screen).pictureRect

        return Image(decorative: version.imageName)
            .resizable()
            .frame(width: rect.width, height: rect.height)
            .offset(x: rect.minX, y: rect.minY)
            .frame(width: screen.width, height: screen.height, alignment: .topLeading)
            .clipped()
            .overlay(self.scrim(version.scrim))
    }

    private func scrim(_ stops: [BackdropPicture.ScrimStop]) -> LinearGradient {
        LinearGradient(
            stops: stops.map { stop in
                Gradient.Stop(color: self.theme.backdropScrim.opacity(stop.opacity), location: stop.location)
            },
            startPoint: .top,
            endPoint: .bottom
        )
    }
}
