package com.stillmoment.presentation.ui.settings

import android.content.Intent
import android.net.Uri
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.KeyboardArrowRight
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import com.stillmoment.BuildConfig
import com.stillmoment.R
import com.stillmoment.domain.models.AppearanceMode
import com.stillmoment.domain.models.GuidedMeditationSettings
import com.stillmoment.presentation.ui.components.GeneralSettingsSection
import com.stillmoment.presentation.ui.components.StillMomentTopAppBar
import com.stillmoment.presentation.ui.theme.LocalStillMomentColors
import com.stillmoment.presentation.ui.theme.ScrollEndGap
import com.stillmoment.presentation.ui.theme.StillMomentTheme
import com.stillmoment.presentation.ui.theme.TextStyle
import com.stillmoment.presentation.ui.theme.WarmGradientBackground
import com.stillmoment.presentation.ui.theme.toComposeTextStyle

private const val PRIVACY_URL = "https://stillmoment-app.github.io/stillmoment/privacy.html"

/**
 * App-wide settings screen displayed as a tab root.
 * Sections from top to bottom: Appearance, Guided Meditations, Feedback, Info & Legal.
 *
 * @param showDebugSection developer tools below the last section; never in a release build.
 */
@Composable
fun AppSettingsScreen(
    selectedAppearanceMode: AppearanceMode,
    onAppearanceModeChange: (AppearanceMode) -> Unit,
    guidedSettings: GuidedMeditationSettings,
    onGuidedSettingsChange: (GuidedMeditationSettings) -> Unit,
    onSoundAttributionsClick: () -> Unit,
    onFontAttributionsClick: () -> Unit,
    modifier: Modifier = Modifier,
    showDebugSection: Boolean = BuildConfig.DEBUG,
    onDebugTypographyClick: () -> Unit = {},
) {
    Box(modifier = modifier.fillMaxSize()) {
        WarmGradientBackground()

        Column(modifier = Modifier.fillMaxSize()) {
            StillMomentTopAppBar(
                title = stringResource(R.string.app_settings_title)
            )

            Column(
                verticalArrangement = Arrangement.spacedBy(16.dp),
                modifier = Modifier
                    .fillMaxSize()
                    .verticalScroll(rememberScrollState())
                    .padding(start = 16.dp, end = 16.dp, top = 8.dp, bottom = ScrollEndGap)
            ) {
                GeneralSettingsSection(
                    selectedAppearanceMode = selectedAppearanceMode,
                    onAppearanceModeChange = onAppearanceModeChange
                )

                GuidedMeditationSettingsSection(
                    settings = guidedSettings,
                    onSettingsChange = onGuidedSettingsChange
                )

                FeedbackSection()

                InfoLegalSection(
                    onSoundAttributionsClick = onSoundAttributionsClick,
                    onFontAttributionsClick = onFontAttributionsClick
                )

                if (showDebugSection) {
                    DebugSection(onDebugTypographyClick = onDebugTypographyClick)
                }
            }
        }
    }
}

// region Debug Section (only in DEBUG builds)

@Composable
private fun DebugSection(onDebugTypographyClick: () -> Unit, modifier: Modifier = Modifier) {
    val colors = LocalStillMomentColors.current

    Column(modifier = modifier) {
        Text(
            text = "Debug",
            style = TextStyle.section.toComposeTextStyle(),
            color = MaterialTheme.colorScheme.onSurface,
            modifier = Modifier.padding(bottom = 8.dp)
        )

        Card(
            modifier = Modifier.fillMaxWidth(),
            colors = CardDefaults.cardColors(containerColor = colors.cardBackground),
            shape = RoundedCornerShape(12.dp),
            elevation = CardDefaults.cardElevation(defaultElevation = 1.dp),
            border = BorderStroke(0.5.dp, colors.cardBorder)
        ) {
            Row(
                verticalAlignment = Alignment.CenterVertically,
                modifier = Modifier
                    .fillMaxWidth()
                    .clickable(onClick = onDebugTypographyClick)
                    .padding(horizontal = 16.dp, vertical = 12.dp)
            ) {
                Text(
                    text = "Typography Reference",
                    style = TextStyle.body.toComposeTextStyle(),
                    color = MaterialTheme.colorScheme.onSurface,
                    modifier = Modifier.weight(1f)
                )
                Icon(
                    imageVector = Icons.AutoMirrored.Filled.KeyboardArrowRight,
                    contentDescription = null,
                    tint = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }
        }
    }
}

// endregion

// region Info & Legal Section

@Composable
private fun InfoLegalSection(
    onSoundAttributionsClick: () -> Unit,
    onFontAttributionsClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    val colors = LocalStillMomentColors.current
    val context = LocalContext.current

    Column(modifier = modifier) {
        Text(
            text = stringResource(R.string.app_settings_info_header),
            style = TextStyle.section.toComposeTextStyle(),
            color = MaterialTheme.colorScheme.onSurface,
            modifier = Modifier.padding(bottom = 8.dp)
        )

        Card(
            modifier = Modifier.fillMaxWidth().testTag("appSettings.infoLegal"),
            colors = CardDefaults.cardColors(containerColor = colors.cardBackground),
            shape = RoundedCornerShape(12.dp),
            elevation = CardDefaults.cardElevation(defaultElevation = 1.dp),
            border = BorderStroke(0.5.dp, colors.cardBorder)
        ) {
            Column {
                SoundAttributionsRow(onClick = onSoundAttributionsClick)

                InfoRowDivider()

                FontAttributionsRow(onClick = onFontAttributionsClick)

                InfoRowDivider()

                PrivacyPolicyRow(
                    onClick = {
                        val intent = Intent(Intent.ACTION_VIEW, Uri.parse(PRIVACY_URL))
                        context.startActivity(intent)
                    }
                )

                InfoRowDivider()

                VersionRow()
            }
        }
    }
}

// endregion

// region Info Rows

@Composable
internal fun InfoRowDivider(modifier: Modifier = Modifier) {
    HorizontalDivider(
        color = LocalStillMomentColors.current.cardBorder,
        thickness = 0.5.dp,
        modifier = modifier.padding(horizontal = 16.dp)
    )
}

@Composable
private fun SoundAttributionsRow(onClick: () -> Unit, modifier: Modifier = Modifier) {
    val description = stringResource(R.string.accessibility_app_settings_sound_attributions)

    Row(
        verticalAlignment = Alignment.CenterVertically,
        modifier = modifier
            .fillMaxWidth()
            .semantics { contentDescription = description }
            .clickable(onClick = onClick)
            .padding(horizontal = 16.dp, vertical = 12.dp)
    ) {
        Text(
            text = stringResource(R.string.app_settings_sound_attributions),
            style = TextStyle.body.toComposeTextStyle(),
            color = MaterialTheme.colorScheme.onSurface,
            modifier = Modifier.weight(1f)
        )
        Icon(
            imageVector = Icons.AutoMirrored.Filled.KeyboardArrowRight,
            contentDescription = null,
            tint = MaterialTheme.colorScheme.onSurfaceVariant
        )
    }
}

@Composable
private fun FontAttributionsRow(onClick: () -> Unit, modifier: Modifier = Modifier) {
    val description = stringResource(R.string.accessibility_app_settings_font_attributions)

    Row(
        verticalAlignment = Alignment.CenterVertically,
        modifier = modifier
            .fillMaxWidth()
            .semantics { contentDescription = description }
            .clickable(onClick = onClick)
            .padding(horizontal = 16.dp, vertical = 12.dp)
    ) {
        Text(
            text = stringResource(R.string.app_settings_font_attributions),
            style = TextStyle.body.toComposeTextStyle(),
            color = MaterialTheme.colorScheme.onSurface,
            modifier = Modifier.weight(1f)
        )
        Icon(
            imageVector = Icons.AutoMirrored.Filled.KeyboardArrowRight,
            contentDescription = null,
            tint = MaterialTheme.colorScheme.onSurfaceVariant
        )
    }
}

@Composable
private fun PrivacyPolicyRow(onClick: () -> Unit, modifier: Modifier = Modifier) {
    val description = stringResource(R.string.accessibility_app_settings_privacy)

    Row(
        verticalAlignment = Alignment.CenterVertically,
        modifier = modifier
            .fillMaxWidth()
            .semantics { contentDescription = description }
            .clickable(onClick = onClick)
            .padding(horizontal = 16.dp, vertical = 12.dp)
    ) {
        Text(
            text = stringResource(R.string.app_settings_privacy),
            style = TextStyle.body.toComposeTextStyle(),
            color = MaterialTheme.colorScheme.onSurface,
            modifier = Modifier.weight(1f)
        )
        Icon(
            imageVector = Icons.AutoMirrored.Filled.KeyboardArrowRight,
            contentDescription = null,
            tint = MaterialTheme.colorScheme.onSurfaceVariant
        )
    }
}

@Composable
private fun VersionRow(modifier: Modifier = Modifier) {
    Row(
        verticalAlignment = Alignment.CenterVertically,
        modifier = modifier
            .fillMaxWidth()
            .padding(horizontal = 16.dp, vertical = 12.dp)
    ) {
        Text(
            text = stringResource(R.string.app_settings_version_label),
            style = TextStyle.body.toComposeTextStyle(),
            color = MaterialTheme.colorScheme.onSurface,
            modifier = Modifier.weight(1f)
        )
        Text(
            text = BuildConfig.VERSION_NAME,
            style = TextStyle.body.toComposeTextStyle(),
            color = MaterialTheme.colorScheme.onSurfaceVariant
        )
    }
}

// endregion

// region Preview

@Preview(showBackground = true)
@Composable
private fun AppSettingsScreenPreview() {
    StillMomentTheme {
        AppSettingsScreen(
            selectedAppearanceMode = AppearanceMode.SYSTEM,
            onAppearanceModeChange = {},
            guidedSettings = GuidedMeditationSettings.Default,
            onGuidedSettingsChange = {},
            onSoundAttributionsClick = {},
            onFontAttributionsClick = {}
        )
    }
}

// endregion
