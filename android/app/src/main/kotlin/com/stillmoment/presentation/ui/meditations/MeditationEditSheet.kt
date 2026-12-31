package com.stillmoment.presentation.ui.meditations

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.outlined.InsertDriveFile
import androidx.compose.material.icons.filled.Close
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.CenterAlignedTopAppBar
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.OutlinedTextFieldDefaults
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Switch
import androidx.compose.material3.SwitchDefaults
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.focus.onFocusChanged
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardCapitalization
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import com.stillmoment.R
import com.stillmoment.domain.models.EditSheetMode
import com.stillmoment.domain.models.EditSheetState
import com.stillmoment.domain.models.GongSound
import com.stillmoment.domain.models.GuidedMeditation
import com.stillmoment.domain.models.MeditationWaveform
import com.stillmoment.presentation.ui.components.AutocompleteTextField
import com.stillmoment.presentation.ui.meditations.components.PlaybackRangeCard
import com.stillmoment.presentation.ui.meditations.trimeditor.TrimEditorScreen
import com.stillmoment.presentation.ui.theme.LocalStillMomentColors
import com.stillmoment.presentation.ui.theme.ScrollEndGap
import com.stillmoment.presentation.ui.theme.StillMomentTheme
import com.stillmoment.presentation.ui.theme.TextStyle
import com.stillmoment.presentation.ui.theme.stillMomentSwitchColors
import com.stillmoment.presentation.ui.theme.toComposeTextStyle
import com.stillmoment.presentation.ui.timer.GongSelectionLogic
import com.stillmoment.presentation.ui.timer.components.GongSoundCard
import com.stillmoment.presentation.ui.timer.components.PREVIEW_RING_DURATION_MS
import kotlinx.collections.immutable.ImmutableList
import kotlinx.collections.immutable.persistentListOf
import kotlinx.collections.immutable.toImmutableList
import kotlinx.coroutines.delay

/**
 * Fullscreen editor for editing or importing a guided meditation (shared-103, shared-110).
 *
 * Presented as a fullscreen screen (not a bottom sheet, shared-110): an editor with several
 * fields is a focused, self-contained task (ux-conventions §1). Save/Cancel are explicit
 * (§2); leaving with unsaved changes asks for confirmation via [DiscardDialog] (§3). The
 * same dirty-check guards both the X button and the system back gesture
 * (`BackHandler` → [attemptDismiss]).
 *
 * The composable is structurally identical in both modes; the mode only controls the
 * save-button label and the auto-focus rule. Persistence (`addMeditation` vs.
 * `updateMeditation`) is the caller's responsibility via the `onSave` closure.
 *
 * @param meditation Draft (Import) or persisted (Edit) meditation
 * @param mode IMPORT or EDIT — see [EditSheetMode]
 * @param availableTeachers List of existing teacher names for autocomplete
 * @param waveform Cached waveform of the edited file, or null while loading / on failure /
 *   in import mode — the playback-range card then shows its fallback line (shared-107)
 * @param onDismiss Callback when the editor is left without saving (after the discard check)
 * @param onSave Callback receiving the edited meditation when the user confirms
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun MeditationEditSheet(
    meditation: GuidedMeditation,
    onDismiss: () -> Unit,
    onSave: (GuidedMeditation) -> Unit,
    modifier: Modifier = Modifier,
    mode: EditSheetMode = EditSheetMode.EDIT,
    availableTeachers: ImmutableList<String> = persistentListOf(),
    waveform: MeditationWaveform? = null,
    onPreviewGong: (String) -> Unit = {},
    onStopGongPreview: () -> Unit = {}
) {
    var editState by remember(meditation) {
        mutableStateOf(EditSheetState.fromMeditation(meditation))
    }
    var showDiscardDialog by remember(meditation) { mutableStateOf(false) }
    var showTrimEditor by remember(meditation) { mutableStateOf(false) }

    // Shared dirty-check for the X button and the system back gesture: leaving with unsaved
    // changes asks first, otherwise the editor closes immediately and silently.
    val attemptDismiss = { if (editState.hasChanges) showDiscardDialog = true else onDismiss() }
    val save = { if (editState.isValid) onSave(editState.applyChanges()) }

    BackHandler { attemptDismiss() }
    StopGongPreviewOnDispose(onStopGongPreview)

    Scaffold(
        modifier = modifier.fillMaxSize(),
        topBar = {
            EditorTopBar(mode = mode, saveEnabled = editState.isValid, onCancel = attemptDismiss, onSave = save)
        },
        containerColor = MaterialTheme.colorScheme.background,
        // android-088: Der Editor liegt als Overlay im Bibliotheks-Bildschirm, also
        // innerhalb der NavHost-Scaffold, die Statusleiste, Tab-Leiste und
        // Systemnavigation schon herausrechnet. Eigene Insets wuerden sie doppelt
        // abziehen (siehe auch EditorTopBar).
        contentWindowInsets = WindowInsets(0, 0, 0, 0)
    ) { paddingValues ->
        MeditationEditContent(
            meditation = meditation,
            mode = mode,
            fields = editState.toFields(),
            availableTeachers = availableTeachers,
            waveform = waveform,
            callbacks = editCallbacks(
                state = editState,
                setState = { editState = it },
                onPreviewGong = onPreviewGong,
                onSave = save,
                onOpenTrimEditor = { showTrimEditor = true }
            ),
            modifier = Modifier.padding(paddingValues)
        )
    }

    EditSheetModals(
        showDiscardDialog = showDiscardDialog,
        showTrimEditor = showTrimEditor,
        // The trim editor edits a meditation whose trim reflects the editor's pending buffer,
        // so reopening shows the last unsaved selection (shared-112).
        trimEditorMeditation = meditation.copy(
            trimStartMs = editState.editedTrimStartMs,
            trimEndMs = editState.editedTrimEndMs
        ),
        onConfirmDiscard = {
            showDiscardDialog = false
            onDismiss()
        },
        onKeepEditing = { showDiscardDialog = false },
        onTrimBack = { trimStartMs, trimEndMs ->
            editState = editState.copy(editedTrimStartMs = trimStartMs, editedTrimEndMs = trimEndMs)
            showTrimEditor = false
        }
    )
}

/** Discard-Dialog (shared-110) + Vollbild-Trim-Editor-Overlay (shared-107/108/112). */
@Composable
private fun EditSheetModals(
    showDiscardDialog: Boolean,
    showTrimEditor: Boolean,
    trimEditorMeditation: GuidedMeditation,
    onConfirmDiscard: () -> Unit,
    onKeepEditing: () -> Unit,
    onTrimBack: (Long?, Long?) -> Unit
) {
    if (showDiscardDialog) {
        DiscardDialog(onConfirmDiscard = onConfirmDiscard, onKeepEditing = onKeepEditing)
    }
    // "Zurück" carries the selection into the buffer and marks the editor dirty; it never
    // saves on its own — the outer editor owns save/discard.
    if (showTrimEditor) {
        TrimEditorScreen(meditation = trimEditorMeditation, onBack = onTrimBack)
    }
}

/**
 * Stoppt einen laufenden Gong-Vorhör-Preview, wenn der Editor verlassen wird.
 * `rememberUpdatedState` haelt die aktuelle Lambda-Referenz, ohne den Effekt neu
 * zu starten (detekt LambdaParameterInRestartableEffect).
 */
@Composable
private fun StopGongPreviewOnDispose(onStopGongPreview: () -> Unit) {
    val currentStop by rememberUpdatedState(onStopGongPreview)
    DisposableEffect(Unit) {
        onDispose { currentStop() }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun EditorTopBar(mode: EditSheetMode, saveEnabled: Boolean, onCancel: () -> Unit, onSave: () -> Unit) {
    val theme = LocalStillMomentColors.current
    val cancelLabel = stringResource(R.string.common_cancel)
    val saveText = when (mode) {
        EditSheetMode.IMPORT -> stringResource(R.string.guided_meditations_import_action)
        EditSheetMode.EDIT -> stringResource(R.string.common_save)
    }
    CenterAlignedTopAppBar(
        title = {},
        navigationIcon = {
            IconButton(
                onClick = onCancel,
                modifier = Modifier.semantics { contentDescription = cancelLabel }
            ) {
                Icon(
                    imageVector = Icons.Default.Close,
                    contentDescription = null,
                    tint = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }
        },
        actions = {
            Button(
                onClick = onSave,
                enabled = saveEnabled,
                colors = ButtonDefaults.buttonColors(
                    containerColor = theme.interactive,
                    contentColor = MaterialTheme.colorScheme.onPrimary
                ),
                modifier = Modifier.padding(end = 12.dp)
            ) {
                Text(
                    text = saveText,
                    style = MaterialTheme.typography.labelLarge
                )
            }
        },
        colors = TopAppBarDefaults.topAppBarColors(
            containerColor = MaterialTheme.colorScheme.background
        ),
        // android-088: Die Statusleiste haelt bereits die NavHost-Scaffold frei.
        windowInsets = WindowInsets(0, 0, 0, 0),
        modifier = Modifier.testTag("editSheet.topBar")
    )
}

@Composable
private fun DiscardDialog(onConfirmDiscard: () -> Unit, onKeepEditing: () -> Unit) {
    AlertDialog(
        onDismissRequest = onKeepEditing,
        title = {
            Text(text = stringResource(R.string.guided_meditations_edit_discard_title))
        },
        confirmButton = {
            TextButton(onClick = onConfirmDiscard) {
                Text(
                    text = stringResource(R.string.guided_meditations_edit_discard_confirm),
                    color = MaterialTheme.colorScheme.error
                )
            }
        },
        dismissButton = {
            TextButton(onClick = onKeepEditing) {
                Text(text = stringResource(R.string.guided_meditations_edit_discard_keep_editing))
            }
        }
    )
}

/** Editierbare Felder des Editors, gebündelt zur Begrenzung der Parameterzahl. */
@androidx.compose.runtime.Immutable
private data class EditSheetFields(
    val teacherText: String,
    val nameText: String,
    val startGongEnabled: Boolean,
    val endGongEnabled: Boolean,
    val gongSoundId: String,
    val trimStartMs: Long? = null,
    val trimEndMs: Long? = null
)

/**
 * Builds the editor's interaction callbacks. Field mutations route through [setState] with a
 * `copy` of the current [state]; the trim "remove" resets both points (shared-112).
 */
private fun editCallbacks(
    state: EditSheetState,
    setState: (EditSheetState) -> Unit,
    onPreviewGong: (String) -> Unit,
    onSave: () -> Unit,
    onOpenTrimEditor: () -> Unit
) = EditSheetCallbacks(
    onTeacherChange = { setState(state.copy(editedTeacher = it)) },
    onNameChange = { setState(state.copy(editedName = it)) },
    onStartGongChange = { setState(state.copy(editedStartGongEnabled = it)) },
    onEndGongChange = { setState(state.copy(editedEndGongEnabled = it)) },
    onGongSoundChange = { setState(state.copy(editedGongSoundId = it)) },
    onPreviewGong = onPreviewGong,
    onSave = onSave,
    onOpenTrimEditor = onOpenTrimEditor,
    onRemoveTrim = { setState(state.copy(editedTrimStartMs = null, editedTrimEndMs = null)) }
)

/** Maps the editor state to the bundled UI fields. */
private fun EditSheetState.toFields() = EditSheetFields(
    teacherText = editedTeacher,
    nameText = editedName,
    startGongEnabled = editedStartGongEnabled,
    endGongEnabled = editedEndGongEnabled,
    gongSoundId = editedGongSoundId,
    trimStartMs = editedTrimStartMs,
    trimEndMs = editedTrimEndMs
)

/** Interaktions-Callbacks des Editors, gebündelt zur Begrenzung der Parameterzahl. */
@androidx.compose.runtime.Immutable
private data class EditSheetCallbacks(
    val onTeacherChange: (String) -> Unit,
    val onNameChange: (String) -> Unit,
    val onStartGongChange: (Boolean) -> Unit,
    val onEndGongChange: (Boolean) -> Unit,
    val onGongSoundChange: (String) -> Unit,
    val onPreviewGong: (String) -> Unit,
    val onSave: () -> Unit,
    val onOpenTrimEditor: () -> Unit = {},
    val onRemoveTrim: () -> Unit = {}
)

@Composable
private fun MeditationEditContent(
    meditation: GuidedMeditation,
    mode: EditSheetMode,
    fields: EditSheetFields,
    availableTeachers: ImmutableList<String>,
    callbacks: EditSheetCallbacks,
    modifier: Modifier = Modifier,
    waveform: MeditationWaveform? = null
) {
    val teacherFocus = remember { FocusRequester() }
    val nameFocus = remember { FocusRequester() }

    LaunchedEffect(mode, meditation.id) {
        if (mode == EditSheetMode.IMPORT && fields.nameText.isBlank()) {
            nameFocus.requestFocus()
        }
    }

    Column(
        modifier = modifier
            .fillMaxSize()
            .testTag("editSheet.content")
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 20.dp)
            .padding(bottom = ScrollEndGap)
    ) {
        EditSheetSectionHeader(textRes = R.string.guided_meditations_edit_section_info)
        Spacer(modifier = Modifier.height(12.dp))

        EditSheetTeacherField(
            value = fields.teacherText,
            availableTeachers = availableTeachers,
            onValueChange = callbacks.onTeacherChange,
            teacherFocus = teacherFocus,
            onImeNext = { nameFocus.requestFocus() }
        )

        Spacer(modifier = Modifier.height(16.dp))

        EditSheetNameField(
            value = fields.nameText,
            onValueChange = callbacks.onNameChange,
            nameFocus = nameFocus,
            onImeAction = callbacks.onSave
        )

        Spacer(modifier = Modifier.height(12.dp))

        EditSheetFileInfoFooter(meditation = meditation)

        Spacer(modifier = Modifier.height(28.dp))

        PlaybackRangeSection(
            fileDurationMs = meditation.duration,
            trimStartMs = fields.trimStartMs,
            trimEndMs = fields.trimEndMs,
            waveform = waveform,
            onOpenEditor = callbacks.onOpenTrimEditor,
            onRemoveTrim = callbacks.onRemoveTrim
        )

        Spacer(modifier = Modifier.height(28.dp))

        GongSection(
            startGongEnabled = fields.startGongEnabled,
            endGongEnabled = fields.endGongEnabled,
            gongSoundId = fields.gongSoundId,
            onStartGongChange = callbacks.onStartGongChange,
            onEndGongChange = callbacks.onEndGongChange,
            onGongSoundChange = callbacks.onGongSoundChange,
            onPreviewGong = callbacks.onPreviewGong
        )
    }
}

/**
 * "Wiedergabebereich"-Abschnitt (shared-107): Section-Header (Key aus Phase B) plus die
 * [PlaybackRangeCard] und der erklärende Hinweistext. Ersetzt die in Phase A bewusst
 * weggelassenen mm:ss-Felder.
 */
@Composable
private fun PlaybackRangeSection(
    fileDurationMs: Long,
    trimStartMs: Long?,
    trimEndMs: Long?,
    onOpenEditor: () -> Unit,
    onRemoveTrim: () -> Unit,
    modifier: Modifier = Modifier,
    waveform: MeditationWaveform? = null
) {
    Column(modifier = modifier) {
        EditSheetSectionHeader(textRes = R.string.guided_meditations_edit_section_playback_range)
        Spacer(modifier = Modifier.height(12.dp))
        PlaybackRangeCard(
            fileDurationMs = fileDurationMs,
            trimStartMs = trimStartMs,
            trimEndMs = trimEndMs,
            waveform = waveform,
            onOpenEditor = onOpenEditor,
            onRemoveTrim = onRemoveTrim
        )
        Spacer(modifier = Modifier.height(8.dp))
        Text(
            text = stringResource(R.string.playback_range_help),
            style = TextStyle.caption.toComposeTextStyle(),
            color = MaterialTheme.colorScheme.onSurfaceVariant
        )
    }
}

@Composable
private fun EditSheetSectionHeader(textRes: Int, modifier: Modifier = Modifier) {
    Text(
        text = stringResource(textRes),
        style = TextStyle.section.toComposeTextStyle(),
        color = LocalStillMomentColors.current.textPrimary,
        modifier = modifier
    )
}

/**
 * "Zusätzlicher Gong"-Abschnitt (shared-106): zwei Schalter (Anfang/Ende) und —
 * sobald mindestens einer aktiv ist — der geteilte Karten-Klang-Picker (ohne
 * Vibration, ohne Lautstärke-Regler). 1:1 Pendant zur iOS-Editor-Section.
 */
@Suppress("LongParameterList") // Section coordinates two toggles plus the picker
@Composable
private fun GongSection(
    startGongEnabled: Boolean,
    endGongEnabled: Boolean,
    gongSoundId: String,
    onStartGongChange: (Boolean) -> Unit,
    onEndGongChange: (Boolean) -> Unit,
    onGongSoundChange: (String) -> Unit,
    onPreviewGong: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    // Meditation gongs exclude vibration (no haptic option, no volume slider).
    val sounds = remember { GongSound.allSounds.filter { it.id != GongSound.VIBRATION_ID }.toImmutableList() }

    // ID der Zeile, deren Vorhören gerade klingt (treibt den Ring) — wie im Timer-Picker.
    var previewingSoundId by remember { mutableStateOf<String?>(null) }
    var previewTick by remember { mutableIntStateOf(0) }
    LaunchedEffect(previewTick) {
        if (previewingSoundId != null) {
            delay(PREVIEW_RING_DURATION_MS)
            previewingSoundId = null
        }
    }
    val preview: (String) -> Unit = { soundId ->
        onPreviewGong(soundId)
        previewingSoundId = soundId
        previewTick++
    }

    Column(modifier = modifier) {
        EditSheetSectionHeader(textRes = R.string.guided_meditations_edit_section_gong)
        Spacer(modifier = Modifier.height(8.dp))

        GongToggleRow(
            labelRes = R.string.guided_meditations_edit_start_gong,
            hintRes = R.string.accessibility_edit_sheet_start_gong_hint,
            checked = startGongEnabled,
            onCheckedChange = onStartGongChange,
            testTag = "editSheet.toggle.startGong"
        )
        GongToggleRow(
            labelRes = R.string.guided_meditations_edit_end_gong,
            hintRes = R.string.accessibility_edit_sheet_end_gong_hint,
            checked = endGongEnabled,
            onCheckedChange = onEndGongChange,
            testTag = "editSheet.toggle.endGong"
        )

        Spacer(modifier = Modifier.height(8.dp))
        Text(
            text = stringResource(R.string.guided_meditations_edit_gong_hint),
            style = TextStyle.caption.toComposeTextStyle(),
            color = MaterialTheme.colorScheme.onSurfaceVariant
        )

        if (GongSelectionLogic.isSoundListVisible(startGongEnabled, endGongEnabled)) {
            Spacer(modifier = Modifier.height(16.dp))
            GongSoundCard(
                sounds = sounds,
                selectedSoundId = gongSoundId,
                previewingSoundId = previewingSoundId,
                onSelect = { soundId ->
                    onGongSoundChange(soundId)
                    preview(soundId)
                },
                onPreview = preview,
                modifier = Modifier.testTag("editSheet.gongSounds"),
                testTagPrefix = "editSheetGong"
            )
        }
    }
}

@Composable
private fun GongToggleRow(
    labelRes: Int,
    hintRes: Int,
    checked: Boolean,
    onCheckedChange: (Boolean) -> Unit,
    testTag: String,
    modifier: Modifier = Modifier
) {
    val hint = stringResource(hintRes)
    Row(
        modifier = modifier
            .fillMaxWidth()
            .padding(vertical = 4.dp)
            .semantics { contentDescription = hint },
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.SpaceBetween
    ) {
        Text(
            text = stringResource(labelRes),
            style = TextStyle.body.toComposeTextStyle(),
            color = LocalStillMomentColors.current.textPrimary,
            modifier = Modifier.weight(1f)
        )
        Switch(
            checked = checked,
            onCheckedChange = onCheckedChange,
            // The default colours are too pale on the light background.
            colors = if (LocalStillMomentColors.current.isDark) SwitchDefaults.colors() else stillMomentSwitchColors(),
            modifier = Modifier.testTag(testTag)
        )
    }
}

@Composable
private fun EditSheetTeacherField(
    value: String,
    availableTeachers: ImmutableList<String>,
    onValueChange: (String) -> Unit,
    teacherFocus: FocusRequester,
    onImeNext: () -> Unit
) {
    AutocompleteTextField(
        value = value,
        onValueChange = onValueChange,
        suggestions = availableTeachers,
        modifier = Modifier
            .fillMaxWidth()
            .focusRequester(teacherFocus),
        label = { Text(stringResource(R.string.guided_meditations_edit_teacher)) },
        placeholder = { Text(stringResource(R.string.guided_meditations_edit_teacher_placeholder)) },
        trailingIconValueProvider = value,
        onClear = { onValueChange("") },
        keyboardOptions = KeyboardOptions(
            capitalization = KeyboardCapitalization.Words,
            imeAction = ImeAction.Next
        ),
        keyboardActions = KeyboardActions(onNext = { onImeNext() })
    )
}

@Composable
private fun EditSheetNameField(
    value: String,
    onValueChange: (String) -> Unit,
    nameFocus: FocusRequester,
    onImeAction: () -> Unit
) {
    val focusManager = LocalFocusManager.current
    val clearLabel = stringResource(R.string.accessibility_clear_field)
    var nameFocused by remember { mutableStateOf(false) }

    OutlinedTextField(
        value = value,
        onValueChange = onValueChange,
        label = { Text(stringResource(R.string.guided_meditations_edit_name)) },
        placeholder = { Text(stringResource(R.string.guided_meditations_edit_name_placeholder)) },
        singleLine = false,
        maxLines = 3,
        modifier = Modifier
            .fillMaxWidth()
            .focusRequester(nameFocus)
            .onFocusChanged { state -> nameFocused = state.isFocused },
        trailingIcon = {
            if (nameFocused && value.isNotEmpty()) {
                IconButton(
                    onClick = { onValueChange("") },
                    modifier = Modifier
                        .size(36.dp)
                        .semantics { contentDescription = clearLabel }
                ) {
                    Icon(
                        imageVector = Icons.Default.Close,
                        contentDescription = null,
                        tint = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                }
            }
        },
        colors = OutlinedTextFieldDefaults.colors(
            focusedBorderColor = MaterialTheme.colorScheme.primary,
            unfocusedBorderColor = MaterialTheme.colorScheme.outline,
            focusedLabelColor = MaterialTheme.colorScheme.primary
        ),
        keyboardOptions = KeyboardOptions(
            capitalization = KeyboardCapitalization.Sentences,
            imeAction = ImeAction.Done
        ),
        keyboardActions = KeyboardActions(onDone = {
            focusManager.clearFocus()
            onImeAction()
        })
    )
}

/**
 * Datei-Info: eine Zeile "Dateiname  ·  Dauer" mit der vollen Dateilänge (shared-139).
 *
 * Die Dauer wird nie gekürzt und steht direkt hinter dem Namen. Der Name bekommt den
 * restlichen Platz (`weight(fill = false)`, damit kurze Namen die Dauer nicht nach rechts
 * schieben) und wird bei Überlänge in der Mitte gekürzt, sodass Anfang und Endung lesbar
 * bleiben. TalkBack liest Name und Dauer zusammen als ein Element.
 */
@Composable
private fun EditSheetFileInfoFooter(meditation: GuidedMeditation) {
    val textStyle = TextStyle.caption.toComposeTextStyle()
    val color = MaterialTheme.colorScheme.onSurfaceVariant
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(top = 4.dp)
            .semantics(mergeDescendants = true) {}
            .testTag("editSheet.fileInfo"),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Icon(
            imageVector = Icons.AutoMirrored.Outlined.InsertDriveFile,
            contentDescription = null,
            tint = color,
            modifier = Modifier
                .padding(end = 6.dp)
                .size(14.dp)
        )
        Text(
            text = meditation.fileName,
            style = textStyle,
            color = color,
            maxLines = 1,
            overflow = TextOverflow.MiddleEllipsis,
            // Die gekürzte Zeile ist schmaler als der zugeteilte Platz (das "…" ersetzt ganze
            // Zeichen). Rechtsbündig bleibt der Name direkt an der Dauer.
            textAlign = TextAlign.End,
            modifier = Modifier
                .weight(1f, fill = false)
                .testTag("editSheet.fileInfo.fileName")
        )
        Text(
            text = "  ·  ${meditation.formattedFileDuration}",
            style = textStyle,
            color = color,
            maxLines = 1,
            softWrap = false,
            modifier = Modifier.testTag("editSheet.fileInfo.duration")
        )
    }
}

// MARK: - Previews

@Preview(showBackground = true)
@Composable
private fun MeditationEditSheetDefaultPreview() {
    val meditation = GuidedMeditation(
        id = "1",
        fileUri = "content://test",
        fileName = "loving-kindness.mp3",
        duration = 1_200_000L,
        teacher = "Tara Brach",
        name = "Loving Kindness"
    )
    StillMomentTheme {
        Box(modifier = Modifier.padding(16.dp)) {
            MeditationEditContent(
                meditation = meditation,
                mode = EditSheetMode.EDIT,
                fields = previewFields(meditation.teacher, meditation.name),
                availableTeachers = persistentListOf("Tara Brach", "Jack Kornfield", "Jon Kabat-Zinn"),
                callbacks = previewCallbacks()
            )
        }
    }
}

@Preview(showBackground = true)
@Composable
private fun MeditationEditSheetImportPreview() {
    val meditation = GuidedMeditation(
        id = "2",
        fileUri = "content://test",
        fileName = "body-scan.mp3",
        duration = 900_000L,
        teacher = "",
        name = ""
    )
    StillMomentTheme {
        Box(modifier = Modifier.padding(16.dp)) {
            MeditationEditContent(
                meditation = meditation,
                mode = EditSheetMode.IMPORT,
                fields = previewFields("", ""),
                availableTeachers = persistentListOf("Tara Brach", "Jack Kornfield"),
                callbacks = previewCallbacks()
            )
        }
    }
}

private fun previewFields(teacher: String, name: String) = EditSheetFields(
    teacherText = teacher,
    nameText = name,
    startGongEnabled = false,
    endGongEnabled = false,
    gongSoundId = GongSound.DEFAULT_SOUND_ID
)

private fun previewCallbacks() = EditSheetCallbacks(
    onTeacherChange = {},
    onNameChange = {},
    onStartGongChange = {},
    onEndGongChange = {},
    onGongSoundChange = {},
    onPreviewGong = {},
    onSave = {}
)
