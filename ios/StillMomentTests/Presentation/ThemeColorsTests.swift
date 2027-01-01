//
//  ThemeColorsTests.swift
//  Still Moment
//
//  Unit tests for ThemeColors resolution and derived tokens.
//

import SwiftUI
import UIKit
import XCTest
@testable import StillMoment

final class ThemeColorsTests: XCTestCase {
    func testResolveLight() {
        let colors = ThemeColors.resolve(colorScheme: .light)
        XCTAssertEqual(colors, .light)
    }

    func testResolveDark() {
        let colors = ThemeColors.resolve(colorScheme: .dark)
        XCTAssertEqual(colors, .dark)
    }

    func testLightAndDarkAreDifferent() {
        XCTAssertNotEqual(ThemeColors.light, ThemeColors.dark)
    }

    // MARK: - Banner Tokens (shared-039b)

    func testAccentBannerBackgroundDerivesFromInteractive() {
        let theme = ThemeColors.light
        XCTAssertEqual(theme.accentBannerBackground, theme.interactive.opacity(0.10))
    }

    func testAccentBannerBorderDerivesFromInteractive() {
        let theme = ThemeColors.light
        XCTAssertEqual(theme.accentBannerBorder, theme.interactive.opacity(0.28))
    }

    func testAccentBubbleBackgroundDerivesFromInteractive() {
        let theme = ThemeColors.light
        XCTAssertEqual(theme.accentBubbleBackground, theme.interactive.opacity(0.18))
    }

    func testBannerTokensFollowThemeAcrossPalettes() {
        let palettes: [ThemeColors] = [.light, .dark]
        for theme in palettes {
            XCTAssertEqual(theme.accentBannerBackground, theme.interactive.opacity(0.10))
            XCTAssertEqual(theme.accentBannerBorder, theme.interactive.opacity(0.28))
            XCTAssertEqual(theme.accentBubbleBackground, theme.interactive.opacity(0.18))
        }
    }

    // MARK: - Breath Dial Tokens (shared-086)

    func testDialActiveArcUsesInteractive() {
        let theme = ThemeColors.light
        XCTAssertEqual(theme.dialActiveArc, theme.interactive)
    }

    func testDialActiveArcFollowsThemeAcrossPalettes() {
        let palettes: [ThemeColors] = [.light, .dark]
        for theme in palettes {
            XCTAssertEqual(theme.dialActiveArc, theme.interactive)
        }
    }

    // MARK: - Settings List Tokens (shared-089 / shared-094)

    func testSettingsDividerIsAliasOfDivider() {
        let theme = ThemeColors.light
        XCTAssertEqual(theme.settingsDivider, theme.divider)
    }

    func testSettingsValueAccentMatchesInteractive() {
        let theme = ThemeColors.light
        XCTAssertEqual(theme.settingsValueAccent, theme.interactive)
    }

    func testSettingsTokensFollowThemeAcrossPalettes() {
        let palettes: [ThemeColors] = [.light, .dark]
        for theme in palettes {
            XCTAssertEqual(theme.settingsDivider, theme.divider)
            XCTAssertEqual(theme.settingsValueAccent, theme.interactive)
        }
    }

    // MARK: - Refinement Tokens (shared-094)

    func testPlayGradientDiffersBetweenLightAndDark() {
        XCTAssertNotEqual(ThemeColors.light.playGradientTop, ThemeColors.dark.playGradientTop)
        XCTAssertNotEqual(ThemeColors.light.playGradientBot, ThemeColors.dark.playGradientBot)
    }

    func testPlayGradientTopIsLighterThanBottom() {
        let palettes: [(ThemeColors, String)] = [(.light, "Light"), (.dark, "Dark")]
        for (palette, name) in palettes {
            let topLum = Self.luminance(of: palette.playGradientTop)
            let botLum = Self.luminance(of: palette.playGradientBot)
            XCTAssertGreaterThan(
                topLum,
                botLum,
                "\(name): playGradientTop should be lighter than playGradientBot for plastic effect"
            )
        }
    }

    func testDividerIsSetInBothPalettes() {
        for palette in [ThemeColors.light, ThemeColors.dark] {
            let uiColor = UIColor(palette.divider)
            var alpha: CGFloat = 0
            uiColor.getRed(nil, green: nil, blue: nil, alpha: &alpha)
            XCTAssertGreaterThan(alpha, 0, "Divider must not be clear")
        }
    }

    func testDividerDiffersBetweenLightAndDark() {
        XCTAssertNotEqual(ThemeColors.light.divider, ThemeColors.dark.divider)
    }

    func testTextOnInteractiveLightMatchesTheCard() {
        // Hell traegt Text auf dem Akzent den Ton der Karte, nicht reines Weiss.
        let theme = ThemeColors.light
        XCTAssertEqual(theme.textOnInteractive, theme.cardBackground)
    }

    // MARK: - Heller Grund (shared-149)

    func testLightCardIsBrighterThanEveryPartOfTheBackground() {
        let theme = ThemeColors.light
        for background in Self.gradientStops(of: theme) {
            XCTAssertGreaterThan(Self.luminance(of: theme.cardBackground), Self.luminance(of: background))
        }
    }

    func testLightBackgroundGetsDarkerTowardsTheBottom() {
        let luminances = Self.gradientStops(of: .light).map { Self.luminance(of: $0) }
        XCTAssertEqual(luminances, luminances.sorted(by: >))
    }

    func testSectionHeadingHasTheMainTextColorOnlyOnLight() {
        XCTAssertEqual(ThemeColors.light.sectionHeading, ThemeColors.light.textPrimary)
        XCTAssertEqual(ThemeColors.dark.sectionHeading, ThemeColors.dark.textSecondary)
    }

    func testSwitchedOffTimerRowIsReadableOnLightButWeakerThanAnActiveOne() {
        // Given
        let theme = ThemeColors.light

        for background in Self.gradientStops(of: theme) {
            // When
            let label = Self.blend(theme.textPrimary.opacity(theme.inactiveRowOpacity), over: background)

            // Then
            XCTAssertGreaterThanOrEqual(Self.contrast(label, background), 4.5)
            XCTAssertLessThan(Self.contrast(label, background), Self.contrast(theme.textPrimary, background))
        }
    }

    func testSwitchedOffTimerRowIsDimmedLessOnLightThanOnDark() {
        // Abgeschwaechter Text wird auf hellem Grund schneller unlesbar als auf dunklem.
        XCTAssertEqual(ThemeColors.dark.inactiveRowOpacity, 0.45)
        XCTAssertGreaterThan(ThemeColors.light.inactiveRowOpacity, ThemeColors.dark.inactiveRowOpacity)
        XCTAssertLessThan(ThemeColors.light.inactiveRowOpacity, 1)
    }

    // MARK: - Player vor der Kulisse (ios-068)

    func testNowPointStandsOutFromTheWallInBothAppearances() {
        // Dunkle Wand: heller Punkt. Helle Wand: dunkler Punkt, ein heller verschwaende.
        let light = ThemeColors.light
        let dark = ThemeColors.dark
        XCTAssertGreaterThan(Self.contrast(dark.nowPoint, dark.backgroundPrimary), 3)
        XCTAssertGreaterThan(Self.contrast(light.nowPoint, light.backgroundPrimary), 3)
        XCTAssertGreaterThan(Self.luminance(of: dark.nowPoint), Self.luminance(of: light.nowPoint))
    }

    func testGlassButtonLooksTheSameInBothAppearances() {
        // Der Boden ist in beiden Bildern dunkles Holz.
        XCTAssertEqual(ThemeColors.light.glassFill, ThemeColors.dark.glassFill)
        XCTAssertEqual(ThemeColors.light.glassBorder, ThemeColors.dark.glassBorder)
        XCTAssertEqual(ThemeColors.light.glassSymbol, ThemeColors.dark.glassSymbol)
    }

    func testGlassButtonSymbolIsReadableOnEveryFloor() {
        // Given - was unter dem durchscheinenden Knopf liegen kann
        let floors: [(String, Color)] = [
            ("hellste Stelle im Holz unter dem Knopf", Color(red: 158 / 255, green: 128 / 255, blue: 100 / 255)),
            ("Verlauf ohne Bild, hell", ThemeColors.light.accentBackground),
            ("Verlauf ohne Bild, dunkel", ThemeColors.dark.accentBackground)
        ]
        let theme = ThemeColors.light

        for (name, floor) in floors {
            // When - die Flaeche mischt sich mit dem Untergrund
            let glass = Self.blend(theme.glassFill, over: floor)

            // Then
            XCTAssertGreaterThanOrEqual(Self.contrast(theme.glassSymbol, glass), 3, name)
        }
    }

    // MARK: - Laufender Timer vor der Kulisse (ios-073)

    func testTimerTextIsReadableInFrontOfTheSky() throws {
        // Given
        let picture = try XCTUnwrap(TimerBackdrop.openSky.picture)

        for (appearance, sky) in SkyMeasurements.skyBehindText {
            // When - ohne Schleier und dort, wo er am staerksten ist
            let theme = ThemeColors.resolve(colorScheme: appearance)
            let strongest = try XCTUnwrap(picture.version(for: appearance).scrim.map(\.opacity).max())
            let veiled = Self.blend(theme.backdropScrim.opacity(strongest), over: sky)

            // Then - kleine Schrift, Schliessen-Knopf, Restzeit und die Akzentzeile der Vorbereitung
            for background in [sky, veiled] {
                XCTAssertGreaterThanOrEqual(Self.contrast(theme.backdropTextSmall, background), 4.5, "\(appearance)")
                XCTAssertGreaterThanOrEqual(Self.contrast(theme.textPrimary, background), 4.5, "\(appearance)")
                XCTAssertGreaterThanOrEqual(Self.contrast(theme.backdropAccent, background), 4.5, "\(appearance)")
            }
        }
    }

    func testTimerTextIsReadableOnTheGradientWithoutAPicture() {
        for theme in [ThemeColors.light, .dark] {
            for background in [theme.backgroundPrimary, theme.backgroundSecondary] {
                XCTAssertGreaterThanOrEqual(Self.contrast(theme.backdropTextSmall, background), 4.5)
            }
        }
    }

    func testErrorMessageIsReadableOnItsCardDuringTheSession() {
        for theme in [ThemeColors.light, .dark] {
            XCTAssertGreaterThanOrEqual(Self.contrast(theme.error, theme.backgroundPrimary), 4.5)
        }
    }

    /// Der Verlauf hinter den Screens, von oben nach unten
    private static func gradientStops(of theme: ThemeColors) -> [Color] {
        [theme.backgroundPrimary, theme.backgroundSecondary, theme.accentBackground]
    }

    /// Farbe, die entsteht, wenn `top` mit ihrer Deckkraft ueber `bottom` liegt
    private static func blend(_ top: Color, over bottom: Color) -> Color {
        var upper = (red: CGFloat(0), green: CGFloat(0), blue: CGFloat(0), alpha: CGFloat(0))
        var lower = upper
        UIColor(top).getRed(&upper.red, green: &upper.green, blue: &upper.blue, alpha: &upper.alpha)
        UIColor(bottom).getRed(&lower.red, green: &lower.green, blue: &lower.blue, alpha: &lower.alpha)
        func mix(_ above: CGFloat, _ below: CGFloat) -> CGFloat {
            above * upper.alpha + below * (1 - upper.alpha)
        }
        return Color(
            red: mix(upper.red, lower.red),
            green: mix(upper.green, lower.green),
            blue: mix(upper.blue, lower.blue)
        )
    }

    /// Kontrast deckender Farben nach WCAG
    private static func contrast(_ first: Color, _ second: Color) -> CGFloat {
        let luminances = [self.luminance(of: first), self.luminance(of: second)].sorted()
        return (luminances[1] + 0.05) / (luminances[0] + 0.05)
    }

    private static func luminance(of color: Color) -> CGFloat {
        let uiColor = UIColor(color)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        func linearize(_ channel: CGFloat) -> CGFloat {
            channel <= 0.04045
                ? channel / 12.92
                : pow((channel + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linearize(red) + 0.7152 * linearize(green) + 0.0722 * linearize(blue)
    }
}
