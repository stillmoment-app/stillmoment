# Implementierungsplan: shared-149

Ticket: shared-149 (Heller Modus: ruhiger Grund, klare Kanten, lesbare Abschnittsüberschriften)
Erstellt: 2026-12-31

Ein Plan für beide Plattformen. Reihenfolge: erst iOS fertigstellen (Teil A), dann Android (Teil B) mit iOS als Vorlage.
iOS baut auf dem Stand des Branches `experiment/heller-modus-ruhiges-papier` auf; Teil A nennt nur, was dort noch fehlt.

AK-Nummern in diesem Plan (Reihenfolge wie im Ticket):

| Nr. | Kurzform |
|-----|----------|
| AK-1 | Sandgrund, fast weiße Karten |
| AK-2 | Terrakotta-Akzent lesbar; Haupt- und Nebentext 4,5:1 bis zum untersten Verlaufsende |
| AK-3 | Abgeschaltete Timer-Zeilen lesbar, aber schwächer |
| AK-4 | Abschnittsüberschriften hell: Farbe des Haupttexts, normale Schriftstärke |
| AK-5 | „Fetter Text" macht Abschnittsüberschriften hell kräftiger |
| AK-6 | Klare Kante unter Kopfbereich und über Tab-Leiste, alle Screens gleich |
| AK-7 | Letzte Zeile frei über der Tab-Leiste, gleicher Abstand |
| AK-8 | Mond passt zum hellen Grund |
| AK-9 | Erhalt: dunkle Darstellung unverändert |
| AK-10 | Erhalt: Player und laufender Timer vor der Kulisse lesbar |
| AK-11 | Erhalt: Wechsel hell/dunkel beendet keine Meditation |
| AK-12 | Debug-Typografie-Übersicht zeigt den gerenderten Schnitt |

## Annahmen

- **Akzent auf dem Verlauf braucht 3:1, auf Karten 4,5:1.** Terrakotta `#A83F27` erreicht auf dem untersten Verlaufsstopp `#EBC6A0` 3,85:1, auf Karten 6,07:1. Die Farbwerte gelten laut Ticket als abgenommen; AK-2 verlangt 4,5:1 ausdrücklich nur für Haupt- und Nebentext (gemessen 10,42:1 und 4,54:1). Die bestehende Testkonvention (`uiAccentChecks`, 3:1) wird auf den dritten Stopp ausgedehnt. Siehe offene Frage 1.
- **„Lesbar" bei abgeschalteten Zeilen (AK-3) heißt: die Bezeichnung der Zeile erreicht abgeschwächt noch 4,5:1 auf allen drei Verlaufsstopps** (gemessen 6,06:1 am ungünstigsten). Der Wert rechts („Aus") liegt abgeschwächt bei rund 3:1 und wird nicht auf 4,5:1 gezogen – der Stand ist vom Nutzer im Simulator abgenommen.
- **Einheitlicher Abstand am Listenende (AK-7): 28 pt/dp** zwischen Unterkante der letzten Zeile und der Kante. Das ist der Wert der Timer-Unterseiten auf beiden Plattformen; die 80 pt der Bibliothek waren auf die entfallene Ausblendzone abgestimmt. Siehe offene Frage 2.
- **Mond (AK-8):** Auf iOS steht der Mond im laufenden Timer vor dem Himmelsbild, nicht auf dem Verlauf (`TimerBackdrop.standard = .openSky`); auf Android steht er auf dem Verlauf. Die hellen Mondfarben werden auf beiden Plattformen gleich neu gesetzt (Startwerte in Design-Entscheidung 4) und am Bildschirm geprüft. Siehe offene Frage 3.
- **Kräftigerer Schnitt für „Fetter Text" ist Newsreader Medium.** Auf iOS liegt die Datei im Bundle und ist in `UIAppFonts` der App eingetragen; der Share-Extension und Android fehlt sie.
- **Android-Abschnittsüberschriften behalten ihre Farbe.** Sie stehen dort in beiden Darstellungen schon in der Farbe des Haupttexts; AK-9 verbietet, die dunkle Darstellung anzugleichen. Android bekommt deshalb kein Farbfeld `sectionHeading`, nur die Schriftstärke.
- **AK-10 betrifft nur iOS** (Android hat keine Kulisse). `backdropAccent`, `backdropTextSmall`, `nowPoint`, `nowPointGlow` bleiben unverändert.
- **AK-11 braucht auf Android keinen neuen Test:** Der Wechsel in der App ist dort reine Recomposition über den Darstellungs-Flow in `MainActivity`; diesen Weg berührt das Ticket nicht. Auf iOS belegen `ThemeRootViewTests` das Kriterium.
- **Dialog- und Sheet-Titel mit demselben Token** (`.section` im Editor, Trim-Editor, Download-Overlay, Share-Extension) bekommen im Hellen dieselbe Schriftstärke wie die Abschnittsüberschriften („weitere Stellen mit derselben Überschriftenart").
- **Ein gemeinsamer Plan statt je einer Datei pro Plattform** – Vorgabe des Auftraggebers; die Skill-Konvention sähe `shared-149-ios.md` und `shared-149-android.md` vor.
- CHANGELOG: ein Eintrag je Plattform unter „Changed". Glossar: keine neuen Fachbegriffe. CLAUDE.md: keine Änderung.

## Design-Entscheidungen

Begriffe nach `codebase-design`: Modul, Schnittstelle, Naht, Tiefe.

### 1. Ein Modul für das Ende scrollender Inhalte

**Ausgangslage (iOS):** Drei Fakten liegen verstreut bei den Aufrufern: abschneiden (`clipped()` in der Bibliothek am äußeren Container, sonst `clippedBetweenBars()`), Schleier von iOS 26 abschalten (`withoutBottomScrollEdgeEffect()` einzeln an drei Listen) und Luft am Ende (`bottomFadeContentInset()` 80 pt an zwei Listen, 28 pt Padding an vier Unterseiten, nichts in den Einstellungen). Jeder neue Screen muss alle drei kennen; genau so sind die heutigen Unterschiede entstanden.

**Entscheidung:** Ein Modifier `scrollsBetweenBars()` (ersetzt `clippedBetweenBars()`), direkt auf dem scrollenden Container (`List` oder `ScrollView`). Er verbirgt hinter einer parameterlosen Schnittstelle: Luft am Ende (eine Konstante, als `safeAreaInset(edge: .bottom)`), Schleier unten aus (iOS 26), Abschneiden am Rahmen. Reihenfolge im Inneren: erst Einzug, dann Schleier, zuletzt `clipped()`. `BottomFadeMask.swift` samt `bottomFadeContentInset()` entfällt, `withoutBottomScrollEdgeEffect()` wird privat. Die vier Timer-Unterseiten verlieren ihr eigenes `padding(.bottom, 28)`.

**Android:** dasselbe Modul mit kleinerer Aufgabe, weil dort nichts unter Leisten durchläuft: eine Konstante `ScrollEndGap` in `ui/theme` als unteres `contentPadding` aller genannten Listen; `BottomFadeMask.kt` entfällt. Scroll-Container reichen bis an die Kante (kein äußeres Padding, das den Inhalt mitten auf dem Grund abschneidet).

**Verworfen:** Die drei Modifier einzeln an allen elf Stellen nachtragen – erfüllt die Kriterien, lässt aber die Ursache der Abweichungen bestehen.

### 2. Eine Funktion für den Schnitt einer Rolle

**Ausgangslage (iOS):** `TextStyle` hat `fontName`, `effectiveFontName(legibility:)` und `effectiveFontName(legibility:colorScheme:)`. Die zweite liefert für `.section` im Hellen den falschen Schnitt und ist trotzdem aufrufbar – die Debug-Übersicht tut genau das. Die dritte ignoriert im Hellen „Fetter Text".

**Entscheidung:** Genau eine Abfrage `effectiveFontName(legibility:colorScheme:)`; die Variante ohne Darstellung entfällt. Innen zwei Schritte: Grundschnitt je Rolle und Darstellung (`.section` hell: Regular, sonst wie bisher), dann bei „Fetter Text" ein Schritt kräftiger (Light → Regular → Medium; Geist wie bisher). `fontName` bleibt als Grundschnitt der dunklen Darstellung nur, soweit Tests und `DisplayNumeral` ihn brauchen. Android spiegelt das: `effectiveWeight(boldTextEnabled, isDark)` und `toComposeTextStyle()` liest `LocalStillMomentColors.current.isDark`.

Tests und Debug-Übersicht gehen durch dieselbe Schnittstelle wie der Modifier – damit kann die Übersicht den gerenderten Schnitt nicht mehr verfehlen (AK-12).

### 3. Abstufungen bleiben Palettenwerte

`sectionHeading` (nur iOS) und die Deckkraft abgeschalteter Zeilen (`inactiveRowOpacity`, Android `inactiveRowAlpha`) sind je Darstellung verschieden und gehören deshalb in die Palette, nicht in die View. Der Schatten der Karten folgt derselben Regel: `LiftedCardShadow` (iOS) liest den Ton aus `theme.cardShadow` statt eines eigenen festen Werts; die beiden Deckkräfte der Doppelschatten bleiben im Modifier (wie auf Android).

### 4. Mondfarben

Die sechs Mondfarben je Darstellung bleiben in der Mond-View (sie gehören zu genau einer Grafik), werden aber als kleiner Wert `MoonColors` (hell/dunkel) herausgezogen, damit ein Test sie lesen kann. Startwerte hell, auf beiden Plattformen gleich, vor der Abnahme am Bildschirm zu prüfen:

| Rolle | bisher | neu (Startwert) |
|-------|--------|-----------------|
| Scheibe hell | `#FFF3DD` | `#FFFDF9` (= Karte) |
| Scheibe Mitte | `#E8C896` | `#E6D5BE` |
| Scheibe Rand | `#9A6A42` | `#A3866C` |
| Schatten | `#3A2418` | `#2B1A12` (= Haupttext) |
| Schein innen | `#FCE8C8` | `#F5E3CC` (= mittlerer Verlaufsstopp) |
| Schein außen | `#B85F46` | `#C2553A` (= oberer Ton des Abspielknopfs) |

Dunkle Werte unverändert.

### 5. Android: Material-Zuordnung bleibt

`background`/`surface` zeigen weiter auf den mittleren Verlaufsstopp, `surfaceVariant` auf den oberen. Nur die Rohwerte in `Color.kt` ändern sich; flache Flächen (Editor, Quellen-Sheet) werden dadurch heller und sind beim manuellen Test mit anzusehen.

## API-Recherche

| API | Min. Version | Quelle | Hinweis |
|-----|--------------|--------|---------|
| `View.scrollEdgeEffectHidden(_:for:)` | iOS 26.0 | Apple Docs (JSON der Doku-Seite, geprüft) | Signatur `(_ hidden: Bool = true, for edges: Edge.Set = .all)`. Hinter `#available`; der `else`-Zweig gibt die View unverändert zurück. |
| `View.safeAreaInset(edge:alignment:spacing:content:)` | iOS 15 | im Projekt in Gebrauch | Für die Luft am Ende; wirkt auf `List` und `ScrollView`. |
| `Font.custom(_:size:relativeTo:)` mit `Newsreader16pt-Medium` | iOS 14 | im Projekt in Gebrauch | Lädt nur, wenn die Datei im Target liegt **und** in dessen `UIAppFonts` steht. App: beides erfüllt. Share-Extension: beides fehlt. |
| `Configuration.fontWeightAdjustment` | API 31 | Android Docs, in `isBoldTextEnabled()` verlinkt | Darunter gibt es „Fetter Text" nicht; AK-5 gilt auf Android ab API 31. |
| Compose-Schriftauflösung bei „Fetter Text" | – | nicht belegt | Compose addiert die Systemanpassung vermutlich selbst auf das angeforderte Gewicht und fettet künstlich, wenn der Schnitt fehlt. Vor B4 am Emulator prüfen (siehe Risiken). |

## Teil A – iOS

### Betroffene Codestellen

Pfade relativ zu `ios/StillMoment/` bzw. `ios/StillMomentTests/`.

| Datei | Layer | Aktion | Beschreibung |
|-------|-------|--------|--------------|
| `Presentation/Views/Shared/TextStyle.swift` | Presentation | Refactoring | Eine Abfrage für den Schnitt (Entscheidung 2); Doc-Kommentare von `.section` und des Bold-Mappings nennen die helle Ausnahme |
| `Presentation/Views/Shared/View+TextStyle.swift` | Presentation | – | nutzt die eine Abfrage bereits |
| `Presentation/Views/Debug/DebugTypographyReferenceView.swift` | Presentation | Erweitern | Beispielzelle je Palette setzt die passende Darstellung in die Umgebung; Beschriftung nennt den Schnitt je Darstellung |
| `StillMoment.xcodeproj/project.pbxproj`, `StillMomentShareExtension/Info.plist` | Projekt | Erweitern | `Newsreader16pt-Medium.ttf` in die Mitgliedschaftsliste der Share-Extension und in deren `UIAppFonts` |
| `Presentation/Views/Shared/View+ScrollEdge.swift` | Presentation | Refactoring | `scrollsBetweenBars()` (Entscheidung 1) |
| `Presentation/Views/Shared/BottomFadeMask.swift` | Presentation | Löschen | Konstante wandert ins Scroll-Modul |
| `Presentation/Views/GuidedMeditations/GuidedMeditationsListView.swift`, `SearchResultsListView.swift`, `SearchHistoryListView.swift` | Presentation | Anpassen | je Liste `scrollsBetweenBars()`; äußeres `clipped()` und Einzelaufrufe entfallen |
| `Presentation/Views/AppSettings/AppSettingsView.swift`, `SoundAttributionsView.swift`, `FontAttributionsView.swift` | Presentation | Anpassen | Umbenennung |
| `Presentation/Views/Timer/GongSelectionView.swift`, `BackgroundSoundSelectionView.swift`, `PreparationTimeSelectionView.swift`, `IntervalGongsEditorView.swift` | Presentation | Erweitern | `scrollsBetweenBars()` auf der `ScrollView`; eigenes `padding(.bottom, 28)` entfällt |
| `Presentation/Theme/ThemeRootView.swift` | Presentation | Anpassen | Kommentar nennt den neuen Modifier-Namen |
| `Presentation/Views/Shared/CardRowBackground.swift` | Presentation | Anpassen | Schattenton aus `theme.cardShadow`; Kommentar ohne Verweis auf feste Werte |
| `Presentation/Views/Timer/Components/MoonPhaseView.swift` | Presentation | Anpassen | `MoonColors`, neue helle Werte, Previews auf `theme.backgroundGradient` |
| `Presentation/Theme/ThemeColors+Palettes.swift` | Presentation | Anpassen | Kopfkommentar: helle Palette ist geltender Stand, kein Experiment |
| Previews mit festem Pfirsich-Verlauf: `GuidedMeditations/PlayerRingView.swift`, `GuidedMeditations/MeditationPreviewProgressRow.swift`, `Shared/DankeLotusMandala.swift`, `Shared/MeditationCompletionView.swift` | Presentation | Anpassen | helle Previews nutzen `ThemeColors.light.backgroundGradient` |
| `Presentation/TextStyleTests.swift` | Test | Erweitern | Schnitt je Darstellung und „Fetter Text" |
| `Presentation/WCAGContrastTests.swift` | Test | Erweitern | dritter Verlaufsstopp; `testLightModeCardBorderIsWarmTinted`-Kommentar ohne shared-094-Bezug auf alte Werte |
| `Presentation/ThemeColorsTests.swift` | Test | Erweitern | `sectionHeading`, `inactiveRowOpacity`, Karte gegen Grund, Mond |
| `StillMomentUITests/` (neu: `ScrollEndUITests.swift`) | Test | Neu | Abstand der letzten Zeile zur Tab-Leiste |
| `dev-docs/reference/color-system.md`, `dev-docs/reference/design-system/still-moment-design.md` | Doku | Anpassen | siehe A7 |
| `CHANGELOG.md` | Doku | Erweitern | „Changed (iOS)" |

### Schritte

**A1 – Schriftstärke der Abschnittsüberschriften (AK-4, AK-5, AK-9, AK-12)**
1. Rot: Tests in `TextStyleTests` – `.section` hell ohne „Fetter Text" = Regular, hell mit = Medium, dunkel ohne = Light, dunkel mit = Regular; alle anderen Rollen in beiden Darstellungen wie bisher; jeder gelieferte Schnitt lässt sich laden (`UIFont(name:size:) != nil` für alle Rollen × Darstellung × „Fetter Text").
2. Grün: `TextStyle` nach Entscheidung 2 umbauen, alte Variante und ihre Aufrufe entfernen.
3. Share-Extension: Medium-Datei in Mitgliedschaft und `UIAppFonts`. Prüfen: Extension bauen, Bestätigungsansicht hell mit „Fetter Text" im Simulator.
4. Debug-Übersicht: Beispiel und Beschriftung je Darstellung über dieselbe Abfrage.
5. Doc-Kommentare in `TextStyle.swift` berichtigen.

**A2 – Palette absichern (AK-1, AK-2, AK-3, AK-9, AK-10)**
1. `WCAGContrastTests`: Haupt- und Nebentext gegen `accentBackground` 4,5:1; Akzent gegen `accentBackground` 3:1; für beide Paletten.
2. `ThemeColorsTests`: helle Karte ist heller als jeder der drei Verlaufsstopps; hell ist `sectionHeading` = `textPrimary`, dunkel = `textSecondary`; `inactiveRowOpacity` dunkel = 0,45, hell kleiner als 1 und größer als dunkel; abgeschwächte Bezeichnung (Haupttext mit `inactiveRowOpacity` über jedem Verlaufsstopp) ≥ 4,5:1 in beiden Paletten.
3. Erhalt dunkel: ein Test hält die dunklen Farbwerte fest, die das Ticket nicht ändern darf (Vergleich der dunklen Palette gegen die Werte von `main`, als Tabelle im Test).
4. AK-10: bestehende Tests `testTimerTextIsReadableInFrontOfTheSky`, `testNowPointStandsOutFromTheWallInBothAppearances`, `testGlassButtonSymbolIsReadableOnEveryFloor` laufen lassen – der Schleier vor dem Himmel nutzt `backgroundPrimary` und hat sich mit der Palette geändert. Schlägt einer fehl: nicht die Kulissenfarben ändern, sondern an den Auftraggeber melden.

**A3 – Karten-Schatten**
`LiftedCardShadow` nimmt den Ton aus `theme.cardShadow`. Kein eigener Test (reine Farbwirkung); `cardShadow` hell ≠ transparent als Zusicherung in `ThemeColorsTests`.

**A4 – Klare Kante und Listenende (AK-6, AK-7)**
1. Rot: `ScrollEndUITests` – Bibliothek (mit Testdaten gefüllt), Einstellungen, Klang-Nachweise und Gong-Auswahl ans Ende scrollen; die Unterkante des letzten Elements liegt über der Oberkante der Tab-Leiste, und der Abstand ist auf allen vier Screens gleich (Toleranz 1 pt).
2. Grün: `scrollsBetweenBars()` nach Entscheidung 1, alle elf Stellen umstellen.
3. Messen: `List` (Bibliothek, Suchergebnisse, drei Einstellungs-Screens) bringt eigenen Abstand unter der letzten Gruppe mit, `ScrollView` (Suchverlauf, vier Unterseiten) nicht. Weicht der sichtbare Abstand ab, gleicht das Modul das intern aus (eine Konstante je Container-Art, Aufrufer merken nichts).
4. Manuell (AK-6 lässt sich nicht automatisch prüfen): iOS 26 und iOS 17.5 im Simulator, hell und dunkel, alle elf Screens nach „Manueller Test" im Ticket.

**A5 – Mond (AK-8)**
1. `MoonColors` herausziehen; Test: dunkle Mondfarben unverändert, helle Scheibe und Schatten unterscheiden sich mit mindestens 3:1 (die Phase bleibt ablesbar).
2. Helle Startwerte setzen, Screenshot des laufenden Timers hell (vor dem Himmel und mit `.plain` auf dem Verlauf), Abnahme durch den Nutzer.

**A6 – Previews**
Feste Pfirsich-Hintergründe in hellen Previews durch den Verlauf der hellen Palette ersetzen.

**A7 – Doku und Abschluss**
- `color-system.md`: helle Hex-Werte, Name der hellen Palette, `sectionHeading` und `inactiveRowOpacity` in der Token-Tabelle, Checklisten-Zeile für Abschnittsüberschriften (`\.sectionHeading`), Hinweis auf `scrollsBetweenBars()` für scrollende Screens.
- `still-moment-design.md`: helle Farbwerte, `section` hell Regular / dunkel Light, Bold-Mapping mit Regular → Medium.
- Nur geltender Stand, keine Änderungshistorie.
- CHANGELOG „Changed (iOS)", `make check`, `make test-unit-agent`, `make test-ui` für den neuen UI-Test.

## Teil B – Android

### Betroffene Codestellen

Pfade relativ zu `android/app/src/main/kotlin/com/stillmoment/presentation/` bzw. den Test-Wurzeln.

| Datei | Layer | Aktion | Beschreibung |
|-------|-------|--------|--------------|
| `ui/theme/Color.kt` | Presentation | Anpassen | helle Rohwerte = iOS; dunkle unverändert |
| `ui/theme/Theme.kt` | Presentation | Erweitern | Feld `inactiveRowAlpha` (hell 0,78, dunkel 0,45) – an beiden Stellen, die die helle Palette bauen (Default des CompositionLocal und `resolveStillMomentColors`) |
| `ui/timer/components/IdleSettingsList.kt` | Presentation | Anpassen | `DIMMED_ALPHA` entfällt, Wert aus dem Theme |
| `ui/theme/TextStyle.kt`, `TextStyleModifier.kt` | Presentation | Refactoring | `effectiveWeight(boldTextEnabled, isDark)`; Newsreader-Familie um Medium ergänzt |
| `res/font/newsreader_medium.ttf` | Ressource | Neu | Kopie von `ios/StillMoment/Resources/Fonts/Newsreader16pt-Medium.ttf` (gleiche Lizenz, Schrift-Nachweise decken sie ab) |
| `ui/theme/Typography.kt` | Presentation | Prüfen | `title*`-Slots auf `section` sind statisch; nur anfassen, wenn eine Abschnittsüberschrift darüber statt über den Token gerendert wird |
| `ui/debug/DebugTypographyReferenceScreen.kt` | Presentation | Erweitern | `specDescription` und Beispiel nutzen dieselbe Abfrage mit der Darstellung der jeweiligen Zelle |
| `ui/theme/BottomFadeMask.kt` | Presentation | Löschen | ersetzt durch `ScrollEndGap` (neue Datei `ui/theme/ScrollEnd.kt`) |
| `ui/meditations/GuidedMeditationsListScreen.kt`, `SearchResultsList.kt`, `SearchHistoryList.kt` | Presentation | Anpassen | Maske weg, `contentPadding(bottom = ScrollEndGap)` |
| `ui/settings/AppSettingsScreen.kt`, `SoundAttributionsScreen.kt`, `FontAttributionsScreen.kt` | Presentation | Anpassen | Ende des Scroll-Inhalts mit `ScrollEndGap`; oberes Padding in den Scroll-Inhalt |
| `ui/timer/SelectGongScreen.kt`, `SelectBackgroundSoundScreen.kt`, `PreparationTimeSelectionScreen.kt`, `IntervalGongsEditorScreen.kt` | Presentation | Anpassen | äußeres `padding(bottom = 28.dp)` wird `contentPadding`; oberes Padding ebenso |
| `navigation/NavGraph.kt` (`StillMomentBottomBar`) | Presentation | Prüfen/Anpassen | Trennlinie liegt in der `Box` unter der deckenden Leiste und ist vermutlich verdeckt; für die klare Kante über der Leiste sichtbar machen |
| `ui/timer/components/MoonPhase.kt` | Presentation | Anpassen | helle Mondfarben wie iOS; Preview-Hintergrund |
| `ui/meditations/components/PlayerCenterDisc.kt` | Presentation | Anpassen | `DiscWarmLight` ist der alte Akzent `#A2503E`; aus dem Theme lesen |
| Previews mit `0xFFFFE3D6` / `0xFFFAEDD9`: `MoonPhase.kt`, `PlayerCenterDisc.kt`, `PlayerRing.kt`, `ui/common/DankeLotusMandala.kt` | Presentation | Anpassen | `WarmGradientBackground` der hellen Palette |
| `test/.../ui/theme/WCAGContrastTest.kt` | Test | Erweitern | dritter Verlaufsstopp, Akzent gegen mittleren Stopp; Test zur Kartenrand-Tönung an neue Werte |
| `test/.../ui/theme/ThemeResolutionTest.kt` | Test | Erweitern | `inactiveRowAlpha`, Karte gegen Grund, dunkle Werte festgehalten |
| `test/.../ui/theme/TextStyleTest.kt` | Test | Anpassen/Erweitern | Gewicht je Darstellung und „Fetter Text" |
| `androidTest/.../meditations/LibraryWindowInsetsTest.kt` | Test | Erweitern | Listen reichen weiter bis an die Kante; letzte Zeile frei mit `ScrollEndGap` |
| `androidTest/.../settings/` bzw. `timer/` (neu) | Test | Neu | Listenende auf Einstellungen und einer Timer-Unterseite |
| `CHANGELOG.md`, die beiden Doku-Dateien aus A7 | Doku | Erweitern | Android-Spalten/-Namen (`effectiveWeight`, `ScrollEndGap`) |

### Schritte

**B1 – Palette (AK-1, AK-2, AK-9)**
1. Rot: `WCAGContrastTest` um den untersten Verlaufsstopp erweitern (Haupt-/Nebentext 4,5:1, Akzent 3:1); `ThemeResolutionTest`: Karte heller als alle drei Stopps, dunkle Werte festgehalten.
2. Grün: helle Rohwerte aus `ThemeColors+Palettes.swift` übernehmen (inkl. `ControlTrack` – iOS `#947D6F`, Android heute `#94806F`; angleichen). Test zur Kartenrand-Tönung an Alpha 0,10 und Ton `rgb(70, 40, 25)` anpassen.
3. `PlayerCenterDisc` auf den Theme-Akzent.

**B2 – Abgeschaltete Timer-Zeilen (AK-3, AK-9)**
Test: `inactiveRowAlpha` dunkel 0,45, hell 0,78; abgeschwächte Bezeichnung ≥ 4,5:1 auf allen Stopps. Dann Feld einführen und `IdleSettingsList` umstellen.

**B3 – Vorprüfung „Fetter Text"**
Am Emulator (API 31+) mit eingeschaltetem „Fetter Text" die Debug-Übersicht ansehen: Fettet Compose von selbst zusätzlich? Ergebnis bestimmt, ob B4 nur das Token-Gewicht anhebt oder die doppelte Wirkung abfangen muss.

**B4 – Schriftstärke (AK-4, AK-5, AK-12)**
1. Rot: `TextStyleTest` – `section` hell = Normal, hell mit „Fetter Text" = Medium, dunkel = Light, dunkel mit = Normal; übrige Rollen unverändert.
2. Grün: Medium-Schnitt aufnehmen, `effectiveWeight(boldTextEnabled, isDark)`, `toComposeTextStyle()` liest `isDark` aus dem Theme. Alte Signatur entfernen.
3. Debug-Übersicht auf dieselbe Abfrage.

**B5 – Klare Kante und Listenende (AK-6, AK-7)**
1. Rot: UI-Tests – ans Ende gescrollt steht die letzte Zeile vollständig im sichtbaren Bereich, mit gleichem Abstand zur Unterkante des Scroll-Bereichs auf Bibliothek, Einstellungen und einer Timer-Unterseite.
2. Grün: `ScrollEndGap = 28.dp`, Maske entfernen, alle zehn Screens umstellen; Trennlinie über der Tab-Leiste prüfen.
3. Manuell: alle Screens hell und dunkel am Emulator.

**B6 – Mond und Previews (AK-8)**
Helle Mondfarben wie in A5 abgenommen; Test wie iOS (dunkel unverändert, Scheibe gegen Schatten 3:1). Preview-Hintergründe.

**B7 – Abschluss**
Doku-Spalten für Android, CHANGELOG „Changed (Android)", `make check`, `make test-unit-agent`, `make test-ui-agent` (Emulator). Store-Screenshots (Bibliothek, Suche) ändern sich durch den Wegfall des Ausblendens; sie entstehen beim nächsten Release neu.

## Refactorings

1. **Schnitt-Abfrage zusammenführen (iOS `TextStyle`, Android `TextToken`)** – nötig für AK-5 und AK-12: Mit zwei Abfragen bleibt der falsche Weg aufrufbar.
   - Risiko: gering. `TextStyleTests`/`TextStyleTest` decken alle Rollen ab; Aufrufer sind der Modifier, die Debug-Übersicht und Tests.
2. **Scroll-Ende als ein Modul (iOS `scrollsBetweenBars()`, Android `ScrollEndGap`)** – nötig für AK-6/AK-7 („alle Screens verhalten sich gleich").
   - Risiko: mittel. Die Bibliothek ist im Experiment mit äußerem `clipped()` abgenommen; die Umstellung auf den Modifier je Liste muss im Simulator neu geprüft werden (Suche ein-/ausgeblendet, Tastatur offen).

Nicht Teil des Tickets: ein eigener Baustein für Abschnittsüberschriften, der Token, Farbe und `textCase(nil)` an elf Stellen bündelt. Sinnvoll, aber für kein Kriterium nötig – Kandidat für ein Folgeticket.

## Fachliche Szenarien

### AK-1 / AK-2: Grund, Karten, Akzent

- Gegeben: Darstellung „Hell"
  Wenn: ein Screen mit Karten erscheint
  Dann: die Karte ist heller als der Grund an jeder Stelle des Verlaufs
- Gegeben: Darstellung „Hell"
  Wenn: Haupt- oder Nebentext am unteren Ende des Verlaufs steht
  Dann: Kontrast mindestens 4,5:1
- Gegeben: Darstellung „Hell"
  Wenn: der Akzent auf dem Grund steht (Wert einer Timer-Einstellung, Ringbogen)
  Dann: mindestens 3:1 an jeder Stelle des Verlaufs; auf einer Karte (Lehrername) mindestens 4,5:1

### AK-3: Abgeschaltete Zeilen

- Gegeben: „Hell", Intervall ist aus
  Wenn: der Timer erscheint
  Dann: die Bezeichnung „Intervall" hat auf dem Grund mindestens 4,5:1 und ist schwächer als die eingeschalteter Zeilen
- Gegeben: „Dunkel", Intervall ist aus
  Dann: die Zeile ist so abgeschwächt wie vor der Änderung

### AK-4 / AK-5: Abschnittsüberschriften

- Gegeben: „Hell", „Fetter Text" aus
  Dann: Abschnittsüberschriften stehen in der Farbe des Haupttexts und in normaler Schriftstärke
- Gegeben: „Hell", „Fetter Text" ein
  Dann: sie stehen einen Schnitt kräftiger als ohne
- Gegeben: „Dunkel"
  Dann: Farbe und Schriftstärke wie vor der Änderung, mit und ohne „Fetter Text"
- Gegeben: Share-Extension (iOS), „Hell", „Fetter Text" ein
  Dann: der Titel der Bestätigung erscheint in der App-Schrift, nicht in der Systemschrift

### AK-6 / AK-7: Kante und Listenende

- Gegeben: Bibliothek mit mehr Einträgen, als auf den Bildschirm passen
  Wenn: man scrollt
  Dann: Zeilen enden hart unter dem Kopfbereich und über der Tab-Leiste; nichts verschwimmt, kein Text hinter Titel oder Leiste
- Gegeben: einer der genannten Screens
  Wenn: man ans Ende scrollt
  Dann: die letzte Zeile steht vollständig über der Kante, mit demselben Abstand wie auf den anderen Screens
- Gegeben: Suchverlauf oder Suchergebnisse bei offener Tastatur
  Wenn: man ans Ende scrollt
  Dann: die letzte Zeile ist erreichbar und nicht verdeckt

### AK-8: Mond

- Gegeben: „Hell", stille Meditation läuft
  Dann: der Mond wirkt als Teil des Grunds, nicht als gelblicher Fleck; die Phase bleibt ablesbar
- Gegeben: „Dunkel"
  Dann: der Mond sieht aus wie vor der Änderung

### AK-9 bis AK-11: Erhalt

- Gegeben: „Dunkel"
  Dann: alle Farbwerte der dunklen Palette sind die von vor der Änderung
- Gegeben: iOS, „Hell", Player oder laufender Timer vor der Kulisse
  Dann: kleine Schrift 4,5:1, Grafik 3:1 gegen das Bild – auch mit dem Schleier in der neuen Grundfarbe
- Gegeben: eine Meditation läuft
  Wenn: die Darstellung wechselt
  Dann: die Meditation läuft weiter

### AK-12: Debug-Übersicht

- Gegeben: Typografie-Übersicht
  Dann: für Abschnittsüberschriften steht bei der hellen Probe der helle, bei der dunklen der dunkle Schnitt, und die Probe ist in genau diesem Schnitt gesetzt – auch mit dem Schalter „Fetter Text"

## Reihenfolge der Akzeptanzkriterien

iOS:
1. **AK-4, AK-5, AK-12** (A1) – reine Logik, schnellster Test-Zyklus; legt die Schnittstelle fest, die Android übernimmt.
2. **AK-1, AK-2, AK-3, AK-9, AK-10** (A2, A3) – nur Tests und ein kleiner Umbau; zeigt früh, ob die abgenommene Palette alle Kontraste hält.
3. **AK-6, AK-7** (A4) – größter Umbau, braucht Simulator.
4. **AK-8** (A5) – braucht Abnahme der Farben.
5. A6, A7.

Android: B1 → B2 → B3 → B4 → B5 → B6 → B7 (gleiche Logik; B3 vor B4, weil das Ergebnis die Umsetzung bestimmt).

## Risiken

| Risiko | Mitigation |
|--------|------------|
| Nebentext auf dem untersten Verlaufsstopp liegt mit 4,54:1 knapp über der Schwelle | Test in A2/B1 hält die Grenze fest; Werte nicht „nachrunden" |
| Schleier vor Himmel und Raum nutzt die neue Grundfarbe – Kulissen-Tests könnten kippen | A2.4 zuerst laufen lassen; bei Rot melden statt Kulissenfarben ändern |
| iOS 16 nicht prüfbar | nur dokumentierte APIs (`safeAreaInset`, `clipped`), `#available`-else gibt die View unverändert zurück |
| Share-Extension lädt Medium nicht → Systemschrift | Lade-Test deckt nur das App-Bundle; Extension von Hand im Simulator prüfen |
| `List` und `ScrollView` haben unterschiedlichen Eigenabstand am Ende (iOS), je iOS-Version verschieden | UI-Test misst; Ausgleich im Modul; auf iOS 17.5 und 26 prüfen |
| Compose fettet bei „Fetter Text" eventuell selbst zusätzlich | B3 vor B4 |
| Neuer iOS-UI-Test braucht eine gefüllte Bibliothek | vorhandene Testdaten der `LibraryFlowUITests` nutzen; fehlt genug Inhalt zum Scrollen, Bibliothek aus dem Vergleich nehmen und manuell prüfen |
| Android: Grund direkt über der Tab-Leiste ist je Screen verschieden (fensterhoher Verlauf vs. je Screen neu gezeichnet) | beim manuellen Test ansehen; nur ändern, wenn es als Bruch auffällt – sonst Folgeticket |

## Entscheidungen des Auftraggebers

Sie gehen den Annahmen und Schritten oben vor.

1. **Akzent auf dem Verlauf: 3:1 genügt**, auf Karten 4,5:1. Am untersten Verlaufsstopp steht kein Akzenttext; dort liegt die Tab-Leiste.
2. **Abstand am Listenende: 28 pt/dp** auf allen genannten Screens.
3. **Mond: nur Android.** Auf iOS steht er vor dem Himmelsbild, nicht auf dem Sandgrund; die iOS-Mondfarben bleiben unverändert, Schritt A5 entfällt bis auf die Preview-Hintergründe (A6). Android setzt die Startwerte aus Design-Entscheidung 4; die Wirkung nimmt der Nutzer am Bildschirm ab.
4. **Android: Wert abgeschalteter Zeilen bleibt wie auf iOS** (Deckkraft 0,78 hell, 0,45 dunkel).
5. **Kein Test, der die dunkle Palette als Wertetabelle festhält** (A2.3 und das Gegenstück in B1 entfallen): Er prüft keine Anforderung, sondern nur, dass sich Zahlen nicht ändern. Dass die dunklen Werte unberührt sind, zeigt der Diff.
6. **UI-Test zum Listenende (A4.1, B5.1):** Einstellungen und eine Timer-Unterseite genügen; die Bibliothek kommt dazu, wenn die Testdaten zum Scrollen reichen. Erweist sich der Vergleich als unzuverlässig, bleibt das Kriterium ein Schritt des manuellen Tests.
