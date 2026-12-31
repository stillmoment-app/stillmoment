package com.stillmoment.presentation.ui

import androidx.activity.ComponentActivity
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.height
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.test.SemanticsNodeInteraction
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.getUnclippedBoundsInRoot
import androidx.compose.ui.test.hasScrollAction
import androidx.compose.ui.test.junit4.v2.createAndroidComposeRule
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performTouchInput
import androidx.compose.ui.test.swipeUp
import androidx.compose.ui.unit.dp
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.stillmoment.domain.models.AppearanceMode
import com.stillmoment.domain.models.GuidedMeditation
import com.stillmoment.domain.models.GuidedMeditationGroup
import com.stillmoment.domain.models.GuidedMeditationSettings
import com.stillmoment.presentation.ui.meditations.GuidedMeditationsListScreenContent
import com.stillmoment.presentation.ui.settings.AppSettingsScreen
import com.stillmoment.presentation.ui.theme.StillMomentTheme
import com.stillmoment.presentation.ui.timer.PreparationContent
import com.stillmoment.presentation.viewmodel.GuidedMeditationsListUiState
import kotlinx.collections.immutable.toImmutableList
import org.junit.Assert.assertEquals
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith

/**
 * Scrolled to the end, the last row stands clear of the lower edge, at the same distance on
 * every screen (shared-149). The screens get little height, so that each of them really scrolls.
 */
@RunWith(AndroidJUnit4::class)
class ScrollEndTest {
    @get:Rule
    val composeRule = createAndroidComposeRule<ComponentActivity>()

    @Test
    fun settings_endWithTheSharedGap() {
        render {
            AppSettingsScreen(
                selectedAppearanceMode = AppearanceMode.LIGHT,
                onAppearanceModeChange = {},
                guidedSettings = GuidedMeditationSettings(),
                onGuidedSettingsChange = {},
                onSoundAttributionsClick = {},
                onFontAttributionsClick = {}
            )
        }

        assertEndGap(composeRule.onNode(hasScrollAction())) { composeRule.onNodeWithText("Typography Reference") }
    }

    @Test
    fun timerSubscreen_endsWithTheSharedGap() {
        render { PreparationContent(enabled = true, seconds = 15, onToggle = {}, onSecondsChange = {}) }

        assertEndGap(composeRule.onNode(hasScrollAction())) {
            composeRule.onNodeWithTag("praxis.preparation.sliderCard")
        }
    }

    @Test
    fun library_endsWithTheSharedGap() {
        render { Library(libraryState()) }

        assertEndGap(composeRule.onNodeWithTag("library.list")) { lastMeditation() }
    }

    @Test
    fun searchResults_endWithTheSharedGap() {
        render { Library(libraryState().copy(searchQuery = "Body")) }

        assertEndGap(composeRule.onNodeWithTag("library.searchResults")) { lastMeditation() }
    }

    @Test
    fun meditationEditor_endsWithTheSharedGap() {
        val state = libraryState()
        val meditation = state.allMeditations.first().copy(startGongEnabled = true)
        render { Library(state.copy(showEditSheet = true, selectedMeditation = meditation)) }

        assertEndGap(composeRule.onNodeWithTag("editSheet.content")) {
            composeRule.onNodeWithTag("editSheet.gongSounds")
        }
    }

    // region Helpers

    private fun render(content: @Composable () -> Unit) {
        composeRule.setContent {
            StillMomentTheme {
                Box(modifier = Modifier.height(SCREEN_HEIGHT)) { content() }
            }
        }
    }

    private fun assertEndGap(scrollArea: SemanticsNodeInteraction, lastRow: () -> SemanticsNodeInteraction) {
        repeat(SWIPES_TO_END) {
            scrollArea.performTouchInput { swipeUp() }
            composeRule.waitForIdle()
        }

        val edge = scrollArea.getUnclippedBoundsInRoot().bottom
        val lastRowBottom = lastRow().assertIsDisplayed().getUnclippedBoundsInRoot().bottom
        assertEquals(END_GAP_DP, (edge - lastRowBottom).value, TOLERANCE_DP)
    }

    private fun lastMeditation(): SemanticsNodeInteraction =
        composeRule.onNodeWithContentDescription("Body Scan $MEDITATION_COUNT", substring = true)

    private fun libraryState(): GuidedMeditationsListUiState {
        val meditations = (1..MEDITATION_COUNT).map { number ->
            GuidedMeditation(
                id = "$number",
                fileUri = "content://test/$number",
                fileName = "body-scan-$number.mp3",
                duration = 900_000L,
                teacher = TEACHER,
                name = "Body Scan $number"
            )
        }.toImmutableList()
        return GuidedMeditationsListUiState(
            isLoading = false,
            groups = listOf(GuidedMeditationGroup(teacher = TEACHER, meditations = meditations)).toImmutableList(),
            allMeditations = meditations
        )
    }

    @Composable
    private fun Library(uiState: GuidedMeditationsListUiState) {
        GuidedMeditationsListScreenContent(
            uiState = uiState,
            onMeditationClick = {},
            onImportClick = {},
            onEditClick = {},
            onConfirmDelete = {},
            onExecuteDelete = {},
            onCancelDelete = {},
            onDismissEditSheet = {},
            onSaveMeditation = {},
            onClearError = {},
            onPreviewStart = {},
            onStopPreview = {},
            onOpenGuide = {},
            onCloseGuide = {}
        )
    }

    // endregion

    private companion object {
        const val TEACHER = "Tara Brach"
        const val MEDITATION_COUNT = 9
        const val SWIPES_TO_END = 6
        const val END_GAP_DP = 28f
        const val TOLERANCE_DP = 1f
        val SCREEN_HEIGHT = 320.dp
    }
}
