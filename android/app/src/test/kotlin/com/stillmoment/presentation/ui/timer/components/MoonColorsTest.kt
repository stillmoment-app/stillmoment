package com.stillmoment.presentation.ui.timer.components

import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.luminance
import com.stillmoment.presentation.ui.theme.resolveStillMomentColors
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.Test

class MoonColorsTest {

    @Test
    fun `phase stays readable against the shadow on light and dark`() {
        listOf(MoonColors.Light, MoonColors.Dark).forEach { moon ->
            val contrast = contrastRatio(moon.discMid, moon.shadow)
            assertTrue(contrast >= MIN_GRAPHIC_CONTRAST, "Disc against shadow: $contrast")
        }
    }

    @Test
    fun `light moon takes its tones from the light palette`() {
        // Sonst steht der Mond als fremder Fleck auf dem Sandgrund.
        val palette = resolveStillMomentColors(darkTheme = false)
        assertEquals(palette.cardBackground, MoonColors.Light.discFrom)
        assertEquals(palette.textPrimary, MoonColors.Light.shadow)
        assertEquals(palette.playGradientTop, MoonColors.Light.haloTo)
    }

    private fun contrastRatio(a: Color, b: Color): Float {
        val (darker, lighter) = listOf(a.luminance(), b.luminance()).sorted()
        return (lighter + 0.05f) / (darker + 0.05f)
    }

    private companion object {
        const val MIN_GRAPHIC_CONTRAST = 3f
    }
}
