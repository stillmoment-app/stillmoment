//
//  TabBarTheme.swift
//  Still Moment
//
//  Presentation Layer - Colors of the tab bar, which UIKit draws.
//

import SwiftUI
import UIKit

/// Gives the UIKit tab bar the theme's colors: background, accent for the active tab,
/// dimmed text color for the others. The background is opaque up to iOS 18; from iOS 26 the
/// system draws the bar as floating glass and scrolling content shows through it.
///
/// The tab bar does not read `@Environment(\.themeColors)`. It gets each color in both versions
/// instead and picks the matching one itself whenever light and dark change. So the theme never
/// has to rebuild the view tree for it — that would end a running meditation (ios-070).
enum TabBarTheme {
    /// Inactive tabs stay readable but clearly behind the active one (ios-038).
    static let inactiveItemOpacity: CGFloat = 0.6

    /// Call once at launch: `UIAppearance` only reaches tab bars created afterwards.
    ///
    /// `scrollEdgeAppearance` is set as well, otherwise iOS 18 falls back to its grey standard
    /// material as soon as content touches the bar.
    @MainActor
    static func install() {
        let active = self.adaptiveColor { UIColor($0.interactive) }
        let inactive = self.adaptiveColor {
            UIColor($0.textSecondary).withAlphaComponent(self.inactiveItemOpacity)
        }

        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = self.adaptiveColor { UIColor($0.tabBarBackground) }

        for itemAppearance in [
            appearance.stackedLayoutAppearance,
            appearance.inlineLayoutAppearance,
            appearance.compactInlineLayoutAppearance
        ] {
            itemAppearance.normal.iconColor = inactive
            itemAppearance.normal.titleTextAttributes = [.foregroundColor: inactive]
            itemAppearance.selected.iconColor = active
            itemAppearance.selected.titleTextAttributes = [.foregroundColor: active]
        }

        let tabBar = UITabBar.appearance()
        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance
        tabBar.tintColor = active
        tabBar.unselectedItemTintColor = inactive
    }

    /// One color with a light and a dark version.
    ///
    /// UIKit may pick the version on any thread. Both are therefore read here, up front; the
    /// block only chooses between two finished colors.
    private static func adaptiveColor(_ color: (ThemeColors) -> UIColor) -> UIColor {
        let light = color(.light)
        let dark = color(.dark)
        return UIColor { @Sendable traits in
            traits.userInterfaceStyle == .dark ? dark : light
        }
    }
}
