# Implementierungsplan: shared-152 (iOS)

Ticket: [shared-152](../shared/shared-152-einstieg-in-die-bibliothek.md)
Erstellt: 2027-01-01
Entwurf: https://claude.ai/artifact/K5AAm1ZvPtyATDhWBzTPMe, Reihe „Überarbeitung: Einstieg ohne Hürde" (deutsch) und „Englische Fassung"

Die Akzeptanzkriterien sind in der Reihenfolge des Tickets von AK-1 bis AK-22 nummeriert.

## Annahmen

- **Nur die mitgelieferte Meditation** heißt: genau ein Eintrag, dessen `fileName` einer der beiden Dateinamen ist, die `BundledMeditation` kennt (deutsch oder englisch). Titel und Lehrer zählen nicht. Wer dieselbe Datei selbst von UCLA holt, landet im selben Zustand; das ist gewollt, es ist dieselbe Aufnahme.
- **Seiten im Stapel der Bibliothek.** „Empfehlungen", „Aufnahmen hinzufügen", „Hilfe" und die Anleitungen werden wie im Entwurf geschoben: Zurück-Pfeil der Navigationsleiste, Titel über `screenTitleBar` wie auf den Unterseiten des Timers, Tab-Leiste sichtbar.
- **Kopf der Bibliothek je Zustand.** Leer und „nur die mitgelieferte": nur das „+". Eigene Sammlung: Suche, Filterzeile, Hilfe-Knopf und „+".
- **Tab-Wechsel:** Geschobene Seiten bleiben liegen, wie es iOS bei Tabs üblich ist; wer zurückkommt, steht auf derselben Seite. Nur der Player nicht: Der Tab-Wechsel beendet die Meditation, und wer zurückkommt, steht in der Bibliothek.
- **Reihenfolge der Knöpfe:** Hilfe links, „+" rechts (Entwurf). So sitzt das „+" in allen drei Zuständen an derselben Stelle.
- **Symbol des Hilfe-Knopfs:** `info.circle`, wie heute und wie im Entwurf (Kreis mit „i"). Vorgelesen als „Hilfe".
- **Symbole der Zeilen** (alle seit SF Symbols 1/2 vorhanden): `magnifyingglass` (Ich suche Meditationen), `folder` (Ich habe schon Aufnahmen, Aus deinen Dateien), `safari` (Von einer Webseite), `antenna.radiowaves.left.and.right` (Aus einem Podcast), `square.and.pencil` und `trash` (Hinweise, wie die Wischaktionen).
- **Leere Bibliothek:** „So wächst deine Sammlung" steht als erste Zeile in der Schrift des Einleitungssatzes (Entwurf), darunter die zwei Zeilen. Kein Einleitungssatz, kein Bild, kein großer Knopf.
- **Die mitgelieferte Meditation wird beim ersten Start nicht hervorgehoben.** Der Nutzer hat sie nicht hinzugefügt, sie ist die einzige Zeile, und der Satz darüber („Eine liegt schon für dich bereit.") zeigt auf sie. shared-151 verlangt außerdem, dass sie ohne Kennzeichnung erscheint.
- **Hervorhebung:** die Zeile ist mit `accentBubbleBackground` getönt (Entwurf) und mit `accentBannerBorder` umrandet, damit sie auch unten auf dem dunkleren Verlauf auffällt, 3,5 Sekunden ab dem Speichern, dann blendet die Tönung in 0,6 Sekunden aus. Keine Bewegung, kein Pulsieren, kein Ton; damit verträglich mit „Bewegung reduzieren".
- **Aktiver Filter bei der Ankunft:** Jedes erfolgreiche Hinzufügen setzt den Dauer-Filter zurück, ob die neue Meditation dazu passt oder nicht. Abbrechen der Maske lässt ihn stehen.
- **Ansage für VoiceOver:** „… hinzugefügt" mit dem Namen der Meditation, das Gegenstück zur Hervorhebung.
- **Ein Import nach dem anderen:** Solange eine gewählte Datei gelesen wird, eine Maske offen ist oder eine Meldung steht, wartet eine geteilte Datei und wird danach geöffnet. Eine weitere Datei aus der Dateiauswahl wird in dieser Zeit nicht angenommen; „Dateien öffnen" ist währenddessen gesperrt und die Anleitung zeigt die Ladeanzeige.
- **Größte Schriftstufen:** In den Zeilen der Wege rückt das Symbol über den Text, der Pfeil entfällt.
- **Etikett „Guter Anfang"** steht nur in der aufgeklappten Liste der eigenen Sprache. Da nur Melissa Gein es trägt, sehen englische Geräte keines, auch nicht unter „Also in German".
- **Englische Liste bleibt unverändert** (Reihenfolge, Beschreibungen, Adresse von UCLA Mindful). Der englische Entwurf weicht davon ab; das Ticket geht vor.
- **Texte der Anleitungen:** Webseite und Podcast bleiben wörtlich wie in shared-150. Die Datei-Anleitung bekommt die vier Texte aus dem Ticket.
- **„Webseite öffnen" / „Podcast öffnen"** öffnet die Quelle und legt die Bibliothek wieder nach oben (Entwurf). Im häufigsten Ablauf — Anleitung lesen, Quelle öffnen, dort teilen, zurück in die App — trifft die Meditation damit auf die Bibliothek ohne geschobene Seiten. Wer die Schritte nachlesen will, öffnet die Empfehlung erneut.
- **Ankunft einer Meditation bei geschobenen Seiten:** Die Seiten der Hilfe weichen der Bearbeiten-Maske. Nach „Hinzufügen" oder „Abbrechen" liegt die Bibliothek oben. Ein offener Player ebenso: Eine ankommende Datei beendet die laufende Meditation (wie bisher im Player festgelegt), nach der Maske liegt die Bibliothek oben.
- **„Dateien öffnen"** zeigt die Dateiauswahl über der Anleitung. Nach der Auswahl ersetzt die Maske die Anleitung; nach Abbruch liegt die Anleitung unverändert oben.
- **Screenshot 13** behält Namen und Rolle und zeigt „Empfehlungen", den Nachfolger von „Wo finde ich Meditationen?".

## Texte

Deutsch wörtlich aus dem Ticket. Englisch nach dem englischen Entwurf:

| Stelle | Deutsch | Englisch |
|--------|---------|----------|
| Einleitungssatz | Deine private Sammlung mit Meditationen von Lehrenden, die dir gefallen. Du bringst sie selbst mit. Ohne Abo, ohne Konto. Eine liegt schon für dich bereit. | Your private collection of meditations from teachers you like. You bring them yourself. No subscription, no account. One is already waiting for you. |
| Abschnitt | So wächst deine Sammlung | How your collection grows |
| Zeile 1 | Ich suche Meditationen · Empfehlungen für den Anfang | I'm looking for meditations · Recommendations to get started |
| Zeile 2 | Ich habe schon Aufnahmen · Auf dem Gerät, von einer Webseite, aus einem Podcast | I already have recordings · On your device, from a website, from a podcast |
| Empfehlungen | Empfehlungen · Gute Meditationen gibt es frei verfügbar auf Webseiten und in Podcasts. Ein paar Empfehlungen findest du unten. Tippe auf eine, dann zeigen wir dir kurz, wie es geht. | Recommendations · Good meditations are freely available on websites and in podcasts. You'll find a few recommendations below. Tap one and we'll show you briefly how it works. |
| Etikett | Guter Anfang | Good start (zurzeit nirgends sichtbar) |
| Knöpfe | Webseite öffnen · Podcast öffnen · Dateien öffnen | Open website · Open podcast · Open Files |
| Aufnahmen hinzufügen | Aufnahmen hinzufügen · Wo liegt deine Aufnahme? | Add recordings · Where is your recording? |
| Drei Wege | Aus deinen Dateien · Aufnahmen, die schon auf dem Gerät liegen / Von einer Webseite · Zum Beispiel von der Seite deines Kurses / Aus einem Podcast · Eine einzelne Folge hinzufügen | From your files · Recordings already on your device / From a website · For example from your course's page / From a podcast · Add a single episode |
| Datei-Anleitung | Einleitung und Schritt 2 wie bisher. Schritt 1: Dateien öffnen · Tippe unten auf „Dateien öffnen". Schritt 3: Fertig · Die Meditation wird hinzugefügt. Titel und Namen kannst du anpassen, wenn du willst. | Step 1: Open Files · Tap “Open Files” below. Step 3: Done · The meditation is added. You can adjust the title and name if you like. |
| Hilfe | Hilfe · In deiner Sammlung · So bearbeitest du eine Meditation · Nach links wischen, dann „Bearbeiten" · So löschst du eine Meditation · Nach links wischen, dann „Löschen" | Help · In your collection · How to edit a meditation · Swipe left, then “Edit” · How to delete a meditation · Swipe left, then “Delete” |
| Hinweis am „+" (VoiceOver) | Zeigt, woher du eine Aufnahme hinzufügen kannst | Shows where you can add a recording from |

Das „+" wird weiter als „Meditation hinzufügen" vorgelesen (`guided_meditations.add`).

## Betroffene Codestellen

Pfade relativ zu `ios/StillMoment/`.

| Datei | Layer | Aktion | Beschreibung |
|-------|-------|--------|--------------|
| `Domain/Models/BundledMeditation.swift` | Domain | Erweitern | Erkennt am Dateinamen, ob ein Eintrag eine der beiden mitgelieferten Aufnahmen ist |
| `Domain/Models/LibraryContentState.swift` | Domain | Neu | Die drei Zustände, berechnet aus der Liste der Meditationen; sagt, ob Einleitungssatz, welche Wege, Suche und Hilfe-Knopf erscheinen |
| `Domain/Models/LibraryPath.swift` | Domain | Neu | Die Wege „Ich suche Meditationen", „Ich habe schon Aufnahmen" und welche Hilfe-Seite ein Weg öffnet |
| `Domain/Models/ImportGuide.swift` | Domain | Neu | Die drei Anleitungen: Dateien, Webseite, Podcast |
| `Domain/Models/MeditationSource.swift` | Domain | Erweitern | Jede Quelle nennt ihre Anleitung und ob sie „Guter Anfang" ist |
| `Resources/MeditationSources/meditation_sources.json` | Ressource | Ändern | Deutsche Reihenfolge, Anleitung je Quelle, Etikett bei Melissa Gein, neuer Eintrag `ucla-mindful-de` |
| `Infrastructure/Services/MeditationSourceRepository.swift` | Infrastructure | Erweitern | Liest Anleitung und Etikett; eine Quelle ohne gültige Anleitung fällt wie bei ungültiger Adresse heraus |
| `Domain/Models/LibraryRoute.swift` | Domain | Neu | Was im Stapel der Bibliothek liegen kann: Player, Bearbeiten-Maske, Empfehlungen, Aufnahmen hinzufügen, Hilfe, Anleitung (mit oder ohne Quelle). Dazu die Regeln „Maske öffnen", „Maske schließen" und „Player schließen" als pure Funktionen über dem Stapel |
| `Application/ViewModels/GuidedMeditationsListViewModel.swift` | Application | Ändern | Hält den Stapel (`path`); `showingEditSheet` wird daraus abgeleitet; Zustand der Bibliothek; Hervorhebung; Suche und Filter fallen, wenn der Kopf verschwindet. `showingDocumentPicker`, `showingGuideSheet`, `openGuideSheet`, `closeGuideSheet` entfallen |
| `Presentation/Views/GuidedMeditations/GuidedMeditationsListView.swift` | Presentation | Ändern | Eine Liste für alle drei Zustände; Leerzustand mit Bild und Knopf entfällt; ein `navigationDestination(for: LibraryRoute.self)` für alle Seiten; Dateiauswahl, Quellen-Blatt und die eigene Pfad-Bindung entfallen |
| `Presentation/Views/GuidedMeditations/LibraryHeaderView.swift`, `LibraryActionPill.swift` | Presentation | Ändern | Kopf nur mit „+" oder vollständig; Hilfe links vom „+" |
| `Presentation/Views/GuidedMeditations/LibraryPathRow.swift` | Presentation | Neu | Zeile mit Symbol im Kreis, Titel, Untertitel, optional Pfeil; als Listenzeile und als Karte mit Trennlinien. Übernimmt die Gestalt von `ImportBannerCard` |
| `Presentation/Views/GuidedMeditations/RecommendationsView.swift` | Presentation | Neu (aus `ContentGuideSheet.swift`) | Titel, Einleitung, Quellen der eigenen Sprache, andere Sprachen zugeklappt; ohne die drei Kästen |
| `Presentation/Views/GuidedMeditations/AddRecordingsView.swift` | Presentation | Neu | Frage und drei Wege |
| `Presentation/Views/GuidedMeditations/LibraryHelpView.swift` | Presentation | Neu | Zwei Wege, zwei Hinweise |
| `Presentation/Views/GuidedMeditations/ImportGuideView.swift` | Presentation | Neu | Die eine Anleitungs-View: Text aus der Anleitung, Knopf und Adresse nur mit Quelle bzw. bei Dateien. Die Datei-Anleitung zeigt die Dateiauswahl (`DocumentPicker`) selbst |
| `Presentation/Views/GuidedMeditations/HowToImportBrowserView.swift`, `HowToImportFilesView.swift`, `HowToImportPodcastsView.swift`, `ContentGuideSheet.swift` | Presentation | Entfernen | Gehen in `ImportGuideView` und `RecommendationsView` auf |
| `Presentation/Views/GuidedMeditations/MeditationSourceCard.swift` | Presentation | Ändern | Zeile schiebt die Anleitung statt die Adresse zu öffnen; Etikett; Kennungen |
| `Application/ViewModels/GuidedMeditationsListViewModel+Navigation.swift`, `+Recommendations.swift`, `+Highlight.swift` | Application | Neu | Schritte im Stapel, Empfehlungen je Sprache, Hervorhebung |
| `Presentation/Views/GuidedMeditations/LibraryPage.swift` | Presentation | Neu | Die Seite zu jedem `LibraryRoute` |
| `Presentation/Views/GuidedMeditations/LibraryIntroSection.swift`, `LibraryPathsSection.swift` | Presentation | Neu | Einleitungssatz und Wege als Abschnitte der Liste |
| `Presentation/Views/GuidedMeditations/ImportGuide+Content.swift` | Presentation | Neu | Texte und Symbole der drei Anleitungen |
| `Presentation/Views/Shared/View+ScrollToHighlighted.swift` | Presentation | Neu | Rollt die Liste zur neuen Meditation |
| `Presentation/Views/Shared/CardRowBackground.swift` | Presentation | Erweitern | Tönung für die hervorgehobene Zeile |
| `Presentation/Views/GuidedMeditations/SearchResultsListView.swift` | Presentation | Erweitern | Dieselbe Tönung in der flachen Liste (aktiver Filter) |
| `Presentation/Views/GuidedMeditations/GuidedMeditationsListView.swift`, `LibrarySearchContentView.swift` | Presentation | Ändern | Der Player wird über den Stapel des ViewModels geöffnet |
| `StillMomentApp.swift` | App | Ändern | `NavigationStack` der Bibliothek bindet an `path` des ViewModels (`libraryPath` entfällt); gibt der Bibliothek den Wechsel zum Timer-Tab mit; trägt die Fehlermeldung der Bibliothek, damit sie auch über einer geschobenen Seite erscheint |
| `Resources/de.lproj/Localizable.strings`, `en.lproj/Localizable.strings` | Ressource | Ändern | Neue Texte, entfallende Schlüssel (siehe unten) |

**Entfallende Schlüssel** (in beiden Sprachen): `guided_meditations.empty.title`, `.empty.message`, `.empty.findSources`, `guided_meditations.import`, `accessibility.library.import.hint`, `guided_meditations.guide.title`, `.guide.intro`, `.guide.info`, `.guide.close`, `guided_meditations.guide.banner.*` (sechs). `accessibility.library.add.hint` bekommt den neuen Text. Die Schlüssel `guided_meditations.guide.howto.*` bleiben; die Datei-Anleitung ändert Schritt 1 und Schritt 3. `make check` prüft die Lokalisierung; ungenutzte Schlüssel zusätzlich per Suche nach jedem entfernten Namen belegen.

**Entfallende Kennungen:** `library.button.import.emptyState`, `library.button.findSources.emptyState`, `library.button.guide`, `library.guideSheet.*`.

**Neue Kennungen:** `library.button.add` (jeder Zustand), `library.button.help`, `library.intro`, `library.path.find` / `.own`, `library.help.path.find` / `.own`, `library.help.hint.edit` / `.delete`, `library.recommendations.row.<id>`, `library.recommendations.language.<code>`, `library.addRecordings.files` / `.website` / `.podcast`, `library.guide.<files|website|podcast>.title`, `library.guide.open`, `library.guide.address`, `library.guide.podcast.note`.

## API-Recherche

| API | Min. Version | Quelle | Hinweis |
|-----|--------------|--------|---------|
| `NavigationStack(path:root:)` mit Bindung an ein Array | iOS 16 | [Apple Docs](https://developer.apple.com/documentation/swiftui/navigationstack) | „Your code can observe this array to read the current stack state. It can also modify the array to change the views on the stack." Das Beispiel `showParks()` ersetzt den ganzen Stapel in einer Zuweisung; „Use a path to support deep links, state restoration, or other kinds of programmatic navigation." Geht der Nutzer zurück, entfernt der Stapel den Eintrag selbst |
| `View.navigationDestination(for:destination:)` | iOS 16 | [Apple Docs](https://developer.apple.com/documentation/swiftui/view/navigationdestination(for:destination:)) | Ein Ziel für `LibraryRoute`, außerhalb der Liste angebracht („Do not put a navigation destination modifier inside a lazy container") |
| `View.navigationDestination(isPresented:destination:)` | iOS 16 | [Apple Docs](https://developer.apple.com/documentation/swiftui/view/navigationdestination(ispresented:destination:)) | „In general, favor binding a path to a navigation stack for programmatic navigation." Wie der Schalter mit einem gebundenen Pfad zusammenspielt, sagt die Doku nicht; die Maske zieht deshalb in den Pfad |
| `View.sheet(isPresented:onDismiss:content:)` | iOS 13 | [Apple Docs](https://developer.apple.com/documentation/swiftui/view/sheet(ispresented:ondismiss:content:)) | Dateiauswahl, an der sichtbaren Anleitung befestigt |
| `ScrollViewProxy.scrollTo(_:anchor:)` | iOS 14 | [Apple Docs](https://developer.apple.com/documentation/swiftui/scrollviewproxy/scrollto(_:anchor:)) | Die Doku nennt `List` nicht. Rollt die Liste nicht, bleibt die Hervorhebung außerhalb des Bilds; das ist harmlos |
| `View.listRowBackground(_:)` | iOS 13 | [Apple Docs](https://developer.apple.com/documentation/swiftui/view/listrowbackground(_:)) | Trägt schon den Kartenhintergrund der Zeilen |
| `EnvironmentValues.accessibilityReduceMotion` | iOS 13 | [Apple Docs](https://developer.apple.com/documentation/swiftui/environmentvalues/accessibilityreducemotion) | „UI should avoid large animations". Die Hervorhebung bewegt nichts und braucht die Abfrage nicht |
| `UIApplication.open(_:)` | iOS 10 | wie heute in `ContentGuideSheet` | Öffnet Webseite bzw. die App Podcasts |

Keine API jenseits von iOS 16, keine `#available`-Zweige.

## Design-Entscheidungen

### 1. Der Zustand ist eine Funktion des Inhalts

`LibraryContentState` hat drei Fälle (leer, nur die mitgelieferte, eigene Sammlung) und wird aus `[GuidedMeditation]` berechnet. Er beantwortet alles, was die View wissen muss: Einleitungssatz ja/nein, welche Wege in welcher Reihenfolge, ob der Kopf Suche und Hilfe-Knopf trägt. Das ViewModel reicht ihn nur durch (`contentState`), die View fragt keine Anzahl und keinen Dateinamen ab. Nichts wird gespeichert; der Merker aus shared-151 („einmal entschieden") bleibt davon unberührt und wird nicht gelesen.

Die Erkennung der Aufnahme sitzt in `BundledMeditation`, weil nur dieser Typ die beiden Dateinamen kennt.

### 2. Ein Stapel, eine Quelle der Wahrheit

**Heute:** `StillMomentApp` hält `libraryPath` (`NavigationPath`) und reicht ihn als Bindung in die Bibliothek. Der Player liegt als `GuidedMeditation` im Pfad, die Bearbeiten-Maske hängt über `navigationDestination(isPresented:)` am Schalter `showingEditSheet`, Dateiauswahl und Quellen sind Blätter. Ein Tab-Wechsel räumt Suche und Filter ab und lässt den Stapel liegen.

**Trade-off:** Kämen die neuen Seiten nur als weitere Werte in den Pfad, müsste bei der Ankunft einer Meditation der Pfad geleert und im selben Zug der Schalter der Maske gesetzt werden. Wie `NavigationStack` einen Pfadwechsel und ein `isPresented`-Ziel zugleich verarbeitet, ist nicht dokumentiert und auf iOS 16 nicht prüfbar. Dokumentiert ist, dass der Stapel einem gebundenen Array folgt, auch wenn es in einer Zuweisung ganz ersetzt wird.

**Entscheidung:** Das ViewModel hält `path: [LibraryRoute]`; `NavigationStack` bindet daran. Alles, was in der Bibliothek geschoben wird, ist ein `LibraryRoute`, auch Player und Bearbeiten-Maske. Jeder Übergang ist genau eine Zuweisung an `path`:

| Auslöser | Stapel danach |
|----------|---------------|
| Weg „Ich suche Meditationen" (Bibliothek oder „Hilfe") | + Empfehlungen |
| Weg „Ich habe schon Aufnahmen" (Bibliothek oder „Hilfe"), „+" | + Aufnahmen hinzufügen |
| Hilfe-Knopf | + Hilfe |
| Tipp auf eine Empfehlung | + Anleitung der Quelle, mit Quelle |
| Tipp auf einen der drei Wege in „Aufnahmen hinzufügen" | + Anleitung, ohne Quelle |
| „Webseite öffnen" / „Podcast öffnen" | leer |
| Meditation kommt an (`beginImport`), Bearbeiten aus der Liste | nur die Maske |
| Datei kommt an und wird abgelehnt (schon da, nicht lesbar) | ohne Player |
| „Hinzufügen", „Abbrechen" in der Maske | ohne Maske |
| Zurück zur Bibliothek, nachdem ein Tab-Wechsel den Player beendet hat | ohne Player |
| Play in der Liste oder in den Suchtreffern | + Player |

Die Regeln mit Inhalt sind pure Funktionen in `LibraryRoute` und dort getestet.

**Player und ankommende Datei:** Der Player schließt sich nicht mehr selbst (`dismiss()`), wenn eine Datei ankommt; die Maske nimmt seinen Platz in derselben Zuweisung ein. Zwei Schritte kurz nacheinander verliert der Stapel: mit `dismiss()` verschwindet die Maske samt Datei, mit „leeren, dann Maske" bleibt auf iOS 26 eine leere Seite stehen. Wird die Datei abgelehnt, nimmt `StillMomentApp` den Player ohne Animation vom Stapel, weil im selben Moment die Meldung erscheint; konnte die Datei gar nicht übernommen werden, läuft die Meditation weiter und der Player bleibt (`InboxResult.audioImportFailed`, `endedMeditation`).

Der Player verlässt den Stapel über `closePlayer()` statt über `dismiss()`, das die gerade oberste Seite schlösse, auch eine eben geöffnete Maske.

**Wann die Maske einer ankommenden Datei aufgeht:** sofort. Die Bibliothek kommt nach vorn, und die Maske ersetzt alles, was über ihr liegt, auch den Player. Drei Ausnahmen:

1. Ein Import ist noch offen (`hasOpenImport`): Die Datei wartet, bis er endet. Er endet erst, wenn seine Maske ganz verschwunden ist (`isEditorOnScreen`); eine Maske, die währenddessen aufginge, ginge verloren. Ihr Inhalt (`meditationToEdit`) bleibt deshalb nach „Abbrechen" wie nach „Speichern" stehen: Eine leere Maske gilt auf iOS 17 zu früh als verschwunden.
2. Die Bibliothek ist noch nicht geladen oder wird migriert: Die Maske schlägt Lehrende aus den vorhandenen Meditationen vor (ios-060). Beides zusammen sagt `canOpenArrivingFile`.
3. Ein geteilter Link wird erst heruntergeladen.

Ein Tab-Wechsel lässt den Stapel in Ruhe. Nähme er den Player im verdeckten Tab heraus, bliebe die nächste Maske auf iOS 17 schwarz. Der beendete Player verlässt den Stapel selbst, sobald er wieder erscheint.

`showingEditSheet` bleibt als Name erhalten und wird aus dem Stapel abgeleitet (lesen: liegt die Maske im Stapel; schreiben: Maske anfügen bzw. entfernen). Der Aufräumer beim Schließen der Maske in der View und die bestehenden Tests arbeiten damit unverändert. `InboxHandler` und `StillMomentApp` fragen `hasOpenImport`, das auch eine Datei aus der Dateiauswahl und eine stehende Meldung kennt.

**Dateiauswahl:** Das „+" öffnet sie nicht mehr direkt, ihr einziger Einstieg ist „Dateien öffnen". Das Blatt hängt deshalb an der Datei-Anleitung, der sichtbaren Seite, und nicht an der verdeckten Wurzel des Stapels. Die gewählte Datei geht an `importMeditation(from:)`; dessen `beginImport` ersetzt die Anleitung durch die Maske. Bei Abbruch ändert sich nichts.

**Meldungen:** Die Fehlermeldung der Bibliothek (`LibraryError`) wandert von der Wurzelseite an die Wurzel der App in `StillMomentApp`, neben die Meldungen des Teilens. Sonst bliebe ein Fehler beim Lesen einer gewählten Datei unter der Anleitung verborgen. Nach einem gescheiterten Speichern erscheint sie, sobald die Maske verschwunden ist (`shownErrorMessage`): Früher gezeigt, hielte sie die Maske auf iOS 26 fest. Das Neuladen der Bibliothek löscht nur die eigene Meldung.

### 3. Eine Anleitung, eine View

`ImportGuide` (Dateien, Webseite, Podcast) ist der Fachbegriff. Die Texte und Symbole einer Anleitung stehen an einer Stelle in der Presentation (Erweiterung von `ImportGuide`); `ImportGuideView` bekommt die Anleitung und optional die Quelle:

- Webseite oder Podcast **mit** Quelle: Knopf „Webseite öffnen" bzw. „Podcast öffnen", darunter die Adresse (`host`).
- Webseite oder Podcast **ohne** Quelle: weder Knopf noch Adresse.
- Dateien: Knopf „Dateien öffnen".

Der Hinweis „Du kannst nur einzelne Folgen hinzufügen …" gehört zur Podcast-Anleitung und erscheint deshalb in beiden Fällen.

Welche Anleitung zu einer Quelle gehört, steht als Feld `guide` in `meditation_sources.json` (`"website"` oder `"podcast"`) und damit in `MeditationSource`. Die View leitet nichts aus der Adresse ab.

### 4. Quellen bleiben unterscheidbar

Kennung ist die `id`, eindeutig über alle Sprachen: `ucla-mindful` (englisch, unverändert) und `ucla-mindful-de` (deutsch, neu). Testkennung und Listenidentität hängen an der `id`; der vorgelesene Text enthält die Beschreibung und unterscheidet die beiden Einträge damit auch für VoiceOver.

### 5. Hervorhebung gehört dem ViewModel

Alle drei Wege (Dateiauswahl, Teilen aus dem Browser, Teilen aus Apple Podcasts) enden in `beginImport` und werden in `saveImportedMeditation` gespeichert. Dort setzt das ViewModel `arrival` (Kennung für die Hervorhebung, Name für die Ansage) und nimmt es nach Ablauf der Dauer selbst zurück. Die Dauer ist ein Parameter des Initializers, damit Tests nicht warten. Die Zeit läuft im ViewModel und nicht an `onAppear` oder `.task` der View, deren Reihenfolge beim Zurückkehren aus der Maske nicht zugesichert ist.

Die Hervorhebung endet außerdem, wenn die Meditation gelöscht wird oder eine weitere gespeichert ist; eine wartende Datei, deren Maske aufgeht, beendet sie nicht. Die View tönt die Zeile und rollt sie ohne Animation ins Bild. Weil die Ankunft die Seiten der Hilfe aus dem Stapel nimmt, liegt nach dem Speichern die Bibliothek oben.

### 6. Kein Kopf ohne Ausweg

Wechselt die Bibliothek durch Löschen in einen Zustand ohne Suche (leer oder nur die mitgelieferte), räumt das ViewModel Suchtext und Filter ab. Sonst könnte ein gesetzter Filter die letzte Meditation verstecken, ohne dass man ihn noch erreicht.

## Refactorings

1. **Drei Anleitungs-Views zu einer.** Die drei Dateien unterscheiden sich nur in Schlüsseln, Symbolen und dem Podcast-Hinweis. Ohne die Zusammenlegung gäbe es mit und ohne Knopf sechs Ausprägungen.
   - Risiko: gering. `LibraryHelpWordingTests` sichern die Texte, die UI-Tests die Wege.
2. **Stapel der Bibliothek ins ViewModel, Player und Maske als `LibraryRoute`.** Nötig, damit alle Seiten über denselben Zustand laufen und eine ankommende Meditation den Stapel in einem Schritt umstellt. Das Verhalten von Player und Maske bleibt gleich (Vollbild, Zurück-Knopf verborgen, Zurück-Wischen in der Maske gesperrt, Verwerfen-Abfrage).
   - Risiko: mittel. Die Tests um `showingEditSheet` (`GuidedMeditationsListViewModelTests`, `…+ImportFlow`) bleiben gültig und sichern den Umbau; Gesten und Übergänge von Hand auf dem Simulator mit iOS 17.5 prüfen. Eigene Etappe mit grünem Stand, bevor neue Seiten dazukommen.
3. **Leerzustand in die Liste.** `emptyStateView` und `waveformGlyph` entfallen; die Liste zeigt alle drei Zustände.
   - Risiko: gering.

## Fachliche Szenarien

### AK-1 bis AK-5: Drei Zustände

- Gegeben: die Bibliothek enthält nur die deutsche mitgelieferte Aufnahme
  Wenn: die Bibliothek erscheint
  Dann: über der Meditation steht der Einleitungssatz, darunter „So wächst deine Sammlung" mit den zwei Wegen in der Reihenfolge des Tickets; Suche, Filter und Hilfe-Knopf fehlen, das „+" ist da
- Gegeben: wie oben, aber die englische Aufnahme, oder Titel und Lehrer wurden geändert
  Dann: derselbe Zustand
- Gegeben: die Bibliothek ist leer
  Dann: „So wächst deine Sammlung" mit „Ich suche Meditationen" und „Ich habe schon Aufnahmen"; kein Einleitungssatz
- Gegeben: genau eine eigene Meditation, oder die mitgelieferte und eine weitere
  Dann: die gewohnte Liste mit Suche, Filter, Hilfe-Knopf und „+", ohne Satz und ohne Wege
- Gegeben: die mitgelieferte und zwei eigene Meditationen
  Wenn: die beiden eigenen gelöscht werden
  Dann: Satz und Wege stehen wieder da
- Gegeben: wie oben, ein Dauer-Filter oder Suchtext ist gesetzt
  Wenn: die letzte eigene Meditation gelöscht wird
  Dann: Filter und Suchtext sind abgeräumt, die mitgelieferte Meditation ist sichtbar

Tests: `LibraryContentStateTests`, `BundledMeditationTests` (Domain); `GuidedMeditationsListViewModelTests` (Zustand nach Löschen, Abräumen); `BundledMeditationUITests` (erster Start zeigt Satz und zwei Wege), `LibraryFlowUITests` (leere Bibliothek zeigt zwei Wege).

### AK-6 bis AK-10: Ich suche Meditationen

- Gegeben: ein deutsches Gerät
  Wenn: „Ich suche Meditationen" getippt wird
  Dann: „Empfehlungen" mit der Einleitung aus dem Ticket; darunter Melissa Gein (mit „Guter Anfang"), Kirsten Tofahrn, Christine Brähler, Jörg Mangold, UCLA Mindful; „Auch auf Englisch" ist zugeklappt
- Gegeben: die Quellenliste
  Dann: der deutsche Eintrag UCLA Mindful hat Angebot „UCLA Health", die Beschreibung und die Adresse aus dem Ticket; der englische Eintrag ist unverändert; keine `id` kommt zweimal vor; jede Quelle hat eine Anleitung
- Gegeben: ein englisches Gerät
  Dann: keine Quelle trägt ein Etikett, auch nicht nach dem Aufklappen von „Also in German"
- Gegeben: „Empfehlungen"
  Wenn: Melissa Gein getippt wird
  Dann: die Podcast-Anleitung mit „Podcast öffnen" und „podcasts.apple.com"
- Wenn: Kirsten Tofahrn getippt wird
  Dann: die Webseiten-Anleitung mit „Webseite öffnen" und „zentrum-fuer-achtsamkeit.koeln"
- Wenn: der Knopf getippt wird
  Dann: die Adresse der Quelle wird außerhalb der App geöffnet; in der App liegt die Bibliothek oben
- Gegeben: „Empfehlungen" oder eine Anleitung liegt oben
  Wenn: zurück getippt wird
  Dann: die Seite davor erscheint, zuletzt die Bibliothek
- Gegeben: eine Anleitung liegt oben
  Wenn: zum Timer-Tab und zurück gewechselt wird
  Dann: dieselbe Anleitung liegt oben

Tests: `MeditationSourceRepositoryTests` (ausgelieferte Datei: Reihenfolge, UCLA-Einträge, eindeutige Kennungen, Anleitung je Quelle, Etikett), `MeditationSourceCatalogTests`, `LibraryRouteTests` (wohin jeder Weg führt), `GuidedMeditationsListViewModelTests` (Stapel nach jedem Auslöser), `LibraryHelpWordingTests` (Einleitung), `LibraryFlowUITests` (Weg bis zum Knopf, Zurück, Tab-Wechsel, zugeklappte andere Sprache; läuft englisch, also mit Tara Brach und „Open website"). Dass Safari bzw. Podcasts aufgeht: von Hand.

### AK-11 bis AK-15: Ich habe schon Aufnahmen

- Wenn: „Ich habe schon Aufnahmen" getippt wird
  Dann: „Aufnahmen hinzufügen" mit der Frage und den drei Wegen in der Reihenfolge Dateien, Webseite, Podcast
- Wenn: „Von einer Webseite" bzw. „Aus einem Podcast" getippt wird
  Dann: derselbe Titel, dieselbe Einleitung, dieselben Schritte wie aus den Empfehlungen, ohne Knopf und ohne Adresse; die Podcast-Anleitung nennt den Hinweis zu einzelnen Folgen
- Wenn: „Aus deinen Dateien" getippt wird
  Dann: Einleitung und drei Schritte aus dem Ticket, darunter „Dateien öffnen"; Schritt 1 zitiert den Knopf wörtlich
- Wenn: „Dateien öffnen" getippt wird
  Dann: die Dateiauswahl liegt über der Anleitung
- Wenn: die Auswahl abgebrochen wird
  Dann: die Datei-Anleitung liegt oben
- Wenn: eine Datei gewählt wird
  Dann: die Bearbeiten-Maske liegt oben, darunter die Bibliothek
- Wenn: die gewählte Datei nicht lesbar ist
  Dann: die Fehlermeldung erscheint über der Anleitung
- Gegeben: jeder der drei Zustände
  Wenn: „+" getippt wird
  Dann: „Aufnahmen hinzufügen" erscheint

Tests: `GuidedMeditationsListViewModelTests` („+" und Weg schieben „Aufnahmen hinzufügen"; eine gewählte Datei ersetzt die Anleitung durch die Maske; ein Lesefehler lässt den Stapel stehen), `LibraryHelpWordingTests` (Texte der Datei-Anleitung, Zitat des Knopfs, Hinweis), `LibraryFlowUITests` (leer: „+" und die drei Wege, mit und ohne Knopf), `BundledMeditationUITests` („+" im Zustand „nur die mitgelieferte"), `ScreenshotTests` (gefüllt).

### AK-16 bis AK-18: Hilfe

- Gegeben: eine eigene Sammlung
  Wenn: der Hilfe-Knopf getippt wird
  Dann: „Hilfe" mit „So wächst deine Sammlung" (zwei Wege) und „In deiner Sammlung" (zwei Hinweise)
- Wenn: dort ein Weg getippt wird
  Dann: dieselbe Seite wie aus der leeren Bibliothek
- Gegeben: die Hinweise
  Dann: sie zitieren die Beschriftungen der Wischaktionen „Bearbeiten" und „Löschen" wörtlich und sind nicht tippbar

Tests: `LibraryContentStateTests` (Hilfe-Knopf nur in der eigenen Sammlung), `LibraryHelpWordingTests` (Zitate), `ScreenshotTests` (Hilfe-Knopf → Hilfe → Empfehlungen), `LibraryFlowUITests` (Hilfe und „+" der gefüllten Bibliothek).

### AK-19: Hervorhebung

- Gegeben: eine Datei aus der Dateiauswahl
  Wenn: die Maske mit „Hinzufügen" bestätigt wird
  Dann: genau diese Meditation ist hervorgehoben
- Gegeben: eine aus dem Browser oder aus Apple Podcasts geteilte Aufnahme
  Wenn: bestätigt wird
  Dann: ebenso
- Wenn: die Dauer abgelaufen ist
  Dann: keine Meditation ist hervorgehoben
- Gegeben: eine hervorgehobene Meditation
  Wenn: eine zweite hinzugefügt wird
  Dann: nur die zweite ist hervorgehoben
- Gegeben: ein Dauer-Filter ist gesetzt
  Wenn: eine Meditation hinzugefügt wird
  Dann: der Filter ist aufgehoben, die neue Meditation ist sichtbar und hervorgehoben; nach „Abbrechen" steht er noch
- Wenn: die Maske abgebrochen wird, das Speichern scheitert oder eine vorhandene Meditation bearbeitet wird
  Dann: keine Hervorhebung
- Gegeben: der erste Start
  Dann: die mitgelieferte Meditation ist nicht hervorgehoben

Tests: `GuidedMeditationsListViewModelTests+ImportFlow` (Dateiauswahl über `importMeditation`, Teilen über `beginImport`; Ablauf; Abbruch; Fehler; Bearbeiten). Dass beide Teilen-Wege in `beginImport` münden, belegen die bestehenden `FileOpenHandlerImportFlowTests`. `BundledMeditationUITests` belegt den ersten Start. Aussehen und Ausblenden: von Hand.

### AK-20 bis AK-21: Erhalt

- Gegeben: „Hilfe", „Empfehlungen" und eine Anleitung liegen im Stapel
  Wenn: eine geteilte Meditation ankommt
  Dann: die Maske liegt oben, darunter die Bibliothek; nach „Hinzufügen" ist die Meditation in der Liste hervorgehoben, nach „Abbrechen" liegt die Bibliothek oben
- Gegeben: der Player ist offen
  Wenn: eine geteilte Meditation ankommt
  Dann: die Meditation endet, die Maske liegt oben; nach dem Schließen liegt die Bibliothek oben
- Gegeben: der Player ist offen
  Wenn: eine geteilte Aufnahme ankommt, die schon in der Sammlung ist
  Dann: die Meldung erscheint, darunter liegt die Bibliothek

Neue Tests in `LibraryRouteTests` und `GuidedMeditationsListViewModelTests+ImportFlow`. Unverändert grün bleiben müssen:

- Teilen: `FileOpenHandlerTests`, `FileOpenHandlerImportFlowTests`, `ShareInboxTests`, `ShareOutcomeTests`, `ApplePodcastsLinkTests`, `ApplePodcastsEpisodeResolverTests`, `AudioDownloadService*Tests`, `GuidedMeditationsListViewModelTests+ImportFlow`
- Suche, Suchverlauf, Filter: `LibrarySearchViewModelTests`, `LibrarySpokenTextSearchViewModelTests`, `LibraryDurationFilterViewModelTests`, `LibrarySearchEngine*Tests`, `SearchHistoryTests`, `UserDefaultsSearchHistoryStoreTests`, `DurationFilterTests`, Screenshot 12

### AK-22: Vorgelesen mit sichtbarem Text

- Jede Zeile eines Wegs wird als „Titel, Untertitel" mit dem Merkmal Taste vorgelesen; die Hinweise ebenso, ohne Merkmal Taste
- Knöpfe „Webseite öffnen", „Podcast öffnen", „Dateien öffnen" tragen ihren sichtbaren Text; die ersten beiden den Hinweis „Öffnet außerhalb der App"
- Eine Empfehlung wird als Name, Etikett (wenn vorhanden), Angebot, Beschreibung, Adresse vorgelesen
- Einleitungssatz und Abschnittstitel sind lesbarer Text; „So wächst deine Sammlung", „In deiner Sammlung" und die Seitentitel sind Überschriften
- Der Hilfe-Knopf heißt „Hilfe", das „+" „Meditation hinzufügen"

Tests: UI-Tests vergleichen `label` der neuen Elemente mit dem sichtbaren Text (englisch). Reihenfolge und Klang mit VoiceOver: von Hand.

## Manueller Test

Auf dem Simulator mit iOS 17.5 und auf dem Gerät, hell und dunkel:

- „Webseite öffnen" öffnet Safari, „Podcast öffnen" die App Podcasts
- Anleitung → „Webseite öffnen" → in Safari teilen → zurück: die Maske erscheint, nach „Hinzufügen" ist die Zeile getönt und im Bild. Dasselbe mit Apple Podcasts
- Aus „Aufnahmen hinzufügen" → „Von einer Webseite" heraus die App verlassen, teilen, zurück: die Maske ersetzt die Seiten ohne Flackern, danach liegt die Bibliothek oben
- „Dateien öffnen": Auswahl, Abbruch, unlesbare Datei
- Player und Bearbeiten-Maske wie bisher: Vollbild, kein Zurück-Wischen in der Maske, Verwerfen-Abfrage; eine zweite geteilte Meditation wartet, bis die Maske zu ist
- Zurück-Pfeil, Zurück-Wischen und Tab-Wechsel auf jeder neuen Seite; Navigationsleiste in der Bibliothek weiter verborgen, auf den Seiten sichtbar
- Hervorhebung: ruhig, blendet aus; mit „Bewegung reduzieren" unverändert ruhig
- VoiceOver durch alle neuen Seiten; größte Schriftstufe: Zeilen umbrechen, nichts ist abgeschnitten
- Alles löschen bis auf die mitgelieferte Meditation, dann auch sie

iOS 16 ist nicht prüfbar. Dokumentiert ist, dass der Stapel dem gebundenen Array folgt, auch wenn es ganz ersetzt wird. Ungeprüft bleibt dort, wie der Übergang aussieht, wenn mehrere Seiten auf einmal der Maske weichen, ob die Navigationsleiste beim Wechsel zwischen Bibliothek und Seite sauber ein- und ausblendet und ob die Liste zur neuen Zeile rollt.

## Bestehende Tests

| Test | Änderung |
|------|----------|
| `ContentGuideViewModelTests` | Wird zu Tests der Empfehlungen im ViewModel: Reihenfolge der Sprachen und Sprachnamen bleiben, Öffnen läuft über den Stapel |
| `GuidedMeditationsListViewModelTests`, `…+ImportFlow` | Die beiden Stellen zu `showingDocumentPicker` entfallen; alles um `showingEditSheet` bleibt unverändert gültig |
| `LibraryHelpWordingTests` | Datei-Anleitung nach Ticket; „letzter Schritt nennt den Bestätigen-Knopf" gilt für Webseite und Podcast; Test der Kästen entfällt; Test des Knopfs der leeren Bibliothek und des Leertexts werden zu Tests des Einleitungssatzes und der Wege; neu: Zitate „Dateien öffnen", „Bearbeiten", „Löschen" |
| `MeditationSourceRepositoryTests`, `MeditationSourceCatalogTests`, `MockMeditationSourceRepository`, Previews | Neue Felder der Quelle |
| `ThemeColorsTests` | Ohne `accentBannerBackground`: Das Token hatte nur die entfallenen Kästen als Nutzer und entfällt auf iOS; `accentBannerBorder` nutzen weiter die Filter-Chips |
| `LibraryFlowUITests` | Hilfsfunktionen warten auf `library.button.add`; „Kopf fehlt im Leerzustand" wird zu „leer: nur das „+", keine Suche, kein Hilfe-Knopf"; die vier Tests der Kästen und der Test der anderen Sprache laufen über die neuen Seiten und Kennungen, zurück über den Zurück-Knopf der Navigationsleiste |
| `BundledMeditationUITests` | „ohne Kennzeichnung" prüft die Zeile der Meditation statt aller Zellen; der Leerstart prüft die zwei Wege |
| `ScreenshotTests` | Hilfsfunktionen ohne `import.emptyState`; Screenshot 13 über Hilfe-Knopf → „Ich suche Meditationen"; Screenshot 16 wartet auf `library.path.find` |

`make test-ui` nach der letzten Etappe.

## Screenshots, Website, Store

- `13_ImportGuide` zeigt „Empfehlungen", `16_EmptyLibrary` die neue leere Bibliothek. Beide Bilder ändern sich mit dem nächsten Screenshot-Lauf.
- `dev-docs/reference/design-system/screens/import-guide.png` und `empty-library.png` neu erzeugen; dazu ein Bild des Zustands „nur die mitgelieferte" (`library-start.png`) und die Zahl der Bilder in `dev-docs/reference/design-system/README.md` anpassen.
- `docs/images/screenshots/import-guide*.png` (Website, über `ios/scripts/process-screenshots.sh`) und die Store-Bilder mit Bibliothek oder Anleitung ändern sich mit dem nächsten Release. Website-Texte, Alt-Text „Where to find meditations" und Store-Texte gehören zu shared-153.

## Reihenfolge der Akzeptanzkriterien

Fünf Etappen, jede endet mit grünem `make check` und `make test-unit-agent`:

1. **Modell** — `BundledMeditation`-Erkennung, `LibraryContentState`, `LibraryPath`, `ImportGuide`, Quelle mit Anleitung und Etikett, Quellenliste (AK-5, AK-7, AK-8, Grundlage für AK-1 bis AK-4). Die Oberfläche bleibt unverändert.
2. **Stapel** — `LibraryRoute`, `path` im ViewModel, Player und Maske als Einträge, `showingEditSheet` abgeleitet. Kein sichtbarer Unterschied; `make test-ui` und Handprüfung von Player und Maske (sichert AK-20).
3. **Seiten** — Empfehlungen, Aufnahmen hinzufügen, Hilfe, die eine Anleitungs-View mit Dateiauswahl, Datei-Anleitung, Kopf mit Hilfe-Knopf und „+", Ankunft bei geschobenen Seiten, Fehlermeldung am Stapel (AK-6, AK-9 bis AK-18, AK-20). Der Leerzustand mit Bild bleibt in dieser Etappe stehen, seine beiden Knöpfe schieben bereits die neuen Seiten. Blätter, alte Views und Kästen entfallen.
4. **Bibliothek** — Liste für alle drei Zustände, Einleitungssatz, Wege, Kopf je Zustand, Abräumen von Suche und Filter; Leerzustand und seine Schlüssel entfallen (AK-1 bis AK-4, AK-15 in jedem Zustand, AK-21).
5. **Ankunft und Abschluss** — Hervorhebung (AK-19), Vorlesen (AK-22), UI- und Screenshot-Tests, Doku.

## Dokumentation

- `CHANGELOG.md`, „Changed (iOS)": ein Eintrag aus Nutzersicht (Einstieg in die Sammlung, zwei Wege, Hilfe-Knopf, neue Meditation kurz hervorgehoben).
- `dev-docs/reference/glossary.md`: neu „Zustand der Bibliothek (`LibraryContentState`)", „Weg (`LibraryPath`)", „Anleitung (`ImportGuide`)", „Seite der Bibliothek (`LibraryRoute`)", „Empfehlungen"; „Quellenliste" verweist auf „Empfehlungen" statt „Wo finde ich Meditationen?"; „Mitgelieferte Meditation" nennt die Erkennung am Dateinamen.
- `dev-docs/reference/design-system/still-moment-design.md` und `README.md`: Abschnitte zu leerer Bibliothek und Anleitung auf den geltenden Stand.
- `dev-docs/architecture/overview.md`: die Navigation der Bibliothek (Stapel im ViewModel, `LibraryRoute`), soweit dort Navigation beschrieben ist.
- `ios/CLAUDE.md`, Root-`CLAUDE.md`, `README.md`: keine Änderung.

## Risiken

| Risiko | Mitigation |
|--------|------------|
| Umzug von Player und Maske in den Pfad ändert ein Detail ihres Verhaltens | Eigene Etappe ohne neue Funktion; bestehende Tests um `showingEditSheet`; Handprüfung auf 17.5 |
| Mehrere Seiten weichen auf iOS 16 der Maske mit unruhigem Übergang | Eine einzige Zuweisung an den Pfad, wie die Doku es zeigt; der häufigste Ablauf (Quelle über den Knopf geöffnet) trifft auf die Bibliothek ohne Seiten. Nicht prüfbar |
| Navigationsleiste: in der Bibliothek verborgen, auf den Seiten sichtbar | Muster der Timer-Unterseiten (`screenTitleBar`); von Hand prüfen |
| Liste rollt nicht zur neuen Zeile | Harmlos: die Zeile ist getönt, nur eventuell außerhalb des Bilds |
| Tönung blendet im Listenhintergrund nicht weich aus | Dann wechselt sie hart; kein Fehlverhalten. Von Hand prüfen |
| UI-Tests der eigenen Sammlung brauchen eine gefüllte Bibliothek | Nur das Screenshots-Target hat eine; Hilfe-Knopf dort prüfen, den Rest über Domain- und ViewModel-Tests |
| Viele Tests hängen an `library.button.import.emptyState` | In Etappe 4 in einem Zug umstellen, `make test-ui` danach |
