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

    @State private var screenBottomInset: CGFloat?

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
            .environment(\.screenBottomInset, self.screenBottomInset)
            .background(
                // Gemessen ausserhalb der Tab-Ansicht: der untere Rand ohne Tab-Leiste.
                GeometryReader { proxy in
                    Color.clear.preference(key: ScreenBottomInsetKey.self, value: proxy.safeAreaInsets.bottom)
                }
            )
            .onPreferenceChange(ScreenBottomInsetKey.self) { self.screenBottomInset = $0 }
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

// MARK: - Screen Bottom Inset

/// The bottom safe area of the screen itself (home indicator), without the tab bar.
///
/// Inside a tab the safe area also contains the tab bar up to iOS 18, and it changes while
/// the tab bar fades — this value does not. `nil` where it was not measured (previews).
private struct ScreenBottomInsetEnvironmentKey: EnvironmentKey {
    static let defaultValue: CGFloat? = nil
}

extension EnvironmentValues {
    var screenBottomInset: CGFloat? {
        get { self[ScreenBottomInsetEnvironmentKey.self] }
        set { self[ScreenBottomInsetEnvironmentKey.self] = newValue }
    }
}

private struct ScreenBottomInsetKey: PreferenceKey {
    static let defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}
