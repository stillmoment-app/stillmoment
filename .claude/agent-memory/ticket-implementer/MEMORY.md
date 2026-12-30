# Ticket Implementer - Key Learnings

## Ticket-Referenzen

- **Ticket-Dateinamen nie raten.** Ticket-ID und Dateiname stimmen nicht immer ueberein (z.B. `shared-013-timer-focus-mode.md` statt erwartetem `shared-013-timer-state-machine.md`). Immer per `Glob("dev-docs/tickets/**/shared-013-*.md")` suchen (deckt aktiv + `archive/` ab, Treffer unter `plans/` ignorieren) statt Dateinamen zu konstruieren.

## Android/Kotlin Tests

- [assumeTrue = Failure in connected-Tests](feedback_android_connected_assume_is_failure.md) — Opt-in-androidTests per `notClass`-Runner-Argument ausschließen; DataStore läuft im JVM-Test.
- [Mockito thenThrow scheitert bei suspend-Mocks](feedback_mockito_suspend_thenthrow.md) — bei `suspend`-Funktionen mit Checked Exception `thenAnswer { throw ... }` statt `thenThrow(...)`.
- [Android im Worktree: local.properties fehlt](feedback_worktree_android_local_properties.md) — aus Main-Checkout kopieren; Basis gegen Feature-Branch pruefen; kleine Screens per `wm size/density`.
- [Emulator mit Parallel-Agenten geteilt](feedback_shared_emulator_parallel_agents.md) — dev-App kann unter dir neu installiert werden; lastUpdateTime prüfen, nicht gegeninstallieren; Scratchpad auch geteilt (Präfix); `am instrument` statt connected*; "app died" = fremder Testlauf, freien Emulator nehmen; MP3 per run-as in den Cache + file://-VIEW.
- [Screengrab-Einzeltest: Sprachmix](project_android_screengrab_single_test_locale.md) — Einzelner Screenshot-Test liefert DE-UI mit EN-Quellen; Store-Bilder nur über vollen Lauf.
- [Doppelte Scaffold-Insets auf Android-Tabs](project_android_double_scaffold_insets.md) — innere Scaffold zieht Status-/Systemleiste nochmal ab (~65-70 dp); Timer gefixt, Library nicht.
- [runTest: backgroundScope braucht runCurrent](feedback_runtest_backgroundscope_runcurrent.md) — `advanceUntilIdle()` fuehrt backgroundScope-Arbeit nicht aus.
- [runTest + echter IO-Thread = virtueller Timeout-Flake](feedback_runtest_realthread_virtual_timeout.md) — IO-Dispatcher injizieren, TestDispatcher auf gleichem Scheduler.
- [Worktree-Guard: Bash-Formen](feedback_worktree_guard_bash_shapes.md) — mehrere Heredocs / `git -C ..` werden abgelehnt; Write-Tool + absolute Pfade.
- [adb-/Screenshot-Ketten im Worktree blockiert](feedback_worktree_guard_adb_scripts.md) — Einzelbefehle, URL quoten, Scratchpad-Skripte für Screenshot/Warten.
- [adb pm enable im Worktree blockiert](feedback_worktree_guard_adb_pm_enable.md) — Apps am Emulator nicht per `pm disable-user` abschalten; Wieder-Einschalten verweigert der Guard.
- [Worktree-Guard: git nicht in Ketten](feedback_worktree_guard_compound_git.md) — `git` allein aufrufen; lange Code-Einfügungen per Edit statt Python-Heredoc.
- [class=A,B-Filter überspringt Parameterized](feedback_connected_test_class_filter.md) — UI-Testklassen einzeln laufen lassen, Testanzahl im XML prüfen.
- [Sperrbildschirm/Media-Session am Emulator prüfen](feedback_android_lockscreen_media_verification.md) — Keyguard ist aus (locksettings), dumpsys media_session/services/notification, keyevent 85, Import per MediaStore-VIEW; Bildschirm aus → `cmd media_session dispatch stop` statt keyevent 86.
- [Player-Pre-Roll am Emulator erreichen](feedback_android_player_preroll_on_emulator.md) — App-Locale per `cmd locale`, Gong per Swipe-Edit, nur der runde Knopf öffnet den Player.
- [Compose-Kürzung testen](feedback_compose_text_overflow_testing.md) — hasVisualOverflow lügt bei einzeiligem Text; MiddleEllipsis-Glyphpositionen unbrauchbar; Lücke per TextAlign.End.
- [CI-UI-Test-Fehler: Artefakt lesen](feedback_ci_ui_test_failure_artifacts.md) — Stacktrace/Logcat nur im Artefakt; "Failed to inject touch input" kann "Knoten fehlt" heißen.

## Feature-Entfernungen (Refactoring)

- **CLAUDE.md Code-Beispiele pruefen.** Bei Feature-Entfernungen (z.B. Pause-Funktionalitaet) auch `ios/CLAUDE.md` und `android/CLAUDE.md` auf veraltete Code-Beispiele pruefen. Diese Dateien enthalten oft Architektur-Snippets die das entfernte Feature referenzieren.

## Grosse mechanische Migrationen (>200 Aufrufstellen)

- **Bridge-Layer ist sicherer als Big-Bang-Delete.** Bei Migrationen wie shared-099 (209 TypographyRole-Aufrufstellen) erst die Implementierung der alten API auf die neue umstellen — alle Aufrufstellen bleiben gruen. Erst danach mit Python-Script auf neue API migrieren und am Ende den Bridge-Layer loeschen. So bleibt das System jeden Commit lang funktionsfaehig.
- **Python-Sed-Script statt manueller Edits.** Mechanische Pattern-Replacements (TypographyRole.X.textStyle() -> TextStyle.Y.toComposeTextStyle()) lassen sich in einem Python-Script mit Mapping-Dict + Regex-Substitution erledigen — 24 Dateien in einem Commit, alle Tests gruen. Danach `ktlintMainSourceSetFormat` fuer Import-Sortierung.
- **Ktlint single-line parameter format.** Compose-Composables mit 3+ Parametern in mehreren Zeilen brauchen Trailing-Komma — bei `(arg1, arg2, arg3)` einzeilig stehen lassen sonst ktlint-Fehler "Single whitespace expected before parameter".

## Compose-Detailwissen

- **MatchingDeclarationName triggered nach Loeschungen.** Wenn die erste Top-Level-Declaration einer Datei umgestellt wird (z.B. LocalIsDarkTheme entfernt, danach ist `data class StillMomentColors` zuoberst), kann detekt `MatchingDeclarationName` triggern. Loesung: `@file:Suppress("MatchingDeclarationName")` am Datei-Anfang.
- **Compose Material `Typography` ist nicht @Composable.** Du kannst Material's `Typography(...)` nicht im Composable-Kontext bauen, daher kann Bold-Text-Setting (`LocalConfiguration.fontWeightAdjustment`) dort nicht abgefragt werden. Bridge: an Material-Slots statische Tokens binden, an direkten `Text(..., style = TextStyle.body.toComposeTextStyle())`-Aufrufstellen reagiert Bold-Text live.
- **`fontWeightAdjustment` erst ab API 31.** Auf API 26-30 ist `Configuration.fontWeightAdjustment` immer `0` (oder die Property existiert nicht). Schwere Schrift wird daher dort nicht honoriert — wir dokumentieren das und bauen kein Backport.
- **Compose `TextStyle` und unser Token-Enum kollidieren.** Namens-Kollision zwischen `androidx.compose.ui.text.TextStyle` und unserem `enum class TextStyle`. Loesung: `import com.stillmoment.presentation.ui.theme.TextStyle as TextToken` in Dateien, die beide brauchen (Modifier-Impl, Material-Bindings, Debug-Screen).

## Layout-Bugs ohne Unit-Test

- [iOS-Layout visuell verifizieren](feedback_ios_visual_verification.md) — Screenshots-Scheme seedet Fixtures, Simulator-Koordinaten sind Punkte (nicht Screenshot-Pixel), Vorher-Bild via gezieltem `git stash push -- <pfade>`.
- [Eigener Simulator bei Parallel-Agenten](feedback_dedicated_simulator_parallel_agents.md) — `simctl create` Wegwerf-Sim; auch Unit-Tests per `TEST_DEVICE=` (fremde Testergebnisse sonst); vorher `simctl bootstatus -b`.
- [Simulator-Verifikation einrichten](feedback_simulator_verification_setup.md) — App mit `-AppleLanguages "(de)"` starten (DE-only-Features); Hell/Dunkel kommt aus den App-Einstellungen; Lade-/Fehlerbild per gepatchtem Bundle; Share-Import per ShareInbox + `openurl`.
- [Darstellungswechsel/Neustart im Simulator](feedback_simulator_appearance_restart.md) — 12+ s Vorlauf; `simctl ui appearance` erreicht die laufende App nicht, Home löst den Neustart aus.
- [Geraetewechsel hell/dunkel nachstellen](feedback_simulator_device_appearance_switch.md) — simctl/XCUIDevice wirkungslos; traitOverrides per Darwin-Notification, XCUITest-Treiber, Player-Tap.
- [UI-Tests: Vorbereitung und Überblendung](feedback_ui_test_preparation_and_crossfade.md) — `-DisablePreparation` wirkt mit Testspeicher nicht; ausblendende Views sind nicht abfragbar.
- [axe zeigt AXValue "nan" bei Adjustable](feedback_axe_adjustable_value_nan.md) — VoiceOver-Wert des Atemkreises per Unit-Test prüfen; Tap-Geometrie des Kreises.
- [tap_by_id trifft Offscreen-Elemente nicht](feedback_tap_by_id_offscreen.md) — meldet Erfolg auch bei y > Bildschirm; erst scrollen, dann tippen.
- [Fester Kopf über ScrollView](feedback_fixed_header_scrollview.md) — `VStack { kopf; ScrollView }` statt `.safeAreaInset`; nur `List` clippt am Kopf.

## iOS Build, Lint, Tests

- [BUILD_FAILED ohne error: = Runner-Bootstrap-Crash](feedback_ios_test_runner_bootstrap_crash.md) — Simulator-Flake bei parallelen Sims; einmal neu laufen lassen. Auch: PASS mit winzigem TOTAL + Error 65.
- [Rote Tests hängen 10 min (simctl diagnose)](feedback_xcodebuild_diagnose_hang.md) — Kindprozess des eigenen xcodebuild beenden; echte Share Extension per Dateien-App bedienen.
- [BUILD_FAILED diagnostizieren](feedback_build_failed_diagnose.md) — Ausgabe von `make test-*-agent` beim ersten Lauf in eine Datei umleiten und dort nach `error:` greppen, nicht wiederholen. Android: `FAIL` mit alten Zahlen = Compile-Fehler.
- [iOS-Agent-Testausgabe zählt Assertions](feedback_ios_agent_test_output_counts.md) — FAILED = fehlgeschlagene Assertions, nicht Tests; Liste gekürzt; bootstatus umleiten.
- [SwiftLint --strict: max. 5 Parameter](feedback_ios_swiftlint_strict_param_count.md) — `make check` macht Warnungen zu Fehlern; mehr als 5 Parameter scheitert, Domain-Modell/Value Object übergeben statt Android-Signatur 1:1 portieren.
- [SwiftLint trailing_closure bei Closure als letztem Parameter](feedback_trailing_closure_last_param.md) — benannte Konstante oder Methodenreferenz statt Closure-Literal.
- [View in Type+Topic.swift aufteilen](feedback_view_extension_file_split.md) — verschachtelter `ViewModifier` mit Bindings, statt `private` zu lockern.
- [Echte Server-Antworten als Fixtures](feedback_real_world_fixtures_hooks.md) — Fixture-Ordner von Whitespace-Hooks ausnehmen; `// pragma: allowlist secret` in derselben Zeile.
- [Worktree-Build + UI-Test-Simulatorzustand](feedback_ios_worktree_and_ui_test_state.md) — Local.xcconfig in Worktree kopieren; LibraryFlowUITests-Empty-State-Fehler = alte Bibliothek auf Test-Simulator.
- [Live-Aktivität im Simulator](project_live_activity_simulator.md) — staleDate greift frühestens nach 120 s; Gerätesprache umstellen; Sperren per 2x lock.
- [Share-Extension auf iOS 26](project_share_extension_ios26_presentation.md) — Vollbild-Key ignoriert, Sheet opak; App-Dateien per Exception-Set ins Extension-Target; Simulator-Testwege.
- [Fastlane-Screenshot im Worktree](feedback_worktree_fastlane_screenshot.md) — Gemfile.lock, .bundle/config, vendor-Symlink aus Main; Symlink danach löschen.
- [Test gegen alten Release-Tag laufen lassen](feedback_ios_old_tag_test_run.md) — Worktree auf Tag im Scratchpad, TEST_RUNNER_-Env erreicht Unit-Tests, Guard-Fallen.
- [Test-Fixtures liegen flach im Bundle](project_test_fixtures_bundle_flat.md) — `url(forResource:withExtension:)` ohne `subdirectory:`.

## Cross-Platform-Migration (iOS Pendant existiert)

- **iOS-Referenz-Code lesen bevor angefangen wird.** Bei shared-Tickets mit iOS-Pendant (z.B. shared-099 / ios-048): die iOS-Implementierung ist die fachliche Quelle der Wahrheit. Erst `ios/StillMoment/Presentation/Views/Shared/TextStyle.swift` etc. lesen, dann Android nachziehen. Saemtliche Annahmen (Tokens-Anzahl, Bold-Mapping, Sample-Texte fuer Debug) werden 1:1 uebernommen — keine Erfindungen.
- **TTF-Dateien wiederverwenden.** Newsreader/Geist-Fonts unter `ios/StillMoment/Resources/Fonts/` lassen sich direkt nach `android/app/src/main/res/font/` kopieren (Naming: snake_case). Spart Asset-Bundle-Pflege auf beiden Plattformen.
- **Fixe Cross-Platform-Werte separat dokumentieren.** Bedeutungstragende, plattformidentische Daten (z.B. die Gong-WAVE-Envelopes aus shared-115) in eine eigene Spec-Datei legen, damit Android exakt spiegeln kann. Siehe [shared-115 Gong-WAVE-Spec](project_shared115_gong_wave_spec.md) — iOS ist Referenz, Werte stammen 1:1 aus dem Design-Handoff.
- [Store-/Mail-Links im Simulator](feedback_simulator_store_and_mail_links.md) — apps.apple.com = "Adresse ungueltig" (auch fremde Apps), mailto accepted=false, `simctl pbpaste`.
