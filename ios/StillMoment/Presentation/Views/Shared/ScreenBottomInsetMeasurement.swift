//
//  ScreenBottomInsetMeasurement.swift
//  Still Moment
//
//  Presentation Layer - The bottom safe area of the screen itself, measured outside the tabs
//

import SwiftUI

// MARK: - Environment

/// The bottom safe area of the screen itself: the home indicator, or 0 on an iPhone with a
/// home button. Neither the tab bar nor the keyboard is part of it.
///
/// Inside a tab the safe area also contains the tab bar up to iOS 18, and it changes while
/// the tab bar fades — this value does not. `nil` where nothing measures it (previews).
private struct ScreenBottomInsetEnvironmentKey: EnvironmentKey {
    static let defaultValue: CGFloat? = nil
}

extension EnvironmentValues {
    var screenBottomInset: CGFloat? {
        get { self[ScreenBottomInsetEnvironmentKey.self] }
        set { self[ScreenBottomInsetEnvironmentKey.self] = newValue }
    }
}

// MARK: - Measuring

extension View {
    /// Measures the bottom safe area around this view and hands it to everything inside as
    /// `screenBottomInset`. Belongs around the tab view, exactly once.
    func measuringScreenBottomInset() -> some View {
        modifier(ScreenBottomInsetMeasurement())
    }
}

private struct ScreenBottomInsetMeasurement: ViewModifier {
    @State private var inset: CGFloat?

    func body(content: Content) -> some View {
        content
            .environment(\.screenBottomInset, self.inset)
            .background(
                GeometryReader { proxy in
                    Color.clear.preference(key: ScreenBottomInsetKey.self, value: proxy.safeAreaInsets.bottom)
                }
                // The keyboard is not part of the screen's edge
                .ignoresSafeArea(.keyboard)
            )
            .onPreferenceChange(ScreenBottomInsetKey.self) { self.inset = $0 }
    }
}

/// Optional, so that a measured 0 (home button) differs from "not measured yet" and is
/// reported as a change.
private struct ScreenBottomInsetKey: PreferenceKey {
    static let defaultValue: CGFloat? = nil

    static func reduce(value: inout CGFloat?, nextValue: () -> CGFloat?) {
        value = nextValue() ?? value
    }
}
