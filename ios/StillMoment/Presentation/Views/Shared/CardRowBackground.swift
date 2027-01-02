//
//  CardRowBackground.swift
//  Still Moment
//
//  Presentation Layer - Card row background with visual separation.
//
//  Provides visual elevation for list row cards.
//
//  Beide Modi nutzen denselben Doppelschatten-Mechanismus (Contact + Body),
//  jeweils in warmer Erd-/Schwarz-Toenung. Im Dark ist der Lift zusaetzlich
//  durch eine warm-getoente Border verstaerkt — der Card-Hintergrund ist
//  bereits heller als der Mittel-Gradient, der Border zieht die Kante warm.
//

import SwiftUI
import UIKit

/// Card row background that provides visual separation from the gradient background.
///
/// Used as `.listRowBackground()` replacement in `.insetGrouped` lists.
struct CardRowBackground: View {
    let theme: ThemeColors
    let colorScheme: ColorScheme

    var isHighlighted = false

    var body: some View {
        self.theme.cardBackground
            .modifier(LiftedCardShadow(theme: self.theme, isDark: self.colorScheme == .dark))
            .overlay(self.highlight)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(self.theme.cardBorder, lineWidth: 0.5)
            )
    }

    /// Is there at once and fades away; nothing moves.
    private var highlight: some View {
        self.theme.accentBubbleBackground
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(self.theme.accentBannerBorder, lineWidth: 1)
            )
            .opacity(self.isHighlighted ? 1 : 0)
            .animation(self.isHighlighted ? nil : .easeOut(duration: 0.6), value: self.isHighlighted)
    }
}

// MARK: - Lifted Card Shadow

/// Warm double-shadow ViewModifier (Contact + Body).
///
/// Hell kommt der Ton aus `cardShadow`, dunkel ist der Schatten schwarz. Die Deckkraefte
/// gehoeren zur Form des Doppelschattens und stehen deshalb hier.
struct LiftedCardShadow: ViewModifier {
    let theme: ThemeColors
    let isDark: Bool

    func body(content: Content) -> some View {
        if self.isDark {
            content
                .shadow(color: Color.black.opacity(0.25), radius: 2, x: 0, y: 1)
                .shadow(color: Color.black.opacity(0.30), radius: 20, x: 0, y: 8)
        } else {
            content
                .shadow(color: self.warmShadow(opacity: 0.06), radius: 2, x: 0, y: 1)
                .shadow(color: self.warmShadow(opacity: 0.10), radius: 16, x: 0, y: 6)
        }
    }

    /// `Color.opacity` wuerde die Deckkraft des Tokens nur weiter abschwaechen, statt sie zu ersetzen.
    private func warmShadow(opacity: CGFloat) -> Color {
        Color(UIColor(self.theme.cardShadow).withAlphaComponent(opacity))
    }
}

// MARK: - ViewModifier

/// ViewModifier that applies themed card row background based on color scheme.
///
/// Reads `@Environment(\.themeColors)` and `@Environment(\.colorScheme)`,
/// then applies the appropriate visual separation style.
private struct CardRowBackgroundModifier: ViewModifier {
    let isHighlighted: Bool

    @Environment(\.themeColors)
    private var theme
    @Environment(\.colorScheme)
    private var colorScheme

    func body(content: Content) -> some View {
        content.listRowBackground(
            CardRowBackground(
                theme: self.theme,
                colorScheme: self.colorScheme,
                isHighlighted: self.isHighlighted
            )
        )
    }
}

// MARK: - View Extension

extension View {
    /// Apply themed card row background with visual separation.
    ///
    /// - Parameter isHighlighted: Tints the card, for a meditation that was just added
    func cardRowBackground(isHighlighted: Bool = false) -> some View {
        modifier(CardRowBackgroundModifier(isHighlighted: isHighlighted))
    }
}
