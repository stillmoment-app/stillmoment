# Implementierungsplan: shared-150 (iOS)

Ticket: shared-150 (Hilfe-Texte in einfacher Sprache)
Erstellt: 2027-01-01

Reine Textänderung: Übersetzungstabellen der App und der Share Extension, der Quellenkatalog, zwei Beispieltexte
einer Vorschau. Kein Verhalten, keine Ansicht, kein Schlüssel und kein Typ ändert sich.

AK-Nummern (Reihenfolge wie im Ticket):

| Nr. | Kurzform |
|-----|----------|
| AK-1 | Anleitung für Webseiten, deutscher Wortlaut |
| AK-2 | Anleitung für Podcasts, deutscher Wortlaut |
| AK-3 | Anleitung für Dateien: Titel und Schlusssatz |
| AK-4 | Deutsche Quellenbeschreibungen |
| AK-5 | Kein „importieren"/„Import" mehr, es heißt „hinzufügen" |
| AK-6 | Englische Anleitungen: kein „import", kein „browser", dieselben drei Schritte |
| AK-7 | Schritt 3 beschreibt, was nach dem Teilen tatsächlich erscheint |
| AK-8 | Teilen aus Browser und Apple Podcasts, Hinzufügen aus Dateien unverändert |

## Annahmen

- **Nur iOS.** Android bleibt im Ticket `todo`.
- **Rangfolge der Wortlaute:** Ticket, dann der im Ticket verlinkte Entwurf (Canvas), dann eigener Entwurf. Aus dem
  Canvas kommen nur Wortlaute für Texte, die es heute gibt; sein Aufbau (Knöpfe in der Anleitung, Hilfe-Seite,
  Auswahl „Wo liegt deine Aufnahme?") gehört zu shared-152.
- **Bereich von AK-5:** alle sichtbaren und vorgelesenen Texte auf dem Weg einer geführten Meditation in die
  Bibliothek: Bibliotheks-Ansicht, Leerzustand, „Wo finde ich Meditationen?" mit Bannern und Anleitungen, Maske nach
  dem Teilen, Fehlermeldungen dieses Wegs, alle Texte der Share Extension, der Quellenkatalog. Nicht im Bereich:
  eigene Klänge des Timers (`custom.audio.*`, `praxis.*`) und die Einstellungen (`accessibility.appSettings.*`).
- **Englisch** folgt für dieselben Schlüssel demselben Muster: „add" statt „import", kein „browser". Die englischen
  Quellenbeschreibungen bleiben.
- **„Sammlung" / „collection"** steht in allen Texten der App und der Share Extension, sichtbar oder vorgelesen;
  „Bibliothek" / „library" kommt dort nicht vor. Der Tab heißt weiter „Meditationen". Das Glossar behält den
  Fachbegriff Bibliothek.
- **Anleitung für Dateien:** Der Canvas setzt in Schritt 1 einen Knopf „Dateien öffnen" unten in der Anleitung voraus.
  Den gibt es heute nicht (`HowToImportFilesView` zeigt nur Kopf, Einleitung und drei Schritte). Schritt 1 nennt
  deshalb die Knöpfe der Ansicht: „Meditation hinzufügen" in der leeren Sammlung, „+" oben rechts, sobald sie
  Meditationen enthält. Titel, Einleitung und Schritt 2 kommen aus dem Canvas; sie passen zum heutigen Ablauf.
- **Schlüssel und Typnamen bleiben** (`guided_meditations.import`, `ImportPrefill`, `HowToImport…View`,
  Accessibility-Identifier wie `library.button.import.emptyState`). Kommentare in Code und `.strings` sind keine
  Nutzertexte und bleiben.
- **Die App-Tabelle enthält `share.error.title` und `share.error.message` ein zweites Mal**, ohne dass die App sie
  liest (nur die Share Extension nutzt ihre eigene Fassung). Beide Fassungen bekommen denselben neuen Text.
- **Typografie:** Die `.strings`-Dateien sind UTF-8 und enthalten typografische Zeichen direkt, ohne Escape:
  deutsch „…“ (U+201E, U+201C), englisch “…” (U+201C, U+201D), Auslassung als ein Zeichen … (U+2026). Das Ticket
  schreibt das schließende Zeichen als gerades `"`; gemeint ist “ (U+201C). Im JSON-Katalog ebenso direkt.
- CHANGELOG: ein Eintrag unter „Changed (iOS)". CLAUDE.md und README: keine Änderung.

## Betroffene Codestellen

| Datei | Layer | Aktion | Beschreibung |
|-------|-------|--------|-------------|
| `ios/StillMoment/Resources/de.lproj/Localizable.strings` | Presentation (Ressource) | Texte ändern | Tabelle A |
| `ios/StillMoment/Resources/en.lproj/Localizable.strings` | Presentation (Ressource) | Texte ändern | Tabelle A |
| `ios/StillMomentShareExtension/de.lproj/Localizable.strings`, `en.lproj/Localizable.strings` | Share Extension (Ressource) | Texte ändern | Tabelle B |
| `ios/StillMoment/Resources/MeditationSources/meditation_sources.json` | Infrastructure (Ressource) | Texte ändern | Tabelle C, nur `de` |
| `ios/StillMoment/Presentation/Views/GuidedMeditations/ContentGuideSheet.swift` | Presentation | Vorschau-Daten ändern | `previewGroups`: Beschreibungen von Gein und Brähler wie Tabelle C |
| `ios/StillMomentTests/Presentation/LibraryHelpWordingTests.swift` | Test | Neu | Wortlaut der Anleitungen, Wortverbot, Knopfbeschriftungen |
| `ios/StillMomentTests/Infrastructure/MeditationSourceRepositoryTests.swift` | Test | Erweitern | Beschreibungen des ausgelieferten Katalogs |
| `dev-docs/reference/glossary.md` | Doku | Korrigieren | Abschnitt „Bibliothek", Begriffstabelle |
| `CHANGELOG.md` | Doku | Ergänzen | Eintrag unter `[Unreleased]` → „Changed (iOS)" |

Ohne Änderung, per Suche geprüft: `Localizable.stringsdict` (kein Treffer), `Info.plist` der App und der Extension
(`com.stillmoment.import` ist ein interner URL-Name), keine `InfoPlist.strings`, keine weiteren Texte in Swift-Dateien
außer der Vorschau oben. Die Views selbst bleiben, weil sie nur Schlüssel nennen.

### Tabelle A: App-Texte (`StillMoment/Resources/*.lproj/Localizable.strings`)

Nur Schlüssel mit geändertem Wert. „–" heißt: Wert bleibt.

**Bibliothek und Leerzustand**

| Schlüssel | DE neu | EN neu |
|-----------|--------|--------|
| `guided_meditations.import` | Meditation hinzufügen | Add meditation |
| `guided_meditations.empty.message` | Hole dir Meditationen von Lehrenden, die dir gefallen, in deine persönliche Sammlung. | Bring meditations from your favorite teachers and build a collection that's truly yours. |
| `guided_meditations.import.action` | Hinzufügen | Add |
| `accessibility.library.add.hint` | Öffnet die Dateiauswahl zum Hinzufügen einer geführten Meditation | Opens file picker to add a guided meditation |
| `accessibility.library.import.hint` | Öffnet die Dateiauswahl zum Hinzufügen deiner ersten geführten Meditation | Opens file picker to add your first guided meditation |
| `guided_meditations.migration.title` | Sammlung wird aktualisiert | Updating Your Collection |
| `accessibility.library.search.field` | Sammlung durchsuchen | Search collection |

**Banner in „Wo finde ich Meditationen?"** (Titel wie die Anleitung)

| Schlüssel | DE neu | EN neu |
|-----------|--------|--------|
| `…guide.banner.browser.title` | So holst du eine Meditation von einer Webseite | How to get a meditation from a website |
| `…guide.banner.browser.subtitle` | Link gedrückt halten → Teilen → Still Moment. | – |
| `…guide.banner.files.title` | So holst du eine Meditation aus deinen Dateien | How to get a meditation from your files |
| `…guide.banner.files.subtitle` | „Meditation hinzufügen“ → Aufnahme wählen. | “Add meditation” → Pick a recording. |
| `…guide.banner.podcasts.title` | So holst du eine Meditation aus einem Podcast | How to get a meditation from a podcast |

**Anleitung für Webseiten** (`guided_meditations.guide.howto.browser.*`)

| Schlüssel | DE neu | EN neu |
|-----------|--------|--------|
| `title` | So holst du eine Meditation von einer Webseite | How to get a meditation from a website |
| `intro` | Du musst nichts herunterladen. Du schickst die Aufnahme direkt von der Webseite an Still Moment. | No need to download anything. You send the recording straight from the website to Still Moment. |
| `step1.title` | Aufnahme gedrückt halten | Touch and hold the recording |
| `step1.body` | Halte den Finger auf dem Link zur Aufnahme, bis ein Menü erscheint. Tippe auf „Teilen…“. | Touch and hold the link to the recording until a menu appears. Tap “Share…”. |
| `step2.title` | Still Moment wählen | Choose Still Moment |
| `step2.body` | Tippe auf Still Moment und dann auf „Fertig“. | Tap Still Moment, then tap “Done”. |
| `step3.title` | Zurück zu Still Moment | Back to Still Moment |
| `step3.body` | Öffne Still Moment. Prüfe die Angaben und tippe auf „Hinzufügen“. | Open Still Moment. Check the details, then tap “Add”. |

**Anleitung für Podcasts** (`guided_meditations.guide.howto.podcasts.*`)

| Schlüssel | DE neu | EN neu |
|-----------|--------|--------|
| `title` | So holst du eine Meditation aus einem Podcast | How to get a meditation from a podcast |
| `intro` | Viele Lehrende veröffentlichen ihre Meditationen als Podcast. Eine einzelne Folge kannst du in deine Sammlung holen. | Many teachers publish their meditations as a podcast. You can add a single episode to your collection. |
| `step1.title` | – (Folge suchen) | – (Find the episode) |
| `step1.body` | – (Öffne die App „Podcasts“ und suche die Folge, die du hören möchtest.) | – (Open the Podcasts app and find the episode you'd like to hear.) |
| `step2.title` | – (Folge teilen) | – (Share the episode) |
| `step2.body` | Öffne die Folge und tippe auf das Teilen-Symbol. Tippe auf Still Moment und dann auf „Fertig“. | Open the episode and tap the share icon. Tap Still Moment, then tap “Done”. |
| `step3.title` | Zurück zu Still Moment | Back to Still Moment |
| `step3.body` | Öffne Still Moment. Prüfe die Angaben und tippe auf „Hinzufügen“. | Open Still Moment. Check the details, then tap “Add”. |
| `note` | Du kannst nur einzelne Folgen hinzufügen, keine ganzen Podcasts. | – (You can only add single episodes, not whole podcasts.) |

**Anleitung für Dateien** (`guided_meditations.guide.howto.files.*`)

| Schlüssel | DE neu | EN neu |
|-----------|--------|--------|
| `title` | So holst du eine Meditation aus deinen Dateien | How to get a meditation from your files |
| `intro` | Die Aufnahme liegt schon auf deinem iPhone? Dann wählst du sie direkt aus. | Is the recording already on your iPhone? Then you can pick it directly. |
| `step1.title` | „Meditation hinzufügen“ tippen | Tap “Add meditation” |
| `step1.body` | Tippe in Still Moment auf „Meditation hinzufügen“ oder oben rechts auf „+“. Die Dateien-App öffnet sich. | In Still Moment, tap “Add meditation” or “+” at the top right. The Files app opens. |
| `step2.title` | – (Aufnahme wählen) | – (Pick a recording) |
| `step2.body` | Suche die Aufnahme, zum Beispiel im Ordner „Downloads“, und tippe sie an. | Find the recording, for example in the Downloads folder, and tap it. |
| `step3.title` | Fertig | Done |
| `step3.body` | Prüfe die Angaben und tippe auf „Hinzufügen“. | Check the details, then tap “Add”. |

**Fehlermeldungen**

| Schlüssel | DE neu | EN neu |
|-----------|--------|--------|
| `error.importFailed` | Meditation konnte nicht hinzugefügt werden | The meditation could not be added |
| `error.fileOpenImportFailed` | Die Datei konnte nicht hinzugefügt werden | The file could not be added |
| `error.alreadyImported` | Diese Aufnahme ist schon in deiner Sammlung | This recording is already in your collection |
| `error.alreadyImported.withInfo` | Diese Aufnahme ist schon in deiner Sammlung · %1$@ – %2$@ | This recording is already in your collection · %1$@ – %2$@ |
| `share.error.title` | Hinzufügen fehlgeschlagen | Adding Failed |
| `share.error.message` | Die Datei konnte nicht hinzugefügt werden. | The file could not be added. |
| `share.download.error.episode_unavailable.message` | – (Diese Folge kann leider nicht übernommen werden.) | Unfortunately, this episode can't be added. |

### Tabelle B: Share Extension (`StillMomentShareExtension/*.lproj/Localizable.strings`)

| Schlüssel | DE neu | EN neu |
|-----------|--------|--------|
| `share.confirmation.message` | Öffne Still Moment, um die Aufnahme in deine Sammlung zu holen. | Open Still Moment to add the recording to your collection. |
| `share.unsupportedFormat.message` | Nur MP3- und M4A-Dateien können hinzugefügt werden. | Only MP3 and M4A files can be added. |
| `share.error.title` | Hinzufügen fehlgeschlagen | Adding Failed |
| `share.error.message` | Die Datei konnte nicht hinzugefügt werden. | The file could not be added. |

`share.button.done` bleibt „Fertig" / “Done” – darauf verweist Schritt 2 der Anleitungen.

### Tabelle C: Quellenkatalog (`meditation_sources.json`, nur Feld `description` unter `de`)

| `id` | Neu |
|------|-----|
| `koeln` (Kirsten Tofahrn) | Kurze Übungen für den Einstieg und für den Alltag. Auch aus dem MBSR-Kurs. |
| `braehler` (Christine Brähler) | Meditationen für mehr Freundlichkeit mit dir selbst. |
| `mangold` (Jörg Mangold) | Achtsamkeit und Selbstmitgefühl, von kurz bis lang. Auch aus dem MBSR-Kurs. |
| `gein` (Melissa Gein) | Großes Archiv mit kurzen und langen Übungen, auch zur Entspannung. |

Name, Angebot, Host, Adresse und Reihenfolge bleiben, ebenso alles unter `en`.

## API-Recherche

Keine neuen Framework-APIs. Die Tests lesen Texte wie `RemainingTimeWordingTests` über das `.lproj`-Bundle der
jeweiligen Sprache, unabhängig von der Sprache des Testlaufs.

## Design-Entscheidungen

Begriffe nach `codebase-design`: Modul, Schnittstelle, Naht.

### 1. Die Übersetzungstabelle je Sprache ist die Testfläche

**Ausgangslage:** Views und ViewModels nennen nur Schlüssel; den Wortlaut hält die Tabelle je Sprache. Das ist die
bestehende Naht zwischen Ansicht und Text, und bestehende Tests (`RemainingTimeWordingTests`, `MinuteWordingTests`,
`InboxErrorTests`) prüfen Wortlaute bereits dort.

**Entscheidung:** Die neuen Tests lesen die Tabellen der ausgelieferten App: je Sprache das `.lproj`-Bundle aus
`Bundle.main`, für die Share Extension dasselbe aus dem eingebetteten Paket
(`Bundle.main.builtInPlugInsURL` → `StillMomentShareExtension.appex`). Kein neuer Typ im Produktionscode.

**Verworfen:** Ein Domänen-Typ „Anleitung" (Titel, Einleitung, Schritte) als Quelle für Views und Tests. Er hätte
heute genau einen Nutzer je Anleitung, und shared-152 baut den Einstieg ohnehin neu.

### 2. Das Wortverbot gilt für die ganze Tabelle, mit benannten Ausnahmen

**Trade-off:** Eine Liste der Schlüssel „im Bereich" wäre genau, veraltet aber mit jedem neuen Text. Die ganze Tabelle
zu prüfen erfasst neue Texte von selbst, braucht aber Ausnahmen für die Bereiche außerhalb des Tickets.

**Entscheidung:** Der Test liest alle Einträge der App-Tabelle (deutsch und englisch), alle Einträge der
Extension-Tabelle und alle Beschreibungen des Katalogs. Kein Wert enthält „import" oder „browser", ohne Rücksicht auf
Groß- und Kleinschreibung (deckt „importieren", „Import", „imported" ab). Ausgenommen sind Schlüssel mit den
Präfixen `custom.audio.`, `praxis.` und `accessibility.appSettings.`. Die Ausnahmen stehen als kommentierte Liste im
Test (eigene Klänge des Timers, Einstellungen).

## Refactorings

Keine.

## Fachliche Szenarien und Tests

Neue Testdatei `LibraryHelpWordingTests` (Unit-Test-Target, liest `Bundle.main` der Host-App). Jede Anleitung wird als
Ganzes verglichen: Titel, Einleitung, drei Schritt-Titel, drei Schritt-Texte in ihrer Reihenfolge.

### AK-1: Anleitung für Webseiten (deutsch)

- Gegeben: die App auf Deutsch
  Wenn: die Anleitung für Webseiten erscheint
  Dann: Titel, Einleitung und die drei Schritte lauten wörtlich wie im Ticket
  → `testGermanWebsiteGuideReadsAsAgreed`

### AK-2: Anleitung für Podcasts (deutsch)

- Gegeben: die App auf Deutsch
  Wenn: die Anleitung für Podcasts erscheint
  Dann: Titel, Einleitung und die drei Schritte lauten wörtlich wie im Ticket; der Hinweis darunter spricht von
  „hinzufügen"
  → `testGermanPodcastGuideReadsAsAgreed`

### AK-3: Anleitung für Dateien (deutsch)

- Gegeben: die App auf Deutsch
  Wenn: die Anleitung für Dateien erscheint
  Dann: sie heißt „So holst du eine Meditation aus deinen Dateien" und ihr letzter Schritt endet mit „Prüfe die Angaben
  und tippe auf „Hinzufügen“."
  → `testGermanFilesGuideHasAgreedTitleAndEnding`

- Gegeben: „Wo finde ich Meditationen?" ist offen
  Wenn: die drei Banner erscheinen
  Dann: jedes Banner trägt den Titel seiner Anleitung, deutsch und englisch
  → `testEachBannerCarriesTheTitleOfItsGuide`

- Gegeben: die Anleitung für Dateien, deutsch oder englisch
  Dann: Schritt 1 nennt den Knopf der leeren Sammlung (`guided_meditations.import`) und das „+" der gefüllten
  → `testFirstStepOfFilesGuideNamesBothWaysToAdd`

### AK-4: Quellenbeschreibungen

- Gegeben: der ausgelieferte Katalog
  Wenn: die deutschen Quellen erscheinen
  Dann: die vier Beschreibungen lauten wörtlich wie im Ticket, zugeordnet über den Namen
  → `MeditationSourceRepositoryTests.testShippedGermanDescriptionsUsePlainLanguage`

- Gegeben: der ausgelieferte Katalog
  Dann: die vier englischen Beschreibungen lauten wie bisher
  → `MeditationSourceRepositoryTests.testShippedEnglishDescriptionsAreUnchanged`

### AK-5: „hinzufügen" statt „importieren"

- Gegeben: alle Texte der App, der Share Extension und des Katalogs, deutsch und englisch
  Dann: außerhalb der benannten Ausnahmen enthält keiner „import" oder „browser"
  → `testNoTextOnTheWayIntoTheLibrarySaysImportOrBrowser`

- Gegeben: VoiceOver steht auf dem „+"-Knopf der Bibliothek
  Dann: er wird als „Meditation hinzufügen" vorgelesen (englisch „Add meditation"); der Knopf im Leerzustand trägt
  dieselbe Beschriftung
  → `testAddButtonIsReadAsAddMeditation`

- Gegeben: die Maske nach dem Teilen oder nach der Dateiauswahl
  Dann: der Knopf zum Bestätigen heißt „Hinzufügen" (englisch „Add"); gelesen über
  `GuidedMeditationEditSheetMode.importMode.saveButtonKey`
  → `testConfirmButtonAfterSharingSaysAdd`

- Gegeben: alle Texte der App und der Share Extension, deutsch und englisch
  Dann: keiner enthält „Bibliothek" oder „library"
  → `testTextsCallTheLibraryACollection`

- Gegeben: die leere Sammlung
  Dann: ihr Text lädt dazu ein, sich eine Sammlung aufzubauen
  → `testEmptyLibraryInvitesToBuildACollection`

### AK-6: Englische Anleitungen

- Gegeben: die App auf Englisch
  Wenn: eine der drei Anleitungen erscheint
  Dann: Titel, Einleitung und drei Schritte lauten wörtlich wie in Tabelle A
  → `testEnglishWebsiteGuideReadsAsAgreed`, `testEnglishPodcastGuideReadsAsAgreed`, `testEnglishFilesGuideReadsAsAgreed`

Dass kein englischer Text „import" oder „browser" enthält, belegt der Test zu AK-5.

### AK-7: Schritt 3 beschreibt, was erscheint

Nach dem Teilen und nach der Dateiauswahl öffnet die Bibliothek eine Maske mit den Feldern „Lehrer/Guide" und „Name",
vorbelegt aus der Datei; bei Links und Podcast-Folgen steht davor „Meditation wird geladen…". Das belegen die
bestehenden Tests `FileOpenHandlerImportFlowTests.testImportFile_validMP3_publishesPendingImportSignal`,
`GuidedMeditationsListViewModelTests.testImportMeditationOpensEditSheetWithDraft` und
`testImportMeditationDraftPrefilledFromID3`.

Die Meditation liegt erst in der Bibliothek, wenn der Knopf „Hinzufügen" getippt ist; Schließen verwirft sie
(`testImportMeditationOpensSheetButLeavesLibraryEmpty`, `testCancelImportLeavesLibraryEmptyAndClearsPending`).
Der Knopf ist gesperrt, solange Lehrer oder Name leer sind (`EditSheetState.isValid`). Schritt 3 sagt deshalb „Prüfe
die Angaben" und nennt diesen Knopf.

- Gegeben: eine der drei Anleitungen, deutsch oder englisch
  Dann: Schritt 3 nennt die Beschriftung des Knopfs, der die Maske bestätigt
  (`GuidedMeditationEditSheetMode.importMode.saveButtonKey`)
  → `testLastStepOfEachGuideNamesTheConfirmButton`

### AK-8: Kein Verhalten ändert sich

Belegt durch die bestehenden Tests, die unverändert grün bleiben: `FileOpenHandlerTests`,
`FileOpenHandlerImportFlowTests`, `GuidedMeditationsListViewModelTests` (samt `+ImportFlow`), `InboxHandlerTests`
(samt Erweiterungen), `InboxErrorTests`, `ShareInboxTests`, `GuidedMeditationEditSheetModeTests`,
`ContentGuideViewModelTests`, `MeditationSourceCatalogTests` und die UI-Tests `LibraryFlowUITests`.

### Bestehende Tests

Kein bestehender Unit-, UI- oder Screenshot-Test erwartet einen der alten Texte: sie prüfen Schlüssel und
Accessibility-Identifier. Der Beispielkatalog in `MeditationSourceRepositoryTests` („MBSR, MSC, Körperscans.") ist
Testmaterial für das Einlesen und bleibt.

`ScreenshotTests.testScreenshot13_importGuide` verlangt, dass das Podcast-Banner ohne Scrollen sichtbar ist. Die neuen
Banner-Titel sind länger und brechen um. Nach der Textänderung einmal ausführen:
`make screenshot-single TEST=testScreenshot13_importGuide`, dazu `LibraryFlowUITests`.

## Dokumentation

- **CHANGELOG.md**, `[Unreleased]` → „Changed (iOS)": ein Eintrag, dass die Anleitungen und die Beschreibungen der
  empfohlenen Quellen in einfacher Sprache stehen, auf dem Weg einer Meditation in die App „hinzufügen" statt „importieren" steht, die Bibliothek überall „Sammlung" heißt und sich am Ablauf
  nichts ändert. Dazu der Satz, dass sich das Bild der Anleitungen im Store mit dem nächsten Release ändert.
- **Glossar**, Abschnitt „Bibliothek": Die Zeile „Bibliothek" nennt als Beleg den App-Text „deine persönliche
  Bibliothek", den es nicht mehr gibt. Neu: Bibliothek ist der Fachbegriff in Code, Doku und Schlüsseln; in Texten für
  Nutzer heißt sie „Sammlung" (englisch „collection").
- **Nicht Teil:** Store-Texte (`ios/fastlane/metadata/*/description.txt`, `promotional_text.txt`, `keywords.txt`), die
  Website (`docs/support.html`, `docs/privacy.html`) und `docs/app-store/APP_STORE_METADATA.md` sagen „importieren"
  bzw. „import", zitieren aber keine Anleitung – siehe offene Frage. Konzeptpapiere unter `dev-docs/concepts/` und
  ältere Release-Notizen nennen die alten Titel als Stand ihrer Zeit und bleiben.

## Reihenfolge

1. **AK-4** – Katalogtests rot, dann `meditation_sources.json` und die Vorschau-Daten.
2. **AK-1, AK-2, AK-3, AK-6** – je Anleitung Test rot, dann beide Sprachen; Banner-Titel mit derselben Änderung.
3. **AK-5** – Wortverbot und Knopfbeschriftungen rot, dann die übrigen Texte aus Tabelle A und Tabelle B.
4. **AK-7, AK-8** – ganze Unit-Suite, `make check`, UI-Test der Bibliothek und Screenshot 13.
5. Glossar und CHANGELOG.

## Risiken

| Risiko | Mitigation |
|--------|------------|
| Längere Banner-Titel schieben das Podcast-Banner aus dem sichtbaren Bereich | Screenshot-Test 13 ausführen; Ergebnis am Bild prüfen |
| Die Extension-Tabelle ist im Test-Host nicht auffindbar | Das Paket liegt im gebauten App-Bundle unter `PlugIns/` mit `de.lproj` und `en.lproj`; scheitert der Zugriff, bricht der Test mit klarer Meldung ab, statt still nichts zu prüfen |
| `validate-localization.sh` meldet ungleiche Schlüssel oder Platzhalter | Die Platzhalter in `error.alreadyImported.withInfo` bleiben unverändert; `make check` bestätigt es |

## Offene Fragen

- [ ] **Store-Texte und Website** sagen weiter „importieren", „aus dem Browser" und „Bibliothek" bzw. „library". Eigenes Ticket.
