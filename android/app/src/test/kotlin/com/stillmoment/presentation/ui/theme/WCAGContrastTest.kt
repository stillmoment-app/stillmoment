package com.stillmoment.presentation.ui.theme

import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.compositeOver
import kotlin.math.max
import kotlin.math.min
import kotlin.math.pow
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.Nested
import org.junit.jupiter.api.Test

/**
 * WCAG 2.1 AA contrast validation for the Still Moment palette.
 * Ensures text-on-background combinations meet minimum contrast ratios.
 *
 * Reference: https://www.w3.org/TR/WCAG21/#contrast-minimum
 * - Normal text: 4.5:1
 * - Large text (≥18pt regular or ≥14pt bold): 3:1
 */
class WCAGContrastTest {

    companion object {
        private const val NORMAL_TEXT_MIN_CONTRAST = 4.5
        private const val NON_TEXT_MIN_CONTRAST = 3.0
    }

    // region WCAG Contrast Calculation

    /** Linearize a single sRGB channel per WCAG 2.1. */
    private fun linearize(channel: Float): Double {
        val c = channel.toDouble()
        return if (c <= 0.04045) c / 12.92 else ((c + 0.055) / 1.055).pow(2.4)
    }

    /** Relative luminance per WCAG 2.1. */
    private fun relativeLuminance(color: Color): Double = 0.2126 * linearize(color.red) +
        0.7152 * linearize(color.green) +
        0.0722 * linearize(color.blue)

    /** Contrast ratio per WCAG 2.1. */
    private fun contrastRatio(foreground: Color, background: Color): Double {
        val lumFg = relativeLuminance(foreground)
        val lumBg = relativeLuminance(background)
        val lighter = max(lumFg, lumBg)
        val darker = min(lumFg, lumBg)
        return (lighter + 0.05) / (darker + 0.05)
    }

    // endregion

    // region Assertion Helper

    private fun assertContrast(
        foreground: Color,
        background: Color,
        minimumRatio: Double,
        foregroundName: String,
        backgroundName: String,
        palette: String
    ) {
        val ratio = contrastRatio(foreground, background)
        assertTrue(ratio >= minimumRatio) {
            "$palette: $foregroundName on $backgroundName — " +
                "contrast ${"%.2f".format(ratio)}:1, " +
                "minimum ${"%.1f".format(minimumRatio)}:1"
        }
    }

    /** Palette color holder matching iOS ThemeColors semantic roles. */
    private data class PaletteColors(
        val name: String,
        val textPrimary: Color,
        val textSecondary: Color,
        val textOnInteractive: Color,
        val interactive: Color,
        val backgroundPrimary: Color,
        val backgroundSecondary: Color,
        val accentBackground: Color,
        val cardBackground: Color,
        val error: Color
    )

    private fun assertAllCombinations(palette: PaletteColors) {
        val backgroundPrimary = "backgroundPrimary" to palette.backgroundPrimary
        val backgroundSecondary = "backgroundSecondary" to palette.backgroundSecondary
        val accentBackground = "accentBackground" to palette.accentBackground
        val cardBackground = "cardBackground" to palette.cardBackground
        val textPrimary = "textPrimary" to palette.textPrimary
        val textSecondary = "textSecondary" to palette.textSecondary
        val interactive = "interactive" to palette.interactive

        // Normal text; interactive as text is a link or the teacher name on a card
        val textChecks = listOf(
            textPrimary to backgroundPrimary,
            textPrimary to backgroundSecondary,
            textSecondary to backgroundPrimary,
            textSecondary to backgroundSecondary,
            ("textOnInteractive" to palette.textOnInteractive) to interactive,
            interactive to backgroundPrimary,
            interactive to cardBackground,
            ("error" to palette.error) to backgroundPrimary
        )
        // interactive as accent further down the gradient: ring arc, value of a timer setting
        val accentChecks = listOf(
            interactive to backgroundSecondary,
            interactive to accentBackground
        )

        textChecks.forEach { (text, background) ->
            assertContrast(
                text.second,
                background.second,
                NORMAL_TEXT_MIN_CONTRAST,
                text.first,
                background.first,
                palette.name
            )
        }
        accentChecks.forEach { (accent, background) ->
            assertContrast(
                accent.second,
                background.second,
                NON_TEXT_MIN_CONTRAST,
                accent.first,
                background.first,
                palette.name
            )
        }
    }

    // endregion

    // region Palette definitions

    private val light = PaletteColors(
        name = "Light",
        textPrimary = SmLightTextPrimary,
        textSecondary = SmLightTextSecondary,
        textOnInteractive = SmLightTextOnInteractive,
        interactive = SmLightInteractive,
        backgroundPrimary = SmLightBgPrimary,
        backgroundSecondary = SmLightBgSecondary,
        accentBackground = SmLightAccentBg,
        cardBackground = SmLightCardBackground,
        error = SmLightError
    )

    private val dark = PaletteColors(
        name = "Dark",
        textPrimary = SmDarkTextPrimary,
        textSecondary = SmDarkTextSecondary,
        textOnInteractive = SmDarkTextOnInteractive,
        interactive = SmDarkInteractive,
        backgroundPrimary = SmDarkBgPrimary,
        backgroundSecondary = SmDarkBgSecondary,
        accentBackground = SmDarkAccentBg,
        cardBackground = SmDarkCardBackground,
        error = SmDarkError
    )

    // endregion

    // region Tests per Palette

    @Nested
    inner class LightContrast {
        @Test
        fun `all combinations meet WCAG AA`() {
            assertAllCombinations(light)
        }

        @Test
        fun `text is readable at the bottom of the gradient`() {
            // The lower end is the darkest part of the light background.
            listOf("textPrimary" to light.textPrimary, "textSecondary" to light.textSecondary)
                .forEach { (name, text) ->
                    assertContrast(
                        text,
                        light.accentBackground,
                        NORMAL_TEXT_MIN_CONTRAST,
                        name,
                        "accentBackground",
                        light.name
                    )
                }
        }

        @Test
        fun `label of a switched-off timer row is readable but weaker than an active one`() {
            val alpha = resolveStillMomentColors(darkTheme = false).inactiveRowAlpha
            listOf(light.backgroundPrimary, light.backgroundSecondary, light.accentBackground)
                .forEach { background ->
                    val dimmed = light.textPrimary.copy(alpha = alpha).compositeOver(background)
                    assertContrast(
                        dimmed,
                        background,
                        NORMAL_TEXT_MIN_CONTRAST,
                        "switched-off label",
                        "gradient",
                        light.name
                    )
                    assertTrue(contrastRatio(dimmed, background) < contrastRatio(light.textPrimary, background))
                }
        }
    }

    @Nested
    inner class DarkContrast {
        @Test
        fun `all combinations meet WCAG AA`() {
            assertAllCombinations(dark)
        }
    }

    // endregion

    // region controlTrack vs cardBackground Tests (WCAG non-text contrast 3:1)

    @Nested
    inner class ControlTrackContrast {
        @Test
        fun `light controlTrack vs cardBackground`() {
            assertContrast(
                SmLightControlTrack,
                SmLightCardBackground,
                NON_TEXT_MIN_CONTRAST,
                "controlTrack",
                "cardBackground",
                "Light"
            )
        }

        @Test
        fun `dark controlTrack vs cardBackground`() {
            assertContrast(
                SmDarkControlTrack,
                SmDarkCardBackground,
                NON_TEXT_MIN_CONTRAST,
                "controlTrack",
                "cardBackground",
                "Dark"
            )
        }
    }

    // endregion

    // region Play Gradient + Card Border

    private fun lerpChannel(a: Float, b: Float, t: Float): Float = a + (b - a) * t

    private fun lerpColor(top: Color, bottom: Color, t: Float): Color = Color(
        red = lerpChannel(top.red, bottom.red, t),
        green = lerpChannel(top.green, bottom.green, t),
        blue = lerpChannel(top.blue, bottom.blue, t),
        alpha = 1.0f
    )

    @Nested
    inner class PlayGradientContrast {
        @Test
        fun `light play gradient midpoint vs textOnInteractive`() {
            val midpoint = lerpColor(SmLightPlayGradientTop, SmLightPlayGradientBot, 0.5f)
            assertContrast(
                SmLightTextOnInteractive,
                midpoint,
                NORMAL_TEXT_MIN_CONTRAST,
                "textOnInteractive",
                "playGradient midpoint",
                "Light"
            )
        }

        @Test
        fun `dark play gradient midpoint vs textOnInteractive`() {
            val midpoint = lerpColor(SmDarkPlayGradientTop, SmDarkPlayGradientBot, 0.5f)
            assertContrast(
                SmDarkTextOnInteractive,
                midpoint,
                NORMAL_TEXT_MIN_CONTRAST,
                "textOnInteractive",
                "playGradient midpoint",
                "Dark"
            )
        }
    }

    @Nested
    inner class CardBorderTint {
        @Test
        fun `light cardBorder is warm tinted with low alpha`() {
            // A warm earth tone at low alpha: it traces the edge of the near-white card without looking hard.
            val border = SmLightCardBorder
            assertTrue(border.red > border.blue) {
                "cardBorder red (${border.red}) should dominate blue (${border.blue})"
            }
            assertTrue(border.red > border.green) {
                "cardBorder red (${border.red}) should dominate green (${border.green})"
            }
            assertTrue(border.alpha in 0.08f..0.16f) {
                "cardBorder alpha (${border.alpha}) should sit in warm-hint band 0.08..0.16"
            }
        }
    }

    // endregion

    // region Luminance Formula Sanity Checks

    @Nested
    inner class LuminanceFormula {
        @Test
        fun `black has zero luminance`() {
            val luminance = relativeLuminance(Color.Black)
            assertTrue(luminance < 0.001) { "Black luminance should be ~0, was $luminance" }
        }

        @Test
        fun `white has full luminance`() {
            val luminance = relativeLuminance(Color.White)
            assertTrue(luminance > 0.999) { "White luminance should be ~1, was $luminance" }
        }

        @Test
        fun `black on white has maximum contrast`() {
            val ratio = contrastRatio(Color.Black, Color.White)
            assertTrue(ratio > 20.9 && ratio < 21.1) { "Black/white contrast should be ~21:1, was $ratio" }
        }
    }

    // endregion
}
