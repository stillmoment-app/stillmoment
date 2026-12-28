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

    /// Tabbar-Hintergrund nach Handover (shared-094).
    ///
    /// Durchgehende, opake Bar (kein iOS-26-Pill) — passend zur App-Philosophie
    /// und vermeidet den iOS-26-Scroll-Edge-Effekt, bei dem Content unter
    /// transparenten Bars durchschimmern wuerde.
    private var tabBarTint: Color {
        self.resolvedColors.tabBarBackground
    }
}
