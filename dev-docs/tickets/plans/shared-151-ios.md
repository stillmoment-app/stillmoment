# Implementierungsplan: shared-151 (iOS)

Ticket: shared-151 (Mitgelieferte Meditation in der Bibliothek)
Erstellt: 2027-01-01

Die App legt beim Start einmalig eine Atem-Meditation von UCLA Mindful in die Bibliothek, über denselben Weg wie ein
Import. Danach ist sie ein gewöhnlicher Eintrag; das Modell `GuidedMeditation` bekommt kein neues Feld.

AK-Nummern (Reihenfolge wie im Ticket):

| Nr. | Kurzform |
|-----|----------|
| AK-1 | Neuinstallation: genau eine Meditation, Lehrer „UCLA Mindful" |
| AK-2 | Deutsch → „Atem-Meditation", sonst „Breathing Meditation" |
| AK-3 | Spielt ohne Internet |
| AK-4 | Kein Etikett, keine Kennzeichnung |
| AK-5 | Bearbeiten und Löschen wie jede andere |
| AK-6 | Gelöscht bleibt gelöscht (Neustart, Update) |
| AK-7 | Update mit leerer Bibliothek: einmalig anlegen |
| AK-8 | Update mit vorhandenen Meditationen: nichts anlegen |
| AK-9 | Späterer Sprachwechsel tauscht nichts aus |
| AK-10 | Nachweis in den Einstellungen |
| AK-11 | Gongs, Vorbereitungszeit, Sperrbildschirm wie bei jeder anderen |

## Annahmen

- **Nur iOS.** Android bleibt im Ticket `todo`.
- **Sprache:** Maßgeblich ist die Sprache, in der die App ihre Texte zeigt (`Bundle.main.preferredLocalizations.first`,
  derselbe Wert wie für `TranscriptLanguage` in `AppDependencies`). Beginnt sie mit `de` → deutsche Aufnahme, sonst die
  englische. Die Wahl fällt einmal beim Anlegen.
- **Einmalig heißt: Die Entscheidung fällt genau einmal je Installation.** Auch wer beim Update schon Meditationen
  hat, gilt danach als entschieden: Leert er später seine Bibliothek, erscheint nichts.
- **Neuinstallation nach Löschen der App** ist eine Neuinstallation: iOS entfernt Einstellungen und Dateien, die
  Meditation liegt wieder da. Ein Backup oder Gerätewechsel überträgt Bibliothek und Merker gemeinsam.
- **Werte des Eintrags:** Titel und Lehrer wie in AK-1/AK-2, alles andere wie bei einem Import ohne Eingriff
  (beide Gongs aus, Standard-Gongklang, kein Zuschnitt, Datum = Zeitpunkt des Anlegens). Der Lehrer ist „UCLA Mindful",
  nicht der ID3-Wert der englischen Datei („Diana Winston (UCLA MARC)").
- **Dateiname im Eintrag** ist der Originalname von UCLA (`01_Breathing_Meditation.mp3`, `German-Breath.mp3`); er
  erscheint wie bei jedem Import in der Dateizeile des Bearbeiten-Blatts.
- **Nachweis:** ein Eintrag, Titel in der aktuellen App-Sprache. Er steht unabhängig davon da, ob die Meditation noch
  in der Bibliothek liegt. Zusätzlich zum Lizenzlink (AK-10) ein Link zur Quelle bei UCLA, wie die bestehenden Zeilen
  ihn für Pixabay haben; CC BY-NC-ND 4.0 verlangt ihn „soweit praktikabel" (Abschnitt 3(a)(1)(A)(v)).
- **Übersetzerin** steht im Lizenzhinweis neben den Dateien, nicht in den Einstellungen.
- **Beide Aufnahmen liegen in der App**, auch die nicht gewählte (die Wahl fällt erst auf dem Gerät).
- **Screenshots bleiben, wie sie sind** (siehe Abschnitt „Bestehende Tests").
- **Gongs sind aus**, wie bei jedem Import (vom Produktverantwortlichen entschieden). Der manuelle Test im Ticket
  schaltet sie vorher im Bearbeiten-Blatt ein.
- CHANGELOG: ein Eintrag unter „Added (iOS)". CLAUDE.md: keine Änderung (kein neues Architekturmuster).

## Audiodateien

Beide Dateien kommen unverändert von UCLA (kein Schnitt, kein Umkodieren, kein Umbenennen, keine Tag-Änderung).
Geprüft am 2027-01-01: beide Adressen liefern `200`, `content-type: audio/mp3`.

| | Englisch | Deutsch |
|---|---|---|
| Titel in der App | Breathing Meditation | Atem-Meditation |
| Adresse | https://d1cy5zxxhbcbkk.cloudfront.net/guided-meditations/01_Breathing_Meditation.mp3 | https://d1cy5zxxhbcbkk.cloudfront.net/guided-meditations/German-Breath.mp3 |
| Verlinkt auf | https://www.uclahealth.org/uclamindful/guided-meditations („Breathing Meditation (5 mins)", English) | dieselbe Seite, Abschnitt German |
| Größe | 3 882 043 Byte (3,9 MB) | 8 065 902 Byte (8,1 MB) |
| Dauer | 331 s (5:31) | 335,9 s (Anzeige 5:35, die App schneidet ab) |
| Format | MP3, 44,1 kHz, Stereo, variable Bitrate (~94 kbit/s) | MP3, 44,1 kHz, Stereo, 192 kbit/s |
| ID3 | Titel „Breathing Meditation", Künstler „Diana Winston (UCLA MARC)" | kein Titel, kein Künstler |
| SHA-256 | `a0323c1ee8f1233d287de1b4a167390713a9cd1ee3f12ef9cba74a421a76a2f7` | `d31cb374939d7f49fcd08f68a959d6c696a7f8e059ff61cb09c7118e89bd727e` |

Die Seite https://www.uclahealth.org/uclamindful/free-guided-meditations aus dem Ticket ist die Übersicht; die
Aufnahmen selbst stehen auf der Unterseite `/uclamindful/guided-meditations`. Dorthin zeigt der Quellen-Link.

Lizenzangabe der Seite: „“Mindful Meditations” created by Diana Winston and others for the UCLA Mindful, ©2011- 2024
The Regents of the University of California (The UC Regents). Mindful Meditations are licensed under a Creative Commons
Attribution-NonCommercial-NoDerivatives 4.0 International License." Deutsche Übersetzung laut Seite: Cindy Hurley
Leister.

**Ablage im Repo:** `ios/StillMoment/Resources/BundledMeditations/`

- `01_Breathing_Meditation.mp3`
- `German-Breath.mp3`
- `LICENSE-UCLA-Mindful.txt`: Titel und Herkunftsadresse beider Dateien, Urheber („Mindful Meditations" created by
  Diana Winston and others for UCLA Mindful), © The Regents of the University of California, deutsche Übersetzung:
  Cindy Hurley Leister, Lizenz CC BY-NC-ND 4.0 mit https://creativecommons.org/licenses/by-nc-nd/4.0/, der Satz „Die
  Dateien sind unverändert" und der Satz, dass die Apache-2.0-Lizenz des Repos für diese beiden Dateien nicht gilt.

Der Ordner liegt im synchronisierten Xcode-Ordner `StillMoment`; die Dateien kommen ohne Projektänderung in die App
(`ios/CLAUDE.md`, „File System Synchronized Groups"). Der Lizenzhinweis reist damit auch in der App mit, wie `OFL.txt`
bei den Schriften.

## Betroffene Codestellen

| Datei | Layer | Aktion | Beschreibung |
|-------|-------|--------|-------------|
| `ios/StillMoment/Resources/BundledMeditations/` | Ressource | Neu | Zwei MP3, Lizenzhinweis (siehe oben) |
| `ios/StillMoment/Domain/Models/BundledMeditation.swift` | Domain | Neu | Die beiden Aufnahmen als Werte, Sprachwahl, Entscheidung „anlegen / nie / schon entschieden" |
| `ios/StillMoment/Infrastructure/Services/BundledMeditationDelivery.swift` | Infrastructure | Neu | Einmaliges Anlegen beim Start: Merker, Datei aus der App, Import über `GuidedMeditationServiceProtocol` |
| `ios/StillMoment/StillMomentApp.swift` | App-Einstieg | Erweitern | Aufruf nach Migration und Screenshot-Seeding, vor dem Bau der ViewModels; Startargument `-EmptyLibrary` |
| `ios/StillMoment/Presentation/Views/AppSettings/SoundAttributionsView.swift` | Presentation | Erweitern | Abschnitt für die mitgelieferte Meditation |
| `ios/StillMoment/Resources/de.lproj/Localizable.strings`, `en.lproj/Localizable.strings` | Ressource | Erweitern | Texte des Nachweises |
| `ios/StillMomentTests/Domain/BundledMeditationTests.swift` | Test | Neu | Sprachwahl, Entscheidung |
| `ios/StillMomentTests/Infrastructure/BundledMeditationDeliveryTests.swift` | Test | Neu | Szenarien AK-1 bis AK-9 über echte Bibliothek auf `TestStorage` |
| `ios/StillMomentUITests/BundledMeditationUITests.swift` | UI-Test | Neu | Erster Start und Nachweis |
| `ios/StillMomentUITests/LibraryFlowUITests.swift`, `TestLaunchArguments.swift` | UI-Test | Anpassen | Start mit leerer Bibliothek über `-EmptyLibrary` |
| `dev-docs/reference/glossary.md`, `dev-docs/reference/audio-sources.md`, `CHANGELOG.md`, `README.md` | Doku | Erweitern | siehe „Dokumentation" |

Unverändert: `GuidedMeditation`, `GuidedMeditationService`, `GuidedMeditationServiceProtocol`, ListViewModel, Player,
Bearbeiten-Blatt, `TestFixtureSeeder`, `ScreenshotTests`.

## API-Recherche

| API | Min. Version | Quelle | Hinweis |
|-----|--------------|--------|---------|
| `Bundle.preferredLocalizations` | iOS 2 | https://developer.apple.com/documentation/foundation/bundle/preferredlocalizations | „ordered according to the user's language preferences and available localizations": erster Eintrag = Sprache, in der die App ihre Texte zeigt (`de` oder `en`) |
| `Bundle.url(forResource:withExtension:)` | iOS 4 | https://developer.apple.com/documentation/foundation/bundle/url(forresource:withextension:) | Liefert `nil`, wenn die Datei fehlt. Synchronisierte Ordner legen Ressourcen meist flach ab; wie `MeditationSourceRepository` erst flach, dann mit `subdirectory:` suchen |
| `FileManager.copyItem(at:to:)` | iOS 4 | https://developer.apple.com/documentation/foundation/filemanager/copyitem(at:to:) | Synchron, kopiert die Datei unverändert; Fehler, wenn das Ziel existiert (der Dienst räumt das Ziel vorher ab). Steckt bereits in `GuidedMeditationService.addMeditation` |
| CC BY-NC-ND 4.0 | – | https://creativecommons.org/licenses/by-nc-nd/4.0/legalcode | Abschnitt 3(a): Urheber, Copyright-Vermerk, Lizenzhinweis mit Link, Link zum Material; keine Weitergabe veränderter Fassungen; nicht kommerziell |

Kein neues Framework, nichts oberhalb von iOS 16.

## Design-Entscheidungen

### 1. „Einmalig": ein Merker, eine Regel

**Regel** (pure Funktion in der Domain, bei `BundledMeditation`):

| Merker gesetzt | Bibliothek | Ergebnis |
|---|---|---|
| ja | egal | nichts tun |
| nein | leer | anlegen, dann Merker setzen |
| nein | nicht leer | nur Merker setzen |

Damit stimmen alle Fälle ohne Versionsvergleich: Neuinstallation und Update mit leerer Bibliothek sind für die App
derselbe Zustand (kein Merker, leer); Update mit Meditationen setzt nur den Merker; nach dem Löschen steht der Merker,
also kommt sie weder nach Neustart noch nach Update wieder.

**Merker:** ein Bool in denselben `UserDefaults` wie die Bibliotheksliste (`storage.userDefaults`), Schlüssel im Stil
von `AttunementCleanupMigration.markerKey`. Bibliothek und Merker werden so gemeinsam gesichert, übertragen und
gelöscht. Aus dem Zustand der Bibliothek allein lässt sich „gelöscht" nicht von „nie angelegt" unterscheiden, deshalb
ein eigener Merker und kein Feld am Eintrag.

**Reihenfolge der Schreibvorgänge:** erst Eintrag speichern, dann Merker. Endet die App dazwischen, findet der nächste
Start eine nicht leere Bibliothek und setzt nur den Merker: nie doppelt. Schlägt das Kopieren fehl (voller Speicher),
bleibt der Merker offen; der nächste Start versucht es erneut. Fehler werden geloggt, der Nutzer sieht keine Meldung.

**Alt-Bibliotheken mit Lesezeichen:** Meldet der Dienst `needsMigration()`, liegen Einträge vor; die Bibliothek gilt
als nicht leer, ohne sie zu laden. Die Migration läuft weiter dort, wo sie heute läuft (Bibliotheks-Ansicht).

**Alternativen:** Vergleich der App-Version (braucht einen zweiten Merker für „letzte Version" und unterscheidet
Update mit leerer Bibliothek trotzdem nicht von Neuinstallation); Kennzeichen am Eintrag (widerspricht AK-4 im Geist
und überlebt das Löschen nicht).

### 2. Anlegen über den Importweg

`BundledMeditationDelivery` ist ein Modul mit einer einzigen Funktion (Muster `AttunementCleanupMigration.runIfNeeded`).
Es bekommt: die `UserDefaults` für den Merker, den geteilten `GuidedMeditationServiceProtocol`, das `Bundle` und die
App-Sprache als Wert. Es liefert die angelegte Meditation oder nichts. Dahinter liegen Merker, Regel, Sprachwahl,
Dateisuche und Fehlerbehandlung; der Aufrufer kennt davon nichts.

Ablauf im Fall „anlegen": Aufnahme zur App-Sprache wählen, Datei in der App finden, einen Entwurf wie
`GuidedMeditationsListViewModel.beginImport` bauen (leerer Pfad, Originaldateiname, Dauer, Lehrer, Titel) und
`addMeditation(from:draft:)` aufrufen. Der Dienst kopiert die Datei nach `Meditations/<id>.mp3` und speichert den
Eintrag: derselbe Code wie bei jedem Import, die Kopie ist byte-gleich. Danach kennt nichts in der App die Herkunft.

`addMeditation` hängt an die zuletzt geladene Liste an; das Modul lädt die Bibliothek vorher ohnehin für die Regel.

**Dauer:** als fester Wert bei der Aufnahme in `BundledMeditation` (der Start läuft synchron, `AudioMetadataService`
ist asynchron). Ein Test liest die Dauer beider Dateien über `AudioMetadataService` und vergleicht; weicht eine Datei
je ab, wird er rot. Der Wert ist der, den `AudioMetadataService` meldet, damit er dem eines Imports gleicht.

**Kein neuer Dienst in `AppDependencies`:** Das Modul hält keinen Zustand und wird einmal aufgerufen; es braucht kein
Protokoll und kein Mock (eine Naht ohne zweiten Adapter wäre hypothetisch). Tests gehen durch dieselbe Funktion mit
echtem `GuidedMeditationService` auf `TestStorage` und dem App-Bundle des Test-Hosts.

### 3. Zeitpunkt beim App-Start

In `StillMomentApp.init`, nach `AttunementCleanupMigration` und dem Screenshot-Seeding, vor dem Bau der ViewModels
(dieselbe Stelle und derselbe Grund wie beim Seeding: niemand hält einen älteren Stand der Bibliothek) und vor
`startLaunchWork()` (das Erkennen des gesprochenen Texts findet die neue Meditation dann vor). Für die angelegte
Meditation wird wie beim Import die Wellenform vorab berechnet (`waveformProvider.precompute(for:)`).

Kosten: einmalig eine Dateikopie von höchstens 8 MB, bei jedem späteren Start ein Bool-Lesen.

Mit dem Startargument `-EmptyLibrary` unterbleibt der Aufruf; der Merker bleibt dabei unberührt. Das Argument gilt
damit in allen Builds als „dieser Start beginnt mit leerer Bibliothek" (im Screenshot-Build leert es zusätzlich wie
bisher). Es ist nicht an `DEBUG` gebunden, wie `-DisablePreparation`.

### 4. Nachweis in den Einstellungen

Neuer Abschnitt in `SoundAttributionsView` unter den Hintergrund-Klängen, Überschrift „Geführte Meditation" /
„Guided Meditation". Eine Zeile, linksbündig untereinander:

| Zeile | DE | EN |
|---|---|---|
| Titel (`.body`, `textPrimary`) | Atem-Meditation | Breathing Meditation |
| Urheber (`.caption`, `textSecondary`) | UCLA Mindful | UCLA Mindful |
| Copyright (`.caption`, `textSecondary`) | © The Regents of the University of California | gleich |
| Link Lizenz (`interactive`) | CC BY-NC-ND 4.0 → https://creativecommons.org/licenses/by-nc-nd/4.0/deed.de | → https://creativecommons.org/licenses/by-nc-nd/4.0/ |
| Link Quelle (`interactive`) | Quelle → https://www.uclahealth.org/uclamindful/guided-meditations | Source → gleiche Adresse |

Der Titel kommt aus der Aufnahme in `BundledMeditation`, die zur aktuellen App-Sprache gehört (eine Quelle für
Bibliothek und Nachweis). Alle übrigen Texte und die Lizenzadresse kommen aus `Localizable.strings` (Schlüssel
`app.settings.soundAttributions.bundledMeditation.*`), auch die Eigennamen, wie heute „Pixabay". Farben aus `themeColors`, Textstile über `textStyle`.

Accessibility: Titel, Urheber und Copyright sind ein zusammengefasstes Element; die beiden Links bleiben einzeln
ansteuerbar, mit Label („Lizenz CC BY-NC-ND 4.0", „Quelle bei UCLA Mindful") und Hinweis „Öffnet im Browser" wie bei
`accessibility.appSettings.privacy.hint`. Identifier für den UI-Test: `soundAttributions.bundledMeditation.license`,
`.source`.

Der Nachweis folgt der aktuellen App-Sprache, der Eintrag in der Bibliothek der Sprache beim Anlegen.

## Refactorings

Keine. `-EmptyLibrary` wandert in `StillMomentApp.init` aus dem `#if SCREENSHOTS_BUILD`-Block heraus, soweit es das
Anlegen betrifft; das Leeren der Bibliothek bleibt im Screenshot-Build.

## Fachliche Szenarien

Unit-Tests laufen mit echter Bibliothek (`GuidedMeditationService` auf `TestStorage`) und den echten Dateien aus der
App. „App-Start" heißt: die Funktion aus `BundledMeditationDelivery` läuft; „Neustart" und „Update": ein neuer Dienst
auf demselben Speicher, dann erneut die Funktion.

### AK-1: Neuinstallation

- Gegeben: frischer Speicher, App-Sprache Englisch
  Wenn: die App startet
  Dann: die Bibliothek enthält genau eine Meditation, Lehrer „UCLA Mindful"
- Gegeben: dieselbe Installation
  Wenn: die App noch zweimal startet
  Dann: es bleibt bei genau einer Meditation
- UI-Test: App startet auf leerem Testspeicher (Englisch) → die Bibliothek zeigt genau eine Zeile mit „Breathing
  Meditation" unter „UCLA Mindful", nicht den Leerzustand

### AK-2: Sprache

- Gegeben: App-Sprache `de` → Titel „Atem-Meditation", Datei `German-Breath.mp3`, Dauer 5:35
- Gegeben: App-Sprache `en` → Titel „Breathing Meditation", Datei `01_Breathing_Meditation.mp3`, Dauer 5:31
- Gegeben: App-Sprache `fr`, `de-AT` oder unbekannt (`nil`) → englisch, deutsch, englisch

### AK-3: Ohne Internet

- Gegeben: die Meditation wurde angelegt
  Wenn: die App nach ihrer Audiodatei fragt
  Dann: sie liegt als Datei im Meditationen-Ordner der App, und ihr Inhalt ist byte-gleich mit dem Original von UCLA
  (SHA-256 aus der Tabelle oben, für beide Sprachen). Der Test belegt zugleich die Lizenzauflage „unverändert".
- Gegeben: die angegebene Dauer beider Aufnahmen
  Dann: sie stimmt mit der Dauer überein, die ein Import derselben Datei ermittelt (auf 1 s)
- Nur am Gerät: Flugmodus an, Meditation starten, sie spielt.

### AK-4: Keine Kennzeichnung

- Gegeben: frischer Speicher, die App hat die Meditation angelegt
  Wenn: dieselbe Datei mit denselben Angaben von Hand importiert wird (`addMeditation`)
  Dann: beide Einträge unterscheiden sich nur in Kennung, Dateipfad und Datum
- UI-Test (AK-1): die Zeile zeigt Titel, Lehrer und Dauer, sonst keinen Text

### AK-5: Bearbeiten und Löschen

- Gegeben: die angelegte Meditation
  Wenn: Titel und Lehrer geändert und beide Gongs eingeschaltet werden
  Dann: die Bibliothek zeigt die neuen Werte, auch nach einem Neustart
- Gegeben: die angelegte Meditation
  Wenn: sie gelöscht wird
  Dann: die Bibliothek ist leer und ihre Audiodatei ist aus dem Meditationen-Ordner entfernt; die Datei in der App
  bleibt

### AK-6: Gelöscht bleibt gelöscht

- Gegeben: angelegt, dann gelöscht
  Wenn: die App neu startet
  Dann: die Bibliothek ist leer
- Gegeben: angelegt, dann gelöscht, dann eine eigene Meditation importiert und wieder gelöscht
  Wenn: die App neu startet
  Dann: die Bibliothek ist leer

### AK-7: Update mit leerer Bibliothek

- Gegeben: Speicher einer früheren Version (Bibliotheksliste vorhanden und leer, kein Merker)
  Wenn: die App startet
  Dann: genau eine Meditation, die mitgelieferte
- Gegeben: derselbe Fall, aber die Datei lässt sich nicht kopieren
  Wenn: die App startet, und später erneut mit intaktem Speicher
  Dann: erst leer und ohne Fehlermeldung, beim zweiten Start liegt sie da

### AK-8: Update mit vorhandenen Meditationen

- Gegeben: Speicher einer früheren Version mit einer Meditation (Werte wie `UpgradeTestData.meditation`)
  Wenn: die App startet
  Dann: die Bibliothek enthält genau diese eine, unverändert
- Gegeben: derselbe Nutzer löscht danach alle Meditationen
  Wenn: die App neu startet
  Dann: die Bibliothek bleibt leer
- Gegeben: eine Alt-Bibliothek mit Lesezeichen-Einträgen, die noch zu migrieren ist
  Wenn: die App startet
  Dann: nichts wird angelegt, die Migration ist nicht vorweggenommen

### AK-9: Sprachwechsel

- Gegeben: auf Deutsch angelegt
  Wenn: die App später auf Englisch startet
  Dann: weiterhin genau eine Meditation, Titel „Atem-Meditation", dieselbe Datei
- Gegeben: auf Deutsch angelegt und gelöscht
  Wenn: die App auf Englisch startet
  Dann: die Bibliothek bleibt leer

### AK-10: Nachweis

- UI-Test (Englisch): Einstellungen → „Sound Attributions" → sichtbar sind „Breathing Meditation", „UCLA Mindful",
  „© The Regents of the University of California" und ein Link „CC BY-NC-ND 4.0"
- UI-Test: derselbe Bildschirm bei Start mit `-EmptyLibrary` zeigt den Nachweis ebenso (er hängt nicht an der
  Bibliothek)
- `make check` prüft, dass jeder neue Schlüssel in DE und EN steht
- Von Hand: Der Lizenzlink öffnet den Lizenztext im Browser; VoiceOver liest Nachweis und beide Links vor.

### AK-11: Gongs, Vorbereitungszeit, Sperrbildschirm

Der Player bekommt einen gewöhnlichen `GuidedMeditation`; die bestehenden Tests (`PlayerViewModelGongTests`,
`PlayerPreparationTests`, `AudioPlayerLockScreenControlsTests`) gelten damit für sie. Ein Szenario belegt es am Eintrag
selbst:

- Gegeben: die angelegte Meditation, beide Gongs eingeschaltet, Vorbereitungszeit 15 s
  Wenn: sie im Player geöffnet wird
  Dann: die Vorbereitung zählt, danach erklingt der Start-Gong, die Anzeige für den Sperrbildschirm trägt Titel
  „Breathing Meditation" und „UCLA Mindful"; am Ende erklingt der End-Gong
- Nur am Gerät: der manuelle Test des Tickets (gesperrter Bildschirm). Da Gongs wie bei jedem Import zunächst aus
  sind, schaltet man sie vorher im Bearbeiten-Blatt ein.

## Bestehende Tests

| Test | Auswirkung |
|------|------------|
| Unit-Tests | Keine. Sie bauen ihre Bibliothek selbst auf `TestStorage`; `AppDependencies.live()` legt nichts an. Die Host-App legt beim Start die Meditation in ihren eigenen Testspeicher, den kein Test liest. |
| `LibraryFlowUITests` | Gehen vom Leerzustand aus (`library.button.import.emptyState`, Kopfzeile verborgen, Weg zum Content Guide). `setUp` bekommt zusätzlich `-EmptyLibrary`; die Tests bleiben sonst gleich. Das Argument steht als Konstante in `TestLaunchArguments`. |
| `TimerFlowUITests`, `ScrollEndUITests`, `StillMomentUITestsLaunchTests` | Keine; sie hängen nicht am Inhalt der Bibliothek. |
| `ScreenshotTests` (Screenshot-Build) | Keine. Das Seeding läuft vor dem Anlegen: Die Bibliothek enthält die fünf Beispiel-Meditationen, also wird nur der Merker gesetzt. `16_EmptyLibrary` startet mit `-EmptyLibrary` und bleibt leer. |
| `UpgradeData`-Tests | Keine; der Merker gehört nicht zu den eingefrorenen Nutzerdaten. |

## Reihenfolge der Akzeptanzkriterien

0. **Dateien und Lizenzhinweis ablegen**, Hashes gegen die Tabelle prüfen.
1. **AK-2** — Domain: Aufnahmen und Sprachwahl.
2. **AK-7, AK-8, AK-6** — Domain: die Regel. Dann `BundledMeditationDelivery` mit Merker.
3. **AK-1, AK-3, AK-9, AK-4, AK-5** — Anlegen über den Importweg, Hash- und Dauer-Test.
4. **Einbau in `StillMomentApp.init`**, `-EmptyLibrary`, `LibraryFlowUITests` anpassen, UI-Test für den ersten Start.
5. **AK-11** — Szenario im Player.
6. **AK-10** — Nachweis, Texte DE/EN, UI-Test.
7. **Dokumentation**, `make check`, `make test-unit-agent`, `make test-ui`.

## Dokumentation

- `CHANGELOG.md`, „Added (iOS)": ein Eintrag in Nutzersprache (eine Atem-Meditation von UCLA Mindful liegt nach der
  Installation in der Sammlung, verhält sich wie jede andere, lässt sich löschen und kommt dann nicht wieder).
- `dev-docs/reference/glossary.md`: neuer Begriff **Mitgelieferte Meditation** (`BundledMeditation`), Domäne
  Bibliothek, „nur iOS": Quick Reference und Eintrag unter „Sammlung" mit der Regel aus Entscheidung 1 und der
  Sprachwahl. Im Eintrag `GuidedMeditation` den Satz zur Herkunft um „oder mitgeliefert" ergänzen.
- `dev-docs/reference/audio-sources.md`: Abschnitt „Mitgelieferte Meditation" mit Tabelle (Titel, Datei, Adresse,
  SHA-256), Lizenz, „unverändert"; Zeile in der Lizenz-Zusammenfassung (CC BY-NC-ND 4.0, Attribution erforderlich: Ja).
- `README.md`, Abschnitt „License": ein Satz, dass für die beiden Aufnahmen der Hinweis neben den Dateien gilt.

## Risiken

| Risiko | Umgang |
|--------|--------|
| App wird um 11,9 MB größer (heute liegen rund 8,4 MB Audio in `Resources`); das Repo ebenso | Folge der Entscheidung, beide Sprachen mitzuliefern. Kein Git LFS im Repo. |
| „Nicht kommerziell" und Vertrieb über den App Store | Die App ist kostenlos, ohne Werbung und Käufe. Rechtliche Bewertung liegt beim Produktverantwortlichen. |
| UCLA ändert oder entfernt die Dateien | Die App hängt nicht an den Adressen; Hashes und Abrufdatum stehen in `audio-sources.md`. |
| Kopie beim ersten Start verzögert den Start | Einmalig, höchstens 8 MB lokal; am Gerät beim manuellen Test mit ansehen. |
| iOS 16 nicht testbar | Nur dokumentierte Foundation-Aufrufe (iOS 2 bzw. 4), kein `#available`. |
