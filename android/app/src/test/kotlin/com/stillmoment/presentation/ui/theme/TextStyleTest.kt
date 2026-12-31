package com.stillmoment.presentation.ui.theme

import androidx.compose.ui.text.font.FontListFontFamily
import androidx.compose.ui.text.font.FontStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.sp
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertSame
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.Nested
import org.junit.jupiter.api.Test

/**
 * Unit-Tests fuer das Typografie 2.1 Token-System (10 Tokens).
 *
 * Pendant zu iOS' `TextStyleTests.swift`. Friert die Acceptance-Kriterien
 * "Anzahl Tokens", "Family-Mapping", "Schnitt je Darstellung und Fetter Text"
 * und "Tracking / Uppercase" ein.
 */
class TextStyleTest {

    @Nested
    inner class TokenCount {

        @Test
        fun `has exactly ten tokens`() {
            assertEquals(10, TextStyle.entries.size)
        }
    }

    @Nested
    inner class FontFamilyMapping {

        @Test
        fun `serif tokens use Newsreader`() {
            val serifTokens = listOf(
                TextStyle.display,
                TextStyle.title,
                TextStyle.screenTitle,
                TextStyle.section,
            )
            serifTokens.forEach { token ->
                assertSame(
                    NewsreaderFontFamily,
                    token.family,
                    "$token should use NewsreaderFontFamily"
                )
            }
        }

        @Test
        fun `sans tokens use Geist`() {
            val sansTokens = listOf(
                TextStyle.body,
                TextStyle.bodyEmphasis,
                TextStyle.caption,
                TextStyle.micro,
                TextStyle.eyebrow,
            )
            sansTokens.forEach { token ->
                assertSame(
                    GeistFontFamily,
                    token.family,
                    "$token should use GeistFontFamily"
                )
            }
        }

        @Test
        fun `bodyItalic uses Newsreader Italic family`() {
            assertSame(NewsreaderItalicFontFamily, TextStyle.bodyItalic.family)
        }
    }

    @Nested
    inner class FontStyleMapping {

        @Test
        fun `only bodyItalic carries Italic style`() {
            TextStyle.entries.forEach { token ->
                if (token == TextStyle.bodyItalic) {
                    assertEquals(FontStyle.Italic, token.style)
                } else {
                    assertEquals(
                        FontStyle.Normal,
                        token.style,
                        "$token should be FontStyle.Normal"
                    )
                }
            }
        }
    }

    @Nested
    inner class BaseSize {

        @Test
        fun `base sizes match spec`() {
            assertEquals(88.sp, TextStyle.display.baseSize)
            assertEquals(30.sp, TextStyle.title.baseSize)
            assertEquals(26.sp, TextStyle.screenTitle.baseSize)
            assertEquals(20.sp, TextStyle.section.baseSize)
            assertEquals(17.sp, TextStyle.body.baseSize)
            assertEquals(17.sp, TextStyle.bodyEmphasis.baseSize)
            assertEquals(17.sp, TextStyle.bodyItalic.baseSize)
            assertEquals(14.sp, TextStyle.caption.baseSize)
            assertEquals(11.sp, TextStyle.micro.baseSize)
            assertEquals(11.sp, TextStyle.eyebrow.baseSize)
        }
    }

    @Nested
    inner class Tracking {

        @Test
        fun `eyebrow has positive tracked caps tracking`() {
            assertTrue(TextStyle.eyebrow.tracking.value > 0)
        }

        @Test
        fun `title and screenTitle use slightly negative tracking`() {
            assertTrue(TextStyle.title.tracking.value < 0)
            assertTrue(TextStyle.screenTitle.tracking.value < 0)
        }

        @Test
        fun `body and caption have no tracking`() {
            assertEquals(0f, TextStyle.body.tracking.value)
            assertEquals(0f, TextStyle.caption.tracking.value)
        }
    }

    @Nested
    inner class Uppercase {

        @Test
        fun `only eyebrow uses uppercase`() {
            TextStyle.entries.forEach { token ->
                assertEquals(
                    token == TextStyle.eyebrow,
                    token.uppercase,
                    "$token uppercase expectation"
                )
            }
        }

        @Test
        fun `applyCase uppercases text for eyebrow`() {
            assertEquals("HEUTE", TextStyle.eyebrow.applyCase("Heute"))
        }

        @Test
        fun `applyCase leaves text unchanged for non-uppercase tokens`() {
            TextStyle.entries
                .filter { it != TextStyle.eyebrow }
                .forEach { token ->
                    assertEquals(
                        "Heute",
                        token.applyCase("Heute"),
                        "$token should not transform text"
                    )
                }
        }
    }

    /** Schnitt = Familie + Gewicht, abhaengig von Darstellung und "Fetter Text". */
    @Nested
    inner class CutPerAppearanceAndBoldText {

        @Test
        fun `section heading is regular on light and light on dark`() {
            assertEquals(FontWeight.Normal, TextStyle.section.effectiveWeight(boldTextEnabled = false, isDark = false))
            assertEquals(FontWeight.Light, TextStyle.section.effectiveWeight(boldTextEnabled = false, isDark = true))
        }

        @Test
        fun `bold text makes the section heading one step heavier in both appearances`() {
            assertEquals(FontWeight.Medium, TextStyle.section.effectiveWeight(boldTextEnabled = true, isDark = false))
            assertEquals(FontWeight.Normal, TextStyle.section.effectiveWeight(boldTextEnabled = true, isDark = true))
        }

        @Test
        fun `other tokens look the same in both appearances`() {
            // Token: Standard to "Fetter Text". Kursiv hat keinen fetteren Schnitt.
            val expected = mapOf(
                TextStyle.display to (FontWeight.Light to FontWeight.Normal),
                TextStyle.title to (FontWeight.Light to FontWeight.Normal),
                TextStyle.screenTitle to (FontWeight.Light to FontWeight.Normal),
                TextStyle.body to (FontWeight.Normal to FontWeight.Medium),
                TextStyle.bodyEmphasis to (FontWeight.Medium to FontWeight.SemiBold),
                TextStyle.bodyItalic to (FontWeight.Normal to FontWeight.Normal),
                TextStyle.caption to (FontWeight.Normal to FontWeight.Medium),
                TextStyle.micro to (FontWeight.Normal to FontWeight.Medium),
                TextStyle.eyebrow to (FontWeight.Normal to FontWeight.Medium),
            )
            (TextStyle.entries - TextStyle.section).forEach { token ->
                listOf(false, true).forEach { isDark ->
                    val (standard, bold) = expected.getValue(token)
                    assertEquals(standard, token.effectiveWeight(boldTextEnabled = false, isDark = isDark), "$token")
                    assertEquals(bold, token.effectiveWeight(boldTextEnabled = true, isDark = isDark), "$token bold")
                    assertSame(token.family, token.effectiveFamily(boldTextEnabled = true, isDark = isDark), "$token")
                }
            }
        }

        @Test
        fun `every cut comes from a bundled font instead of a stand-in`() {
            // Fehlt der Schnitt in der Familie, nimmt Compose stillschweigend den naechsten.
            TextStyle.entries.forEach { token ->
                forEachAppearance { bold, isDark ->
                    val family = token.effectiveFamily(bold, isDark) as FontListFontFamily
                    val weight = token.effectiveWeight(bold, isDark)
                    assertTrue(family.fonts.any { it.weight == weight }, "$token bold=$bold dark=$isDark: $weight")
                }
            }
        }

        @Test
        fun `Medium cut is reserved for light section headings with bold text`() {
            // Compose rechnet bei "Fetter Text" selbst noch Gewicht dazu und nimmt den
            // schwersten Schnitt der Familie. Laege Medium in der gemeinsamen Familie,
            // wuerden auch dunkle Ueberschriften und Titel in Medium gerendert.
            TextStyle.entries.forEach { token ->
                forEachAppearance { bold, isDark ->
                    val family = token.effectiveFamily(bold, isDark) as FontListFontFamily
                    val hasMediumSerif = family !== GeistFontFamily &&
                        family.fonts.any { it.weight == FontWeight.Medium }
                    val isLightBoldHeading = token == TextStyle.section && bold && !isDark
                    assertEquals(isLightBoldHeading, hasMediumSerif, "$token bold=$bold dark=$isDark")
                }
            }
        }

        private fun forEachAppearance(check: (bold: Boolean, isDark: Boolean) -> Unit) {
            listOf(false, true).forEach { bold -> listOf(false, true).forEach { isDark -> check(bold, isDark) } }
        }
    }
}
