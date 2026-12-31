//
//  ThemeRootView.swift
//  Still Moment
//
//  Presentation Layer - Root view that resolves and injects theme colors into the environment.
//

import SwiftUI

/// Hands the colors of the current appearance to everything below it.
///
/// Light and dark can change at any time, even while the app is in the background: iOS takes
/// app switcher pictures in both versions on the way out. The change therefore only travels
/// through the environment. Never tie the identity of `content` to the colors (`.id`) — that
/// rebuilds every screen and ends a running meditation (ios-070).
struct ThemeRootView<Content: View>: View {
    @EnvironmentObject private var themeManager: ThemeManager
    @Environment(\.colorScheme)
    private var colorScheme

    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    private var resolvedColors: ThemeColors {
        self.themeManager.resolvedColors(for: self.colorScheme)
    }

    var body: some View {
        self.content
            .environment(\.themeColors, self.resolvedColors)
            .tint(self.resolvedColors.interactive)
            .toolbarBackground(self.tabBarTint, for: .tabBar)
            .toolbarBackground(.visible, for: .tabBar)
            .preferredColorScheme(self.themeManager.preferredColorScheme)
    }

    /// Hintergrundfarbe der Tab-Leiste.
    ///
    /// Bis iOS 18 ist die Leiste damit durchgehend und deckend. Ab iOS 26 zeichnet das
    /// System sie als schwebende Glas-Leiste; scrollende Inhalte enden deshalb mit
    /// `scrollsBetweenBars()` ueber ihr, statt unter ihr durchzuscheinen.
    private var tabBarTint: Color {
        self.resolvedColors.tabBarBackground
    }
}
