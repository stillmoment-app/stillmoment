# Changelog

All notable changes to Still Moment will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added (iOS)
- **Der Sperrbildschirm zeigt die Restzeit der stillen Meditation** - Während einer stillen Meditation steht auf dem Sperrbildschirm eine Karte mit „Stille Meditation“ und der Restzeit in ganzen Minuten. Ein Blick genügt, um zu sehen, ob der Timer noch läuft. Mit dem End-Gong zeigt sie „Beendet“ und bleibt, bis man die App wieder öffnet, längstens 30 Minuten. Bricht man die Meditation ab, verschwindet sie sofort. Es gibt keinen Ton und keine Mitteilung dazu. iOS fragt beim ersten Mal auf der Karte, ob sie erscheinen darf; wer Live-Aktivitäten ausschaltet, meditiert wie bisher ohne Karte. Ab iOS 18. (Ticket: ios-074)
- **Eine Atem-Meditation liegt schon in der Sammlung** - Wer Still Moment neu installiert, findet eine kurze geführte Atem-Meditation von UCLA Mindful vor und kann sofort beginnen, auch ohne Internet. Ist die App auf Deutsch eingestellt, ist es die deutsche Aufnahme, sonst die englische. Sie verhält sich wie jede andere Meditation: Sie lässt sich bearbeiten und löschen, und einmal gelöscht kommt sie nicht wieder. Wer die App aktualisiert, bekommt sie nur, wenn die Sammlung leer ist. Urheber und Lizenz stehen in den Einstellungen unter „Klang-Nachweise“. (Ticket: shared-151)

### Changed (iOS)
- **Die helle Darstellung ist ruhiger und besser lesbar** - Der Grund ist ein heller Sandton, der nach unten wärmer wird, die Karten sind fast weiß, der Text ist dunkler und der Akzent ein sattes Terrakotta. Abschnittsüberschriften und abgeschaltete Zeilen der Timer-Einstellungen sind deutlich lesbar; mit „Fetter Text“ werden auch die Überschriften kräftiger. Bibliothek, Einstellungen, das Bearbeiten einer Meditation und die Unterseiten des Timers enden beim Scrollen mit klarer Kante unter dem Titel; auf iOS 26 laufen sie unten weich unter der schwebenden Tab-Leiste durch. Ans Ende gescrollt lassen sie unter der letzten Zeile überall gleich viel Platz. Die dunkle Darstellung behält Farben und Schrift. (Ticket: shared-149)
- **Die Hilfe zum Hinzufügen einer Meditation ist einfacher geschrieben** - Die Anleitungen für Webseiten, Podcasts und Dateien beschreiben die Schritte in Alltagssprache, und die Beschreibungen der empfohlenen Quellen kommen ohne Fachkürzel aus. Wer eine Meditation in die App holt, liest „hinzufügen“ statt „importieren“, und die Bibliothek heißt überall „Sammlung“, auch beim Vorlesen mit VoiceOver. Das Bild der Anleitungen im Store ändert sich mit dem nächsten Release. (Ticket: shared-150)
- **Der Einstieg in die eigene Sammlung ist klarer** - Liegt nur die mitgelieferte Meditation in der Sammlung, sagt ein Satz, worum es geht, und darunter steht, wie es weitergeht: „Ich suche Meditationen“ führt zu Empfehlungen, „Ich habe schon Aufnahmen“ fragt, wo sie liegen. Jede Empfehlung zeigt zuerst kurz, wie es geht, und öffnet dann die Webseite oder den Podcast. Neu dabei ist UCLA Mindful mit deutschen Aufnahmen. Das „+“ öffnet immer „Aufnahmen hinzufügen“; in der gefüllten Sammlung steht daneben ein Hilfe-Knopf. Eine neue Meditation ist in der Liste kurz hervorgehoben, ein gesetzter Filter wird dabei aufgehoben, und VoiceOver sagt an, dass sie hinzugefügt ist. (Ticket: shared-152)
- **Erklärende Texte sind in der dunklen Darstellung besser lesbar** - Der graue Nebentext und die Abschnittsüberschriften sind in der ganzen App heller. Das hilft vor allem im unteren Teil des Bildschirms, wo der Hintergrund heller wird, und auf den Seiten mit Empfehlungen, Anleitungen und Hilfe. (Ticket: shared-152)

### Fixed (iOS)
- **Keine Berechtigung für Mitteilungen mehr angegeben** - Die App, die Hilfe-Seite und die Vorlage für die Store-Texte nannten Mitteilungen oder eine Berechtigung dafür, obwohl Still Moment nie welche sendet. Die Angaben sind entfernt. (Ticket: ios-074)
- **Teilen bei geöffneter Meditation geht nicht mehr verloren** - Wer eine Aufnahme an Still Moment teilte, während eine geführte Meditation geöffnet war, landete in der Sammlung, ohne dass die Aufnahme ankam. Jetzt öffnet sich wie sonst die Seite zum Hinzufügen. (Ticket: shared-152)
- **Eine zweite geteilte Aufnahme geht nach „Abbrechen“ nicht mehr verloren** - Wer zwei Aufnahmen nacheinander teilte und die erste nicht hinzufügte, verlor auf iOS 17 auch die zweite: Ihre Seite blitzte nur kurz auf. Jetzt bleibt sie stehen. (Ticket: shared-152)
- **Scheitert das Hinzufügen, steht jetzt eine Meldung da** - Ließ sich eine Aufnahme beim Hinzufügen nicht speichern, kehrte die App ohne ein Wort in die Sammlung zurück. Jetzt sagt sie, dass es nicht geklappt hat. (Ticket: shared-152)
- **VoiceOver liest den Abspielknopf richtig vor** - In der Sammlung und in den Suchtreffern hieß er „Meditation vorhören“, obwohl ein Doppeltipp die Meditation startet. Er heißt jetzt „Meditation starten“; das Vorhören ist eine eigene Aktion. (Ticket: shared-152)

## [2.7.0] - 2026-12-29

### Added (iOS)
- **Suche findet Meditationen über das, was in ihnen gesprochen wird** - Wer sich an den Inhalt einer Meditation erinnert, aber nicht an ihren Titel („die mit dem Felsen am Meer“), findet sie jetzt über die Suche in der Bibliothek. Die App erkennt den gesprochenen Text dazu einmal pro Meditation direkt auf dem Gerät und merkt ihn sich; die Aufnahme verlässt das Gerät dabei nie. Neue Meditationen werden nach dem Import von selbst erkannt, die bestehende Bibliothek nach und nach, solange die App geöffnet ist oder eine Meditation läuft, auch bei gesperrtem Bildschirm. Treffer im gesprochenen Text stehen unter den Treffern in Titel und Lehrer:in und zeigen ein paar Wörter rund um die Fundstelle. Deutsch und Englisch werden von selbst erkannt. Das funktioniert auf iPhones mit iOS 26 oder neuer, die Spracherkennung auf dem Gerät unterstützen; auf allen anderen Geräten bleibt die Suche, wie sie war. (Ticket: ios-067)

### Changed (iOS)
- **Der Player einer geführten Meditation zeigt einen stillen Raum** - Statt des Farbverlaufs liegt hinter dem Player jetzt ein Raum mit Sitzkissen, Matte und Kerzen, hell in der hellen und dunkel in der dunklen Darstellung. Die Oberfläche davor ist ruhiger: Eine feine Linie mit Perle zeigt, wie weit die Meditation ist. Ein Tipp springt an eine andere Stelle, beim Ziehen steht die genaue Zeit darunter und die Meditation springt erst beim Loslassen. Die Linie ersetzt die zweite, kleine Wellenform. Die Restzeit steht in Worten da („noch 12 Minuten“), erst in der letzten Minute in Sekunden, und bleibt auch in der Pause stehen. In der Wellenform markiert ein ruhiger Lichtpunkt die Gegenwart, ohne Linie, Dreieck und Pulsieren. Der Pause-Knopf ist aus dunklem Glas. VoiceOver sagt beim Gesamtfortschritt jetzt auch die Position an. Das Player-Bild im Store und auf der Website ändert sich mit dem nächsten Release. (Ticket: ios-068)
- **Der Sperrbildschirm zeigt den Raum aus dem Player** - Während einer geführten Meditation steht neben Titel und Lehrer:in jetzt ein Ausschnitt des Raums mit Sitzkissen und Kerzen statt des App-Bilds. Tippt man das Bild an, füllt es den Sperrbildschirm. Es ist hell oder dunkel, je nachdem, wie die App beim Öffnen der Meditation aussieht, und bleibt bis zum Ende gleich. Dasselbe Bild erscheint im Kontrollzentrum und überall sonst, wo iOS die laufende Meditation zeigt. Der Timer ist nicht betroffen. (Ticket: ios-069)
- **Der laufende Timer zeigt Sitzkissen und Kerze unter freiem Himmel** - Während einer stillen Meditation liegt hinter Restzeit und Mond ein Bild: ein Sitzkissen auf einer Matte und eine Kerze auf einem Holzboden, darüber weiter Himmel. In der dunklen Darstellung ist es Nacht und die Kerze brennt, in der hellen ist es Morgen und die Kerze ist aus. Das Bild erscheint mit dem Start, also schon während der Vorbereitung, und bleibt bis zum Ende der Meditation. Restzeit und Mond stehen dafür etwas höher, im Himmel über Kissen und Kerze. Das Einstellen des Timers und der Abschluss sehen aus wie bisher. Das Timer-Bild im Store und auf der Website ändert sich mit dem nächsten Release. (Ticket: ios-073)

### Fixed (iOS)
- **Geführte Meditation: Die Vorbereitung beginnt ohne Pause** - Nach dem Öffnen einer geführten Meditation stand zuerst nur der Raum da; der Ring mit der Vorbereitungszeit kam spürbar später. Jetzt erscheint er zusammen mit dem Raum und zählt sofort. Ohne Vorbereitungszeit und Start-Gong gilt dasselbe für Titel, Wellenform und Pause-Knopf. (Ticket: ios-071)
- **Am eingestellten Ende einer geführten Meditation ist wirklich Schluss** - Wer bei einer gekürzten Meditation bis ganz ans Ende sprang, hörte den abgeschnittenen Rest der Aufnahme, und die Meditation endete nicht. Jetzt erscheint der Abschluss wie beim normalen Ende, auch beim Vorspringen vom Sperrbildschirm und bei ungekürzten Meditationen. Hat ein Anruf die Vorbereitung unterbrochen, beginnt die Meditation danach immer an ihrem Anfang. (Ticket: ios-068)
- **Schnelles Vor- und Zurückspringen zählt jeden Schritt** - Wer in einer geführten Meditation mehrmals schnell hintereinander vor- oder zurücksprang, etwa auf dem Sperrbildschirm, kam oft weniger weit als erwartet: Einzelne Schritte gingen verloren. Jetzt zählt jeder Schritt, und die Anzeige steht sofort an der neuen Stelle. (Ticket: ios-068)
- **Geführte Meditation läuft weiter, wenn man die App verlässt** - Stand die Darstellung auf „System“, brach eine laufende geführte Meditation ab oder begann von vorn, sobald man die App verließ. Sie läuft jetzt an derselben Stelle weiter, auch wenn das iPhone währenddessen zwischen hell und dunkel wechselt. (Ticket: ios-070)

## [2.6.2] - 2026-10-23

### Changed (iOS)
- **App-Store-Untertitel und Suchbegriffe auf eigene Audios ausgerichtet** - Untertitel und Keywords zielten auf allgemeine Begriffe wie „meditation“ oder „achtsamkeit“, bei denen Still Moment laut Ranking-Analyse nicht unter den ersten 200 Treffern stand. Der Untertitel lautet jetzt „Meditation mit eigenen Audios“ bzw. „Meditation with your own audio“, die Keywords zielen auf schwach besetzte Begriffe wie mp3, mbsr, bodyscan, klangschale und selbstmitgefühl. Das Release bringt die neuen Store-Texte live; in der App ändert sich nichts.

## [2.6.1] - 2026-10-12

### Added (iOS + Android)
- **Upgrade-Pfad wird bei jedem Release automatisch geprüft** - Ein Test belegt jetzt, dass eine neue Version die gespeicherten Daten jeder bisher veröffentlichten Version vollständig übernimmt: Bibliothek mit Lehrer:in, Name, Wiedergabe-Bereich und Gongs, die Praxis mit allen Werten, eigene Klänge, Darstellung und Vorbereitungszeit für geführte Meditationen. Dafür friert jede Release-Version den Datenstand, den sie auf dem Gerät hinterlässt, als Testdaten ein, erzeugt vom Code dieser Version, nicht von Hand. Die Unit-Tests lesen alle aufbewahrten Datenstände mit dem aktuellen Code; geht ein Wert verloren oder ändert er sich, ist der Lauf rot und nennt Version und Wert. Den Anfang macht 2.6.0. `make release-prepare` erzeugt den Datenstand der neuen Version selbst und nimmt ihn in den Release-Commit auf, ein vorhandener bleibt unverändert. Bisher prüfte das ein manueller Test, der zuletzt nicht mehr durchgeführt wurde. Auf Android lesen die DataStore-Klassen dafür über einen austauschbaren Speicher, ohne Verhaltensänderung. Für Nutzer ändert sich nichts. (Ticket: shared-144)

### Fixed (iOS + Android)
- **Teilen während eines Imports: erst abschließen, dann den nächsten Eintrag** - Wurde etwas an Still Moment geteilt, während die App einen geteilten Link noch lud, ein Bearbeiten-Blatt zeigte oder eine Meldung wie „Schon da“ anzeigte, ging der neue Eintrag verloren oder verdrängte den laufenden. Auf iOS kam er erst beim nächsten Öffnen der App an oder verschwand still, wenn seine Adresse gleich endete wie die des ladenden (etwa zwei Vorträge von audiodharma.org, `…/download`). Auf Android brach ein neuer Link das Laden ab, und ein neues Blatt ersetzte das offene samt begonnener Eingaben. Jetzt führt die App zu Ende, was sie begonnen hat. Eingaben im Blatt bleiben erhalten. Ein währenddessen geteilter Eintrag wartet und startet danach von selbst: nach Speichern oder Verwerfen, nach dem Schließen der Meldung oder nach „Abbrechen“ im Ladefenster. Die App muss dafür nicht neu geöffnet werden. Wird in der Zwischenzeit mehrmals geteilt, wird nur der zuletzt geteilte übernommen. Wird derselbe Eintrag erneut geteilt, solange er noch läuft, passiert nichts. „Öffnen mit“ folgt derselben Regel. Tippt man während des Speicherns noch einmal auf Speichern oder auf „Abbrechen“, läuft das Speichern zu Ende und die Meditation wird genau einmal gespeichert. Auf Android unterbricht ein Wechsel von Dunkelmodus oder Schriftgröße weder das Laden noch den wartenden Eintrag. (Ticket: shared-138)
- **Timer läuft nach einer Unterbrechung vollständig weiter** - Ein Anruf, Siri oder ein Wecker während einer stillen Meditation konnte die Sitzung unbemerkt verändern. Auf iOS begann die Meditation nach einem unterbrochenen Start-Gong nie richtig: Hintergrundklang und Intervall-Gongs fehlten bis zum Ende. Nach einem unterbrochenen End-Gong erschien die Abschlussansicht nicht, und die App hielt den Ton im Hintergrund weiter aktiv. Auf beiden Plattformen blieb der Hintergrundklang nach dem Anruf aus. Auf Android zeigte die App zudem „Ein Klang konnte nicht abgespielt werden“, wenn der Start-Gong während eines Anrufs endete. Jetzt zählt der Timer während der Unterbrechung weiter, und die Restzeit stimmt danach. Ein unterbrochener Gong hält den Ablauf nicht mehr an. Während der Unterbrechung klingt kein Gong, ein Intervall-Gong in dieser Zeit entfällt. Gibt das System den Ton danach wieder frei, klingt der Hintergrundklang wieder, und die folgenden Gongs klingen wie gewohnt. Spielt stattdessen eine andere App weiter Musik, bleibt der Timer bis zum Ende still und zeigt danach die Abschlussansicht. Ohne Unterbrechung ändert sich nichts. (Ticket: shared-147)
- **Geführte Meditation läuft nach einer Unterbrechung von selbst weiter** - Nach einem Anruf, Siri oder einem Wecker blieb eine geführte Meditation pausiert, bis man auf Play tippte. Wer den Anruf einfach ignorierte, saß in der Stille und hielt das womöglich für eine Pause in der Aufnahme. Jetzt ist die Meditation während der Unterbrechung pausiert, auch auf dem Sperrbildschirm, und läuft danach von selbst an derselben Stelle weiter, sobald das System den Ton wieder freigibt, egal ob man rangegangen ist oder nicht. Gibt das System den Ton nicht frei, etwa weil eine andere App Musik spielt, bleibt sie pausiert, und ein Tipp auf Play setzt sie fort. War sie vorher pausiert oder schon zu Ende, bleibt das so. Kommt die Unterbrechung während Vorbereitung, Start-Gong oder Atempause, beginnt währenddessen nichts. Danach beginnen Vorbereitung bzw. Gong und Atempause von selbst neu, und die Meditation beginnt genau einmal. Auf Android lief der Vorlauf bisher während der Unterbrechung weiter, und die Meditation brach danach mit einem Fehler ab oder begann mitten in der Unterbrechung. Der Timer ist nicht betroffen. (Ticket: shared-146)
- **Release-Prüfung kennt die Zahl der Store-Screenshots aus der Kuratier-Liste** - Vor dem Store-Upload prüft `make release`, ob die kuratierten Screenshots vollständig sind. Die erwartete Anzahl stand dafür fest im Prüfskript (iOS 10, Android 8), getrennt von der `ORDER`-Liste in `curate-store-screenshots.sh`, die die Auswahl tatsächlich bestimmt. Wer die Liste änderte, hätte so einen korrekten Release blockiert oder einen unvollständigen durchgelassen. Jetzt liest die Prüfung die Anzahl über `curate-store-screenshots.sh --count` direkt aus der Liste; das Skript gibt in diesem Modus nur die Zahl aus und fasst keine Dateien an. Lässt sich die Anzahl nicht ermitteln, bricht die Prüfung mit einer Meldung ab. Für Nutzer ändert sich nichts.

### Fixed (Android)
- **Einzahl bei einer Sekunde in der Ansage der Vorbereitungszeit** - Während der Vorbereitungszeit sagte TalkBack bei der letzten Sekunde „Noch 1 Sekunden bis die Meditation beginnt“ bzw. „1 seconds until meditation starts“, im Timer wie im Player einer geführten Meditation. Jetzt heißt es bei 1 Sekunde „Noch 1 Sekunde bis die Meditation beginnt“ bzw. „1 second until meditation starts“, ab 2 Sekunden wie bisher die Mehrzahl. Der übrige Wortlaut bleibt gleich, die sichtbare Zahl im Atemkreis war nicht betroffen. Gilt auf Deutsch und Englisch. (Ticket: shared-145)
- **Einzahl bei einer Minute** - Stand der Atemkreis auf 1 Minute, stand darunter trotzdem „MINUTEN“ bzw. „MINUTES“, und TalkBack sagte „1 Minuten“. Auch der Abstand der Intervall-Gongs wurde bei 1 Minute als „Intervall: 1 Minuten“ angesagt. Jetzt steht bei 1 Minute „MINUTE“ und TalkBack sagt „1 Minute“ bzw. „Intervall: 1 Minute“, ab 2 Minuten wie bisher die Mehrzahl. Die Anzeige wechselt sofort mit, wenn man den Kreis zwischen 1 und 2 Minuten verstellt. Gilt auf Deutsch und Englisch. (Ticket: shared-140)
- **Dauer bleibt neben langem Dateinamen sichtbar** - Unter dem Namen zeigt das Bearbeiten-Blatt den Dateinamen und die Dauer der Aufnahme. War der Dateiname lang, wie bei Vorträgen von audiodharma.org oder bei Podcast-Folgen üblich, wurde die Zeile am Ende mit „…“ gekürzt und die Dauer verschwand ganz. Jetzt stehen Dateiname und Dauer in einer Zeile, und die Dauer ist immer vollständig zu sehen. Ein zu langer Dateiname wird in der Mitte gekürzt, sodass Anfang und Endung („.mp3“) lesbar bleiben, auch bei größter Schrift. Kurze Dateinamen erscheinen wie bisher vollständig. Außerdem zeigt die Zeile jetzt die volle Länge der Datei statt der gewählten Wiedergabe-Länge, wie auf iOS. TalkBack liest Dateiname und Dauer weiterhin zusammen vor. (Ticket: shared-139)
- **Ruhige Ansicht bis zum Beginn der geführten Meditation, kein Doppelstart mehr** - Bei einer geführten Meditation mit „Gong zu Beginn“ zeigte der Player schon während Gong und Atempause die Ansicht der laufenden Meditation mit Wellenform, Restzeit und Play-Knopf. Wer dort auf Play tippte, startete die Meditation parallel zum Gong, nach der Atempause begann sie dann ein zweites Mal von vorn. Spulen in der Wellenform griff ins Leere. Jetzt bleibt der Player bis zum Beginn der Meditation in der ruhigen Ansicht wie während der Vorbereitungszeit: nur der leere Kreis, ohne Knopf und ohne Text, keine Wellenform, nichts zum Spulen. Während der Vorbereitungszeit stehen Countdown und „Vorbereitung“ im Kreis, der Hinweis „Gleich geht's los“ darunter entfällt. Nach Gong und Atempause beginnt die Meditation genau einmal, am Anfang, und erst dann erscheinen Wellenform und Knopf. Mit Vorbereitungszeit gehen Vorbereitung und Gong ohne Zwischenschritt ineinander über. Ohne Gong und Vorbereitungszeit ändert sich nichts. (Ticket: shared-143)
- **Geführte Meditation mit Start-Gong oder Vorbereitungszeit spielt auch bei gesperrtem Bildschirm** - Wer eine geführte Meditation mit „Gong zu Beginn“ oder mit Vorbereitungszeit startete und das Telefon gleich sperrte oder zum Startbildschirm wechselte, hörte den Gong, danach blieb es still: Die Meditation begann nie. Ab Android 15 darf eine App im Hintergrund nur dann Audio starten, wenn sie bereits als laufende Wiedergabe angemeldet ist, und das geschah bisher erst nach Gong und Pause. Jetzt meldet die App die Meditation schon beim Tippen auf Start an. Benachrichtigung und Sperrbildschirm zeigen sie deshalb bereits während der Vorbereitung und des Gongs, danach beginnt sie wie gewohnt. Schließt man den Player vorher oder stoppt man über Sperrbildschirm oder Kopfhörer, verschwinden Benachrichtigung und Steuerung, und es spielt nichts nach. Am Ende bleibt die Benachrichtigung stehen, bis der End-Gong ausgeklungen ist, damit er auch bei gesperrtem Bildschirm vollständig erklingt. Ohne Gong und Vorbereitungszeit ändert sich nichts, der Timer ist nicht betroffen. iOS war nicht betroffen. (Ticket: android-098)
- **Beim Import gewählter Wiedergabe-Bereich bleibt erhalten** - Im Bearbeiten-Blatt nach einem Import lässt sich über „Bereich wählen“ festlegen, welcher Teil der Aufnahme gespielt wird, und das Blatt zeigt den Bereich danach auch an. Nach „Importieren“ war er aber verschwunden: Die Bibliothek zeigte die volle Länge, der Player spielte die ganze Datei, und beim erneuten Bearbeiten stand dort „Ganze Datei“. Der Bereich wurde beim Speichern schlicht nicht mitgegeben, Lehrer:in, Name und Gong-Einstellungen dagegen schon. Jetzt wird der beim Import gewählte Bereich zusammen mit der Meditation gespeichert, bei jedem Import-Weg (Plus-Knopf, „Öffnen mit“ und Teilen, Link- und Podcast-Import). Ohne gewählten Bereich, oder wenn man ihn vor dem Importieren wieder auf die ganze Datei zurückstellt, wird wie bisher die ganze Datei gespeichert. iOS war nicht betroffen, dort lässt sich der Bereich erst nach dem Import festlegen. (Ticket: android-099)
- **Eigene Klänge erscheinen sofort nach dem Import** - Wer unter „Hintergrundklang" eine eigene, lange Audiodatei importierte (etwa 30 Minuten), wartete auf schwächeren Geräten teils über eine Minute, bis sie in „Meine Klänge" auftauchte. Die Zeit ging fast vollständig dafür drauf, die Spieldauer zu ermitteln: Bei manchen MP3s muss Android dafür die ganze Datei durchlesen. Jetzt steht die Datei gleich nach dem Kopieren in der Liste und lässt sich auswählen und anhören; die Spieldauer erscheint kurz darauf in derselben Zeile, ohne dass Auswahl oder laufende Hörprobe unterbrochen werden. Lässt sich die Dauer nicht ermitteln oder dauert es ungewöhnlich lange, bleibt die Datei trotzdem nutzbar, nur ohne Dauer-Angabe. Der Import geführter Meditationen ist unverändert: Dort wird die Dauer schon vor dem Speichern gebraucht (für Kürzen, Player und Dauer-Filter der Bibliothek). iOS war nicht betroffen. (Ticket: android-079)
- **Import über einen Link belegt den Speicher nicht mehr doppelt** - Beim Import über einen Link oder aus Apple Podcasts lädt die App die Aufnahme herunter und legt danach eine eigene Kopie in der Bibliothek ab. Die heruntergeladene Datei blieb bisher dauerhaft liegen, auch nach „Abbrechen“ im Bearbeiten-Dialog, nach „Schon da“, nach einem Fehler beim Auslesen und wenn ein neuer geteilter Link einen schon geladenen ablöste. Jeder Import belegte so den Speicher der Aufnahme doppelt, bei Podcast-Folgen oft 50 bis 100 MB. Jetzt räumt die App die geladene Datei weg, sobald der Import endet, egal wie. Reste früherer Versionen verschwinden beim nächsten Start der App. Importierte Meditationen spielen wie bisher, ein laufender Import und ein offener Bearbeiten-Dialog überstehen weiterhin einen Wechsel von Dunkelmodus oder Schriftgröße. Dateien, die andere Apps per „Öffnen mit“ oder Teilen übergeben, rührt die App nie an. iOS war nicht betroffen, dort leert das System den Ablageort selbst. (Ticket: android-087)
- **Bibliothek nutzt die volle Höhe** - In der Bibliothek lag die Kopfzeile mit Suche und Plus-Knopf um etwa eine Statusleistenhöhe zu tief, und unten endete die Liste deutlich über der Tab-Leiste. Zusammen gingen so rund 65–70 dp verloren, auf kleinen Bildschirmen passten sichtbar weniger Meditationen hin. Ursache war dieselbe wie beim Timer-Startbildschirm (android-084): Statusleiste und Systemnavigation wurden zweimal freigehalten. Jetzt sitzt die Kopfzeile direkt unter der Statusleiste, Liste und Suchergebnisse reichen bis an die Tab-Leiste, und ganz nach unten gescrollt bleibt unter der letzten Meditation derselbe Abstand wie auf iOS. Auch der Bearbeiten-Bildschirm einer Meditation hatte oben und unten den doppelten Rand und nutzt jetzt die volle Höhe. Hinweis-Meldungen wie ein Importfehler erscheinen weiterhin über der Tab-Leiste, jetzt direkt darüber. Timer, Einstellungen und Player sehen unverändert aus. iOS war nicht betroffen. (Ticket: android-088)
- **Geführte Meditationen lassen sich auf dem Sperrbildschirm steuern** - Läuft eine geführte Meditation, zeigen der Sperrbildschirm und die Benachrichtigungsleiste jetzt den Titel, die Lehrerin oder den Lehrer, den Fortschritt und einen Play/Pause-Knopf. Als Länge erscheint dabei die gekürzte Länge, wenn ein Wiedergabebereich gesetzt ist, und der Fortschritt beginnt am gewählten Startpunkt. Über den Fortschrittsbalken lässt sich spulen, und die Taste eines Kopfhörers (kabelgebunden oder Bluetooth) pausiert und setzt fort. Endet oder stoppt die Meditation, verschwinden Benachrichtigung und Steuerung wieder. Gebaut war das schon lange, angeschlossen aber nie: Beim Abspielen wurde die Sperrbildschirm-Steuerung nicht gestartet, deshalb erschien bisher gar nichts. Die Wiedergabe läuft jetzt außerdem als Vordergrund-Dienst, wie Android es für Audiowiedergabe vorsieht. Technisch nutzt die Steuerung jetzt Media3 statt der veralteten Kompatibilitätsbibliothek `androidx.media`, die damit entfällt, ebenso die nie genutzten Media3-Bibliotheken für ExoPlayer und Player-Oberfläche. Der Timer ist nicht betroffen. (Ticket: android-094)
- **Meldung, wenn im Timer ein Klang nicht spielt** - Konnte während einer stillen Meditation ein Klang nicht abgespielt werden, blieb es einfach still, ohne jeden Hinweis. Das betraf den Start-, Intervall- und End-Gong, den Hintergrundklang, eine nicht mehr vorhandene eigene Klangkulisse und den Fall, dass die App die Tonwiedergabe gar nicht erst bekam. Jetzt erscheint in jedem dieser Fälle dieselbe ruhige Meldung in der Sprache des Geräts: „Ein Klang konnte nicht abgespielt werden“, während der Meditation unter der Zeitanzeige und nach ihrem Ende auf dem Timer-Startbildschirm. Mit dem Start der nächsten Meditation verschwindet sie; spielt dort wieder ein Klang nicht, erscheint sie erneut. Die technischen Einzelheiten stehen nur im Protokoll der App. Sonst ändert sich nichts: Der Timer läuft weiter, die Wiedergabe der übrigen Klänge bleibt unverändert. Hörproben in den Einstellungen zeigen keine Meldung. iOS verhält sich in denselben Fällen gleich.

### Changed (Android)
- **Build-Werkzeuge auf aktuellem Stand** - Die Android-App wird jetzt mit dem Android Gradle Plugin 9.4.1, Gradle 9.6.0, Kotlin 2.2.10 und KSP 2.3.6 gebaut, Hilt ist auf 2.60.1 angehoben. Kotlin kommt jetzt direkt aus AGP, das separate Kotlin-Android-Plugin entfällt. Die Übergangs-Schalter, die der Upgrade-Assistent gesetzt hatte, sind entfernt, AGP-Standards gelten. Ausnahme sind die beiden R8-Schalter, die Umstellung dort folgt separat (android-090), weil sie die Store-Version verändern kann. Drei Stolperstellen sind dabei behoben: Das alte Hilt-Plugin passte nicht zu KSP 2.3 und brach den Build ab. Gradle 9 lädt die JUnit-Plattform nicht mehr selbst, sie ist jetzt ausdrücklich eingetragen. Und das ktlint-Plugin prüfte ohne das Kotlin-Android-Plugin nur noch die Build-Skripte, nicht mehr den App-Code. Es ist deshalb auf 14.2.0 angehoben, die ktlint-Version selbst bleibt auf 1.0.1 festgeschrieben, damit sich die Stilregeln nicht still ändern. Für Nutzer ändert sich nichts.
- **Store-Version nutzt die R8-Standards von AGP 9** - Die beiden Schalter, die R8 beim AGP-9-Upgrade noch auf dem alten Verhalten hielten (`android.r8.strictFullModeForKeepRules=false`, `android.r8.optimizedResourceShrinking=false`), sind entfernt. AGP 10 hätte sie ohnehin abgeschafft. R8 wertet Code und Ressourcen jetzt gemeinsam aus und entfernt Ressourcen, die nur noch von totem Code genutzt werden. Im Vergleich der Release-Builds fallen ungenutzte Bibliotheks-Ressourcen weg (alte Benachrichtigungs-Vorlagen für Android vor 7, RecyclerView, Media3-UI), dazu einige ungenutzte App-Ressourcen. Alle Klänge, Schriften, Texte und Icons der App bleiben enthalten, zusätzliche Keep-Regeln waren nicht nötig. Die Ressourcentabelle schrumpft um gut 20 %. Für Nutzer ändert sich nichts. (Ticket: android-090)
- **Automatische Abhängigkeits-Updates** - Dependabot schlägt einmal im Monat Updates für die Android-Abhängigkeiten und die GitHub-Actions-Workflows als gebündelte Pull Requests vor. AGP, Kotlin, KSP, Hilt und der Gradle-Wrapper kommen gemeinsam in einem Pull Request, weil sie zueinander passen müssen. iOS, die Fastlane-Gemfiles und die Website werden nicht überwacht. Für Nutzer ändert sich nichts. (Ticket: android-089)
- **Abhängigkeiten aktualisiert** - Die ersten Dependabot-Updates sind übernommen: Kotlin, KSP und Gradle, JUnit 6 und mockito-kotlin 6, AndroidX- und Compose-Bibliotheken sowie die GitHub Actions. Die neuen AndroidX- und Compose-Versionen verlangen compileSdk 37. Die App wird deshalb jetzt gegen Android-API 37 kompiliert. targetSdk bleibt 36, damit das Hochformat auf Tablets und Foldables erhalten bleibt. Für Nutzer ändert sich nichts.

### Fixed (iOS)
- **Geteilte Audiodatei wird beim Importieren gespeichert** - Wer eine Audiodatei über „Teilen“ an Still Moment gab, etwa aus der Dateien-App, sah das Bearbeiten-Blatt. Nach „Importieren“ blieb die Bibliothek aber leer, ohne jede Meldung: Die App hatte die geteilte Datei schon gelöscht, bevor sie in die Bibliothek kopiert wurde. Jetzt bleibt die Datei bis zum Speichern erhalten, und die Meditation steht danach in der Bibliothek. Links, Podcast-Folgen und „Öffnen in“ waren nicht betroffen. Android war nicht betroffen. (Ticket: shared-138)
- **Anruf pausiert die geführte Meditation, auch in der Anzeige** - Unterbrach ein Anruf (oder Siri, ein Wecker) eine laufende geführte Meditation, hielt iOS den Ton an, der Player zeigte aber weiter „spielt“: Die Restzeit stand, der Knopf zeigte Pause, und erst der zweite Tipp setzte die Meditation fort. Die Behandlung von Unterbrechungen war vorhanden, wurde beim Laden einer Meditation aber abgemeldet. Jetzt pausiert die Meditation bei einer Unterbrechung und wird in der App und auf dem Sperrbildschirm als pausiert angezeigt. Kommt der Anruf während Vorbereitung, Start-Gong oder Atempause, beginnt die Meditation nicht mitten im Anruf. Wie es nach der Unterbrechung weitergeht, beschreibt der Eintrag „Geführte Meditation läuft nach einer Unterbrechung von selbst weiter“. Der Timer ist nicht betroffen. (Ticket: ios-065)
- **Ruhige Ansicht bis zum Beginn der geführten Meditation, kein vorzeitiger Start mehr** - Bei einer geführten Meditation mit „Gong zu Beginn“ zeigte der Player schon während Gong und Atempause die Ansicht der laufenden Meditation mit Wellenform, Restzeit und Play-Knopf. Wer dort auf Play tippte, startete die Meditation parallel zum Gong; pausierte man während der Atempause, lief sie danach trotzdem weiter. Spulen in der Wellenform griff ins Leere. Jetzt bleibt der Player bis zum Beginn der Meditation in der ruhigen Ansicht wie während der Vorbereitungszeit: nur der leere Kreis, ohne Zahl, Text und Knopf, keine Wellenform, nichts zum Spulen. Nach Gong und Atempause beginnt die Meditation genau einmal, am Anfang, und erst dann erscheinen Wellenform und Knopf. Mit Vorbereitungszeit gehen Vorbereitung und Gong ohne Zwischenschritt ineinander über. Unterbricht ein Anruf den Gong, bleibt der Player nicht mehr in der ruhigen Ansicht hängen. Ohne Gong und Vorbereitungszeit ändert sich nichts. (Ticket: shared-143)
- **Beim Import gewählte Gongs bleiben erhalten** - Im Bearbeiten-Blatt nach einem Import lassen sich „Gong am Anfang“ und „Gong am Ende“ einschalten und ein Klang wählen. Nach „Importieren“ war davon nichts mehr übrig: Die Meditation landete ohne Gong in der Bibliothek, beim Abspielen blieb es still, und beim erneuten Bearbeiten waren beide Schalter aus. Gespeichert wurden bisher nur Lehrer:in und Name. Jetzt werden die eingeschalteten Gongs und der gewählte Klang zusammen mit der Meditation gespeichert, bei jedem Import-Weg (Plus-Knopf, „Öffnen mit“ und Teilen, Link- und Podcast-Import). Wer beim Import nichts an den Gongs ändert, bekommt die Meditation wie bisher ohne Gong. Android war nicht betroffen. (Ticket: ios-062)
- **Ein Leerzeichen am Ende teilt keine Lehrer:in mehr in zwei Gruppen** - Übernimmt man beim Tippen von Lehrer:in oder Name einen Wortvorschlag der Tastatur, hängt iOS ein Leerzeichen an. Das wurde bisher mitgespeichert: „Tara Brach “ und „Tara Brach“ galten als zwei verschiedene Lehrer:innen, die Bibliothek zeigte zwei Gruppen und die Vorschläge beim Tippen den Namen doppelt. Jetzt entfernt die App Leerzeichen am Anfang und Ende von Lehrer:in und Name beim Speichern, beim Import wie beim Bearbeiten. Leerzeichen innerhalb eines Namens bleiben erhalten. Bereits gespeicherte Angaben bleiben unverändert, bis man die Meditation bearbeitet und eine Änderung speichert. Android entfernt diese Leerzeichen schon bisher. (Ticket: ios-064)
- **Geteilte Adressen ohne Pfad werden übernommen** - Wer eine Adresse ohne Pfad an Still Moment teilte, etwa `https://www.example.com/` oder `https://www.example.com/?id=1`, sah in der Teilen-Ansicht „Fast geschafft“. Beim Öffnen der App passierte dann nichts: kein Ladefenster, keine Meldung, und der Eintrag blieb unsichtbar liegen, auch über 24 Stunden hinaus. Er wurde unter einem Namen abgelegt, den die App beim Nachsehen übersprang. Jetzt behandelt die App solche Adressen wie jeden anderen geteilten Link: Liefert die Adresse eine Aufnahme, wird sie importiert und das Bearbeiten-Blatt erscheint, liegt dort eine Webseite, erscheint „Keine Aufnahme gefunden“. Die Datei heißt dann wie vom Server angegeben, sonst „audio.mp3“ bzw. „audio.m4a“. Werden mehrere solche Adressen geteilt, bevor die App sie übernimmt, gilt die zuletzt geteilte. Android war nicht betroffen. (Ticket: ios-061)
- **Einzahl bei einer Minute** - Stand der Atemkreis auf 1 Minute, stand unter der Zahl trotzdem „MINUTES“ bzw. „MINUTEN“, und VoiceOver sagte „1 minutes“ bzw. „1 Minuten“. Jetzt steht bei 1 Minute „MINUTE“ und VoiceOver sagt „1 minute“ bzw. „1 Minute“; ab 2 Minuten bleibt es bei der Mehrzahl. Die Einheit wechselt sofort mit, wenn man den Kreis verstellt. Die übrigen Minutenangaben, etwa „von 1 Minute“ während der Sitzung, waren schon richtig und bleiben unverändert. (Ticket: shared-140)
- **Einzahl bei einer Sekunde Vorbereitung** - In der letzten Sekunde der Vorbereitungszeit sagte VoiceOver im Timer „Preparation: 1 seconds“ bzw. „Vorbereitung: 1 Sekunden“ und im Player einer geführten Meditation „1 seconds until meditation starts“ bzw. „1 Sekunden bis die Meditation beginnt“. Jetzt heißt es bei 1 Sekunde „1 second“ bzw. „1 Sekunde“, ab 2 Sekunden wie bisher die Mehrzahl. Der übrige Wortlaut bleibt gleich, die sichtbare Zahl im Kreis war nicht betroffen. (Ticket: shared-145)
- **Dauer bleibt neben langem Dateinamen sichtbar** - Unter dem Namen zeigt das Bearbeiten-Blatt den Dateinamen und die Dauer der Aufnahme. War der Dateiname lang, wie bei Vorträgen von audiodharma.org oder Podcast-Folgen üblich, wurde die Zeile am Ende mit „…“ gekürzt, und die Dauer verschwand ganz. Jetzt steht die Datei-Info in einer Zeile, die Dauer wird nie gekürzt und steht direkt hinter dem Dateinamen. Ist der Dateiname zu lang, wird er in der Mitte gekürzt, sodass Anfang und Endung lesbar bleiben (etwa `20260504-David_L…_this_and_that.mp3 · 19:52`). Bei den besonders großen Schriftgrößen für Bedienungshilfen bekommt der Dateiname bis zu drei Zeilen, die Dauer steht darunter. Kurze Dateinamen erscheinen wie bisher vollständig. Angezeigt wird weiterhin die volle Länge der Datei, auch wenn ein Wiedergabe-Bereich gewählt ist. VoiceOver liest den vollständigen Dateinamen zusammen mit der Dauer vor. (Ticket: shared-139)
- **Verständliche Meldung, wenn im Timer ein Klang nicht spielt** - Konnte während einer stillen Meditation ein Klang nicht abgespielt werden, zeigte der Timer eine englische, technische Fehlermeldung, auch auf Deutsch, etwa „Failed to play start sound: …“. Das betraf den Start-, Intervall- und End-Gong, den Hintergrundklang, eine nicht mehr vorhandene eigene Klangkulisse und den Fall, dass sich die Tonwiedergabe gar nicht erst vorbereiten ließ. Jetzt erscheint in jedem dieser Fälle dieselbe ruhige Meldung in der Sprache des Geräts: „Ein Klang konnte nicht abgespielt werden“, während der Meditation und nach ihrem Ende. Mit dem Start der nächsten Meditation verschwindet sie; spielt dort wieder ein Klang nicht, erscheint sie erneut. Die technischen Einzelheiten stehen nur noch im Protokoll der App.

### Changed (iOS)
- **iOS-Release ohne Schritt im Browser** - `make release` reicht die Version mit dem gerade hochgeladenen Build jetzt selbst zur Prüfung bei Apple ein; Build auswählen und „Zur Prüfung einreichen“ in App Store Connect entfallen. Nach Apples Freigabe geht die Version wie bisher sofort an alle. Scheitert das Einreichen, bricht der Befehl ab und nennt den nächsten Schritt. `SKIP_BUILD=1` lädt weiter nur Metadaten und Screenshots hoch. Für Nutzer ändert sich nichts. (Ticket: ios-063)

## [2.6.0] - 2026-10-09

### Added (iOS + Android)
- **Anleitung „So importierst du aus Apple Podcasts“** - Der Podcast-Import begann bisher unsichtbar im Teilen-Menü einer anderen App; wer nicht davon wusste, fand ihn kaum, und auf Android ahnte man nicht einmal, dass Apple Podcasts eine Quelle ist. „Wo finde ich Meditationen?“ zeigt jetzt unter den Kästen für Browser und Dateien einen dritten Kasten „So importierst du aus Apple Podcasts“ mit der Pfeilzeile „Folge → Teilen → Still Moment.“ und einem Podcast-Symbol. Er öffnet eine Anleitung mit drei Schritten: Folge suchen, Folge teilen und Still Moment wählen, in der App fertigstellen. Auf iOS beginnt sie in der App „Podcasts“ und nennt die Bestätigung mit „Fertig“, auf Android beginnt sie bei podcasts.apple.com im Browser, und Still Moment öffnet sich dort von selbst. Darunter steht ruhig der Hinweis, dass sich nur einzelne Folgen übernehmen lassen, keine ganzen Podcasts. Die Einleitung von „Wo finde ich Meditationen?“ spricht jetzt von Webseiten und Podcasts statt nur von Seiten zum Download. Nebenbei sind die Anleitungen für Browser und Dateien korrigiert: Sie verlangten nach dem Teilen noch ein „OK“, das es nicht mehr gibt (iOS bestätigt seit dem neuen Teilen-Fenster mit „Fertig“, Android braucht gar keine Bestätigung), und baten darum, einen „Typ“ anzugeben, den man längst nicht mehr wählen muss. Schritt 3 lautet jetzt überall „… passe die Angaben an, wenn du möchtest.“ (Ticket: shared-133)
- **Schrift-Nachweise in den Einstellungen** - Die App verwendet die Schriften Newsreader (von Production Type) und Geist (von Vercel). Beide stehen unter der SIL Open Font License 1.1, die verlangt, dass ihr Lizenztext mit der App ausgeliefert wird und leicht einsehbar ist. Der Text lag zwar schon in der App, ließ sich aber nirgends öffnen. Unter „Info & Rechtliches“ gibt es jetzt direkt nach „Klang-Nachweise“ den Eintrag „Schrift-Nachweise“ (EN „Font Attributions“). Er nennt beide Schriften mit ihrer Herkunft und zeigt darunter den vollständigen Lizenztext im englischen Original. (Ticket: shared-136)
- **Podcast-Folgen aus Apple Podcasts übernehmen** - Viele gute Meditationen erscheinen als Podcast-Folgen (etwa bei Tara Brach oder „Achtsam" von Deutschlandfunk Nova). Wer in Apple Podcasts eine einzelne Folge teilt und Still Moment wählt, bekommt sie jetzt als Meditation in die Bibliothek: Es erscheint das bekannte Ladefenster, danach der gewohnte Bearbeiten-Dialog mit dem Folgentitel als Titel und dem Autor des Podcasts als Lehrer:in (fehlt der Autor, der Name des Podcasts) — beides lässt sich wie immer korrigieren. Dasselbe funktioniert, wenn ein Apple-Podcasts-Folgenlink aus dem Browser oder einem Messenger geteilt wird. Bisher scheiterten solche Links mit „Keine Aufnahme gefunden", weil sie auf eine Webseite zeigen und nicht auf die Audiodatei. Die App fragt dafür einmalig bei Apple nach, wo die Folge liegt, und lädt die Datei dann direkt beim Anbieter des Podcasts — ohne Kennungen, nur nach dem Teilen. Danach ist die Folge eine ganz normale Meditation und spielt ohne Internet; woher sie stammt, wird nicht gespeichert. Grenze: Apple nennt nur die neuesten Folgen eines Podcasts (meist bis zu 200), ältere lassen sich noch nicht übernehmen. Fehler beantwortet die App mit genau drei Meldungen, je nachdem, was man tun kann: Wer einen ganzen Podcast statt einer Folge teilt, wird gebeten, eine einzelne Folge zu teilen; ohne Verbindung (oder wenn Apple gerade überlastet ist) heißt es „Gerade nicht erreichbar" mit der Möglichkeit, es erneut zu versuchen; alles andere — eine ältere, kostenpflichtige oder Video-Folge, eine verschwundene Datei — endet mit „Diese Folge kann leider nicht übernommen werden". „Erneut versuchen" erscheint nur noch dort, wo ein neuer Versuch etwas ändern kann. Abbrechen im Ladefenster stoppt auch die Suche nach der Folge und hinterlässt keine halb geladenen Dateien. (Ticket: shared-128)
- **App bewerten und Schreib uns** - Wer die App mag oder etwas loswerden möchte, fand dafür bisher in der App keinen Weg; die Kontaktadresse stand nur auf der Website. Die Einstellungen haben jetzt einen eigenen Abschnitt „Rückmeldung" (EN „Feedback") zwischen „Geführte Meditationen" und „Info & Rechtliches" mit zwei Einträgen: „App bewerten" mit dem Untertitel „Damit andere Still Moment finden" und „Schreib uns" mit dem Untertitel „Ideen, Wünsche oder einfach ein Gruß". „App bewerten" öffnet die Seite von Still Moment im App Store bzw. bei Google Play direkt dort, wo man eine Bewertung schreibt (auf Android ohne Play-Store-App die Webseite). „Schreib uns" öffnet eine neue Mail an hello@stillmoment.app mit dem Betreff „Still Moment"; im Text stehen App-Version und Betriebssystem, sichtbar und vor dem Senden löschbar. Ist kein Mail-Programm eingerichtet, zeigt die App die Adresse und bietet „Adresse kopieren" an. Die App fragt nie von sich aus nach einer Bewertung, und es gibt kein Formular und keinen Feedback-Dienst: Was jemand schreibt und von welcher Adresse, entscheidet die Person selbst. (Tickets: shared-134, shared-135)

### Changed (iOS + Android)
- **Quellenliste: Lehrer:innen vorne, alle Sprachen sichtbar** - In „Wo finde ich Meditationen?" sah man bisher nur die Quellen der eigenen Sprache. Wer Deutsch eingestellt hatte, erfuhr nicht, dass es gute englische Quellen gibt, und umgekehrt. Außerdem stand die Person hinter einer Quelle oft nur im „Von …" am Ende der Beschreibung, dabei wählt man Meditationen meist nach der Lehrerin oder dem Lehrer. Jetzt zeigt jede Quelle untereinander den Namen (z.B. „Kirsten Tofahrn"), das Angebot, wenn es einen eigenen Namen hat („Zentrum für Achtsamkeit Köln"), eine kurze Beschreibung in der Sprache der Quelle und die Adresse. Die Quellen der eigenen Sprache stehen aufgeklappt oben, jede andere Sprache folgt als Zeile wie „Auch auf Englisch · 4 weitere Quellen" bzw. „Also in German · 4 more sources", die sich per Tippen auf- und zuklappen lässt. Wer die App in einer anderen Sprache als Deutsch nutzt, sieht wie bisher die englischen Quellen zuerst. Melissa Gein verweist jetzt auf ihren Podcast „Einfach meditieren" bei Apple Podcasts (iOS öffnet die App Podcasts, Android den Browser). Screenreader lesen jede Quelle in der angezeigten Reihenfolge vor und kündigen die Sprach-Zeile als Knopf mit „eingeklappt" bzw. „aufgeklappt" an; der Hinweis zu einer Quelle lautet jetzt „Öffnet außerhalb der App" statt „Quelle im Browser öffnen". (Ticket: shared-137)
- **Klarere Meldung, wenn beim Import über einen Link die Verbindung fehlt** - Scheiterte das Laden einer Meditation über einen Link an fehlendem Internet, hieß es bisher nur „Download fehlgeschlagen", auf iOS und Android zudem mit unterschiedlichem Text. Jetzt erscheint auf beiden Plattformen „Gerade nicht erreichbar — Bitte prüfe deine Internetverbindung und versuche es später erneut." mit „Erneut versuchen" und „Abbrechen". Andere Fehler beim Link-Import melden sich wie bisher. Auf iOS ist dabei ein Fehler behoben: „Erneut versuchen" tat dort bisher gar nichts, weil der geteilte Link nach dem ersten Versuch bereits verworfen war — jetzt wird wirklich neu geladen. Ebenfalls auf iOS bietet die Meldung, wenn der geteilte Inhalt gar nicht erst vorbereitet werden konnte, nur noch „Schließen" an, weil ein erneuter Versuch dort nie hilft. Und lange Aufnahmen werden auf iOS jetzt direkt in eine Datei geladen statt zuerst komplett in den Arbeitsspeicher — wichtig für Podcast-Folgen von zwei Stunden und mehr. (Ticket: shared-128)
- **Timer startet mit rundem Play-Knopf** - Der beschriftete „Beginnen"-Knopf auf dem Timer-Startbildschirm ist einem runden Knopf gewichen, der nur noch das Play-Zeichen zeigt. Der Bildschirm wird dadurch ruhiger, und eine Meditation beginnt jetzt überall in der App auf dieselbe Weise — in der Bibliothek führt bereits ein runder Play-Knopf in derselben Farbgebung zur Meditation. Der Knopf ist deutlich größer als das Bibliotheks-Pendant und sitzt frei über der Tab-Leiste. Für VoiceOver und TalkBack ändert sich nichts: Er wird weiterhin als „Meditation starten" angesagt. Der „Fertig"-Knopf auf dem Danke-Screen behält seine bisherige Form. (Ticket: shared-126)
- **Datenschutzerklärung beschreibt ehrlich, wann die App ins Internet geht** - Datenschutzerklärung, Store-Texte, Support-Seite und README versprachen bisher „100% offline — kein Internet erforderlich" und „sendet keine Daten an externe Server". Seit es den Import über einen Link gibt, stimmt das nicht mehr ganz: Dabei lädt die App die Datei direkt beim Anbieter herunter, der wie bei jedem Download die IP-Adresse sieht. Die Texte sagen jetzt genau das: Meditieren (Timer, Klänge, Bibliothek) funktioniert vollständig ohne Internet; online geht die App nur, wenn man selbst eine Aufnahme über einen Link importiert. Für den kommenden Podcast-Import ist bereits beschrieben, dass die App dann zusätzlich bei Apple nachfragt, wo eine geteilte Folge zu finden ist. Am eigentlichen Versprechen ändert sich nichts: keine Datensammlung, kein Tracking, keine eigenen Server, keine Kennungen, keine Verbindung ohne eigenes Zutun. Der Abschnitt zum Dateizugriff nennt jetzt alle drei Importwege, und ein Widerspruch ist bereinigt (dort hiess es, Dateien würden „niemals kopiert" — tatsächlich legt die App eine Kopie für die Offline-Wiedergabe ab). Die App selbst ist unverändert. (Ticket: shared-127)

- **iOS und Android nehmen beim Import über einen Link dieselben Dateien an** - Beim Laden einer Meditation über einen geteilten Link oder aus Apple Podcasts entscheidet die App anhand des Dateityps, den der Server meldet, ob es sich um eine passende Audiodatei handelt. Bisher urteilten iOS und Android dabei unterschiedlich: iOS nahm jeden Audio-Typ an, Android nur eine feste Liste. Eine echte MP3, die ein Server etwa als `audio/x-mpeg` meldet, landete deshalb auf iOS in der Bibliothek, auf Android nicht. Umgekehrt lud iOS zum Beispiel eine Ogg-Datei vollständig herunter, legte sie als MP3 ab und scheiterte erst danach mit einer allgemeinen Fehlermeldung. Jetzt gilt auf beiden Plattformen dieselbe Liste (MP3- und M4A-Typen in ihren gängigen Schreibweisen sowie der allgemeine Typ für Binärdateien). Meldet der Server keinen Typ, wird die Datei wie bisher angenommen. Wiedergabelisten wie `audio/mpegurl`, die nur ähnlich heißen wie eine MP3, werden abgelehnt. Eine unpassende Datei erkennt jetzt auch iOS, sobald der Server antwortet, also bevor sie geladen ist. Es erscheint die gewohnte Meldung des jeweiligen Wegs: beim Link-Import „Keine Aufnahme gefunden“, beim Podcast-Import „Diese Folge kann leider nicht übernommen werden“. **Hinweis:** iOS ist damit etwas strenger. Dateien in anderen Formaten (etwa AAC oder WAV), die dort bisher zufällig durchrutschten, werden jetzt wie auf Android abgelehnt. (Ticket: shared-131)

### Changed (iOS)
- **Ruhige Bestätigung nach dem Teilen** - Wer eine Aufnahme oder einen Link an Still Moment teilt, sah danach bisher einen gewöhnlichen iOS-Hinweis „In Still Moment gespeichert" mit „OK". Jetzt füllt sich das Teilen-Fenster mit dem dunklen Hintergrund der App; in der Mitte stehen App-Symbol und „Still Moment", darunter „Fast geschafft" und der Satz „Öffne Still Moment, um die Aufnahme in deine Bibliothek zu übernehmen." — in den Schriften und Farben der App und mit genau einem Knopf „Fertig". Der neue Titel ist ehrlicher: In der Bibliothek liegt die Aufnahme erst, wenn die App geöffnet wird. Die Bestätigung ist immer dunkel, unabhängig von Gerät und Darstellungs-Einstellung, und sieht auf allen iOS-Versionen gleich aus. Fälle, in denen sich das Teilen bisher kommentarlos schloss, bekommen jetzt eine kurze Meldung im selben Stil: eine Audiodatei in einem anderen Format als MP3 oder M4A („Dieses Dateiformat wird nicht unterstützt"), ein Link, der keine Webadresse ist, etwa eine E-Mail-Adresse („Kein Link gefunden"), und ein Inhalt, mit dem sich nichts anfangen lässt („Import fehlgeschlagen"). Eine nicht unterstützte Datei wird dabei gar nicht erst zwischengespeichert. Größere Schrift und „Fett gedruckter Text" werden berücksichtigt; passt der Text nicht mehr auf den Bildschirm, lässt er sich scrollen. Herunterwischen beendet das Teilen wie gewohnt; was bereits übernommen war, holt die App beim nächsten Öffnen trotzdem ab. Android ist nicht betroffen — dort öffnet sich beim Teilen direkt die App. (Ticket: ios-059)

### Fixed (iOS)
- **Bearbeiten-Dialog öffnet sich beim ersten Import, egal in welchem Tab die App stand** - Wer eine Podcast-Folge, einen Link oder eine Audiodatei an Still Moment teilte oder mit Still Moment öffnete, während die App im Timer- oder Einstellungen-Tab stand, sah zwar den Wechsel in die Bibliothek, aber der Bearbeiten-Dialog mit Titel und Lehrer:in erschien nicht. Der Import war damit verloren, erst ein zweites Teilen klappte. Betroffen war jeder Import, solange die Bibliothek seit dem Start der App noch nicht angezeigt worden war, also auch, wenn das Teilen die App erst startete. Jetzt übernimmt die Bibliothek einen solchen Import, sobald sie erscheint, und öffnet den Dialog genau einmal: Nach Speichern oder Abbrechen erscheint er beim nächsten Wechsel in die Bibliothek nicht erneut. Android war nicht betroffen. (Ticket: ios-060)
- **Import über einen Link von Anchor bzw. Spotify for Creators klappt** - Viele kleine Podcasts liegen beim kostenlosen Hoster Anchor (heute „Spotify for Creators"). Dessen Audioadressen tragen die eigentliche Adresse der Datei verschlüsselt am Ende. iOS machte daraus einen Dateinamen mit Schrägstrichen, konnte die fertig geladene Datei nicht ablegen und meldete einen Fehler — beim Podcast-Import „Diese Folge kann leider nicht übernommen werden", beim Link-Import „Download fehlgeschlagen". Jetzt wird nur der letzte Teil als Dateiname verwendet. Android war nicht betroffen. (Ticket: shared-128)
- **Doppelter Import ist kein „Fehler" mehr** - Wer eine Aufnahme teilt, die schon in der Bibliothek liegt, sah bisher eine Meldung mit dem Titel „Fehler". Dabei ist nichts schiefgegangen — die Aufnahme ist ja schon da. Der Titel lautet jetzt „Schon da", der Text darunter bleibt. Android zeigt diesen Hinweis ohnehin ohne Titel. (Ticket: shared-128)
- **Die letzte Meditation in der Bibliothek bleibt lesbar** - Wer in der Bibliothek ganz nach unten scrollte, konnte die unterste Meditation kaum noch entziffern: Titel und Dauer verblassten in einem weichen Verlauf, der zur Tab-Leiste hin aufhellt. Dieser Verlauf gehört dort hin — er trennt die Liste sanft von der schwebenden Leiste, statt den Inhalt hart abzuschneiden. Er war auf iOS allerdings deutlich zu groß geraten: Statt eines schmalen Streifens am unteren Rand nahm er einen festen Anteil der gesamten Bildschirmhöhe ein und wuchs damit auf großen Geräten auf mehr als eine ganze Listenzeile an. Dazu kam, dass die Liste unmittelbar an der Bildschirmkante endete — die letzte Meditation liess sich also nicht einmal durch Weiterscrollen aus dem Verlauf herausschieben und lag zusätzlich zur Hälfte hinter der Tab-Leiste. Der Verlauf ist jetzt auf einen schmalen Streifen am unteren Rand begrenzt, und unter der Liste sitzt genug Freiraum, dass der letzte Eintrag vollständig über der Leiste zu stehen kommt. Das gilt für die Meditationsliste wie für die Trefferliste der Suche. Die Android-Fassung war von beidem nie betroffen und bleibt unverändert. (Ticket: ios-052)

### Fixed (iOS + Android)
- **Danke-Screen erscheint nicht mehr unerwartet beim App-Start** - Wer eine geführte Meditation zu Ende gehört, den Danke-Screen weggetippt und die App später wieder geöffnet hat, sah den Danke-Screen erneut — obwohl die letzte Sitzung längst abgeschlossen war. Ursache war der Merker, mit dem sich die App erinnert, dass eine Meditation natürlich geendet hat. Er existiert für den Standardfall „Meditation starten, Telefon weglegen": Beendet das Betriebssystem die App bei gesperrtem Bildschirm, erscheint der Danke-Screen beim nächsten Öffnen trotzdem. Gelöscht wurde dieser Merker bisher nur an zwei Stellen — beim Wegtippen des Danke-Screens direkt nach einem App-Start und beim Starten einer neuen Meditation —, nicht aber beim Wegtippen des Danke-Screens im Player selbst. Er blieb also liegen und holte den Screen später zurück. Jetzt löscht jeder Weg aus dem Player den Merker: Danke-Screen wegtippen, Schließen-Knopf, Start einer neuen Meditation und ein Datei-Import, der die Sitzung unterbricht (teilt man eine MP3 in die App, während der Danke-Screen offen steht, ist er damit erledigt). Der eigentliche Zweck bleibt unverändert erhalten. (Ticket: shared-080)
- **Mehrfaches Teilen an Still Moment führt nie zu einer Fehlermeldung** - Wer denselben Link oder dieselbe Audiodatei zweimal hintereinander an Still Moment teilte — etwa versehentlich doppelt getippt —, sah auf iOS beim zweiten Mal „Import fehlgeschlagen", obwohl der erste Import ganz normal weiterlief. Dasselbe passierte bei zwei verschiedenen Adressen mit gleichem Ende, wie sie audiodharma.org verwendet (`…/talks/25401/download` und `…/talks/25402/download`). Jetzt gilt auf beiden Plattformen dieselbe Regel: Der zuletzt geteilte Eintrag wird importiert, frühere, noch nicht übernommene entfallen; derselbe Link oder dieselbe Datei, mehrfach geteilt, ergibt genau einen Import. Auf iOS ersetzt das Teilen-Fenster dazu einen gleichnamigen wartenden Eintrag, und zwar so, dass die App nie einen halben oder gar keinen Eintrag vorfindet. Außerdem meldet es jetzt ehrlich einen Fehler, wenn eine geteilte Datei nicht korrekt abgelegt werden konnte — bisher konnte sie dann still verschwinden, obwohl „Fast geschafft" erschien. Auf Android startete jedes Teilen aus Chrome bisher ein eigenes App-Fenster mit eigenem Download; jetzt landet jedes Teilen in der einen laufenden App, ein neuer Link löst einen noch ladenden sauber ab, und „Abbrechen" wirkt auch danach. Ein Wechsel von Dunkelmodus oder Schriftgröße während des Ladens unterbricht den Import nicht mehr und holt keinen früher geteilten Link zurück. „Schon da", die bekannten Fehlermeldungen und „Erneut versuchen" bleiben unverändert. (Ticket: shared-132)
- **Alle Vorträge von audiodharma.org lassen sich importieren** - Manche Vorträge liefert audiodharma.org mit dem allgemeinen Dateityp `binary/octet-stream` aus, den Speicherdienste setzen, wenn beim Hochladen kein Typ angegeben wurde. iOS und Android lehnten solche Vorträge bisher mit „Keine Aufnahme gefunden" ab, obwohl dort eine MP3 liegt. Der Typ wird jetzt wie der bereits erlaubte allgemeine Binär-Typ angenommen, beim Link- und beim Podcast-Import. (Ticket: shared-132)

### Changed (Android)
- **Kleinere App durch vollständige Code-Optimierung** - Google Play meldete, dass der App-Code kaum optimiert, verkleinert und verschleiert wird (je 14 %, Schwelle 25 %), was Sichtbarkeit und Veröffentlichung im Store beeinträchtigen kann. Ursache waren pauschale Ausnahmen in `proguard-rules.pro`, die Compose und Hilt komplett von der Optimierung durch R8 ausnahmen. Beide Bibliotheken bringen ihre eigenen Regeln mit, die Ausnahmen sind entfernt. Der Programmcode im App-Bundle schrumpft dadurch von 19,8 MB auf 3,2 MB. Am Verhalten der App ändert sich nichts.

### Fixed (Android)
- **Timer-Startbildschirm passt auch auf kleine Telefone** - Auf kleineren Android-Telefonen (etwa 360×740 dp und kleiner) passte der Timer-Startbildschirm nicht auf den Bildschirm: Die Einstellungsliste wurde unten abgeschnitten, und der runde Start-Knopf war gar nicht zu sehen — eine stille Meditation ließ sich dort nicht beginnen. Ein Teil der Höhe ging verloren, weil der Bildschirm Statusleiste und Systemnavigation doppelt freihielt. Jetzt sind Überschrift, Atemkreis, alle vier Einstellungen und der Start-Knopf auch bei 360×640 dp vollständig sichtbar und bedienbar, ohne Scrollen und ohne dass die Tab-Leiste etwas verdeckt. Auf sehr knappen Bildschirmen wird dafür nur der Atemkreis kleiner; die Einstellungszeilen behalten ihre gewohnte Größe. Die Abstände verteilen sich wie auf iOS gleichmäßig zwischen Atemkreis, Liste, Knopf und Tab-Leiste, und der Start-Knopf wird unten nicht mehr abgedunkelt. Auf üblichen Telefonen wie dem Pixel 8 sieht der Bildschirm fast unverändert aus. (Ticket: android-084)
- **Vorbereitungszeit in den Einstellungen wieder mit Überschrift** - Im Abschnitt „Geführte Meditationen" stand neben dem Schalter nur ein kleiner grauer Satz, die Überschrift „Vorbereitungszeit" fehlte. Jetzt zeigt die Zeile wie auf iOS den Titel „Vorbereitungszeit" und darunter „Zeit zum Einstimmen, bevor die Meditation beginnt" (EN „Preparation Time" / „Time to settle before the meditation starts"). Schalter und Auswahl der Dauer funktionieren wie bisher. (Ticket: android-085)

## [2.5.0] - 2026-08-01

### Added (iOS + Android)
- **Filter nach Dauer in der Bibliothek** - Wer acht Minuten Zeit hat, muss nicht mehr an halbstündigen Meditationen vorbeiscrollen. Unter dem Suchfeld sitzt jetzt eine Zeile mit fünf festen Stufen: „Alle", „bis 5 Min", „5–15 Min", „15–30 Min" und „über 30 Min" — Einzelauswahl, die aktive Stufe ist hervorgehoben, erneutes Antippen kehrt zu „Alle" zurück. Gefiltert wird die Dauer, die in der Liste steht: eine lange Aufnahme mit gesetztem Wiedergabe-Bereich fällt in die Stufe ihrer zugeschnittenen Länge. Stufen, für die es keine Meditation gibt, bleiben sichtbar, aber blass und reagieren nicht — so ändert die Zeile ihre Breite nie, und man sieht auf einen Blick, was die Bibliothek überhaupt hergibt. Bei gesetztem Filter entfällt die Gruppierung nach Lehrer:in: eine flache Liste, in der Lehrer:in und Dauer gemeinsam in der Unterzeile stehen, darüber eine Zählzeile im Format „2 von 7 Meditationen" (grammatisch korrekt auch bei genau einer). Diese Zeile ersetzt die bisherige „%d Treffer"-Zeile der Suche — Suche und Filter zählen ab jetzt gleich. Sobald das Suchfeld benutzt wird, weicht die volle Stufenzeile einem einzelnen Chip mit ✕, der den gesetzten Filter weiter anzeigt; Antippen entfernt ihn. Das ist der Kern: Suche und Filter wirken zusammen, und der Chip erklärt jederzeit, *warum* eine erwartete Meditation fehlt — auch während die Suchhistorie angezeigt wird. Ohne gesetzten Filter erscheint kein Chip, die Trefferliste erhält die volle Höhe. „Abbrechen" verwirft den Suchtext, behält aber den Filter und holt die volle Stufenzeile zurück. Liefern Suche und Filter gemeinsam nichts, nennt der Text beide Ursachen — den Suchbegriff und die Dauer-Stufe — und ein einzelner Tap auf „Filter zurücksetzen" räumt beides ab. Der Filter überlebt einen Ausflug in den Player (wer nach kurzen Meditationen filtert, eine hört und zurückkommt, findet seinen Filter wieder) und fällt nur beim Wechsel auf einen anderen Tab. Bei leerer Bibliothek erscheint keine Filterzeile. Die Zeile ist horizontal scrollbar, damit alle fünf Stufen auch bei großen Schriftgrößen erreichbar bleiben; jede Stufe meldet Screenreadern ihren Auswahl-Zustand, blasse Stufen werden als nicht verfügbar angesagt. Sortierung ist bewusst nicht Teil dieses Tickets. (Ticket: shared-081)

### Changed (iOS + Android)
- **Dunkle Darstellung ist jetzt der Standard** - Wer die App neu installiert, erlebt sie ab jetzt in der dunklen Darstellung — auch dann, wenn das Gerät auf helle Darstellung eingestellt ist. Bisher folgte die App beim ersten Start der Systemeinstellung. Die dunkle Variante trägt die Ruhe, um die es in dieser App geht, ist abends augenschonend und ist das Bild, mit dem die App im Store gezeigt wird; wer beim ersten Start in der hellen Variante landete, sah eine andere App als die beworbene. An der Wahlmöglichkeit ändert sich nichts: „System", „Hell" und „Dunkel" stehen unverändert in den Einstellungen und wirken sofort. Eine selbst getroffene Auswahl bleibt nach einem Neustart erhalten und gewinnt weiterhin gegen den Standardwert — der Standard greift ausschliesslich, solange nie etwas ausgewählt wurde. **Hinweis für bestehende Nutzer:** Wer die Darstellung nie selbst gewählt hat, wechselt mit diesem Update in die dunkle Darstellung, auch bei einem hell eingestellten Gerät. Das ist bewusst so entschieden — eine Neuinstallation lässt sich nicht verlässlich von einem Update unterscheiden, und der Weg zurück ist ein einzelner Tap: Einstellungen → Darstellung → „System" oder „Hell". Wer die Darstellung schon einmal selbst gesetzt hat, merkt von der Umstellung nichts. (Ticket: shared-122)

### Changed (Android)
- **App zielt auf Android 16** - Die Android-App wird jetzt gegen Android 16 gebaut und zielt auf Android 16 (`compileSdk`/`targetSdk` 35 → 36). Das ist eine Anforderung von Google Play: Ab dem 31. August 2026 haette sich mit dem alten Stand kein App-Update mehr veroeffentlichen lassen — auch kein Bugfix. Fuer Nutzer aendert sich nichts Sichtbares: Die App bleibt im Hochformat, Zurueck-Navigation, Wiedergabe bei gesperrtem Display, Gong-Zeitpunkte und der Datei-Import verhalten sich unveraendert. Damit das Hochformat auch auf Tablets und aufgefalteten Foldables erhalten bleibt, ist ein offizieller Opt-out im Manifest gesetzt (`android.window.PROPERTY_COMPAT_ALLOW_RESTRICTED_RESIZABILITY`) — Android 16 ignoriert die Hochformat-Festlegung auf Displays ab 600dp Breite sonst. **Dieser Opt-out wirkt nur bis Target-API 36; ab Target-API 37 entfernt Android die Moeglichkeit.** Der naechste Pflicht-Bump braucht deshalb echte adaptive Querformat-Layouts — bewusst nicht Teil dieses Tickets. Die Google-Play-Anforderung zur 16-KB-Speicherseitengroesse ist geprueft und erfuellt: Alle vier mitgelieferten 64-Bit-Bibliotheken sind 16-KB-ausgerichtet. Nebenbei mussten die Test-Bibliotheken angehoben werden (Espresso 3.6.1 → 3.7.0, Test-Runner und JUnit-Erweiterung passend dazu), weil aeltere Espresso-Versionen auf Android 16 gar nicht mehr starten. (Ticket: android-081)

## [2.4.0] - 2026-06-19

### Added (iOS)
- **Wellenform-Player „Tonkopf"** - Der Wiedergabe-Screen einer gefuehrten Meditation zeigt jetzt die echte Wellenform der Aufnahme statt des Atemkreises: Die Welle scrollt an einer feststehenden, leuchtenden Jetzt-Linie in der Bildschirmmitte vorbei — Vergangenes links in Kupfer, Kommendes rechts blass (sichtbares Fenster ca. ±30 Sekunden). Gespult wird durch direktes Ziehen der Welle (links = vor, rechts = zurueck); beim Greifen pausiert die Wiedergabe, beim Loslassen laeuft sie weiter, und waehrenddessen zeigt die Mitte die genaue Position. Eine dezente Zeile darunter zaehlt die Restzeit herunter („Noch 17:08", mit Sonderzustaenden „Pausiert" und „Beendet"), eine Mini-Uebersicht der ganzen Spur zeigt den Gesamtfortschritt und springt beim Antippen oder Ziehen an die gewuenschte Stelle. Bei gesetztem Zuschnitt beziehen sich Position, Restzeit und Gesamtlaenge auf den hoerbaren Bereich. Die bisherigen −10s/+10s-Tasten entfallen. Vorbereitungszeit und Start-/End-Gongs verhalten sich unveraendert. (Ticket: shared-109)
- **Zoom in die Wellenform des Trim-Editors** - Bei langen Aufnahmen entspricht eine Sekunde auf der Spur nur Bruchteilen eines Punkts — sekundengenaues Ziehen war bisher nur ueber −1s/+1s moeglich. Jetzt zoomt ein Tipp auf die Karte "Anfang" bzw. "Ende" auf ein Fenster um die Marke (ca. 18 % der Dateidauer, mindestens 2 Minuten), in dem sich die Marke praezise ziehen laesst; die Wellenform zeigt dabei echte zusaetzliche Details statt breit gezogener Balken, und die Zeitachse zeigt die Fenstergrenzen. Nach dem Loslassen oder Nudgen rueckt das Fenster die Marke wieder in den Blick. Ein schmaler Gesamtstreifen (Minimap) ueber der Spur zeigt die ganze Datei mit Bereich, Marken, Abspielposition und Fensterrahmen — Ziehen oder Tippen verschiebt den Ausschnitt. Liegt eine Marke ausserhalb des Fensters, erscheint am naeheren Spurrand ein antippbarer Hinweis-Chip (z. B. "Ende 19:05 ›"), der dorthin springt. "Ganze Datei" zoomt zurueck zur Uebersicht, ohne die Marken zu veraendern. Bei kurzen Dateien (bis 2 Minuten) aendert sich nichts — es gibt schlicht keinen Zoom. (Ticket: shared-108)
- **Wellenform-Editor fuer den Wiedergabe-Bereich** - Die mm:ss-Textfelder zum Setzen von Anfang und Ende einer Meditation (shared-105) sind durch eine sichtbare Karte "Wiedergabe-Bereich" im Edit-Sheet ersetzt. Ungetrimmt zeigt sie "Ganze Datei · {Dauer}" und einen "Bereich waehlen"-Hinweis; ein Tipp oeffnet einen Vollbild-Editor mit der Wellenform der Aufnahme. Dort heben sich dichte Sprach-Bloecke (Einleitung, Schlussworte) sichtbar von der stillen Meditation ab — man zieht zwei Griffe direkt an die Kante, statt sich blind durch die Zeit zu hoeren. Der grosse Zeit-Readout und die "Anfang"/"Ende"-Karten zeigen den aktiven Punkt; Ziehen setzt ihn live (mitlaufende Zeit-Blase), Loslassen spielt eine kurze Vorschau innerhalb des hoerbaren Bereichs (beim Anfang: die ersten Sekunden ab der Marke, beim Ende: die letzten Sekunden bis zur Marke — nie den abgeschnittenen Teil), und −1s/+1s justieren auf die Sekunde genau. Die Abspielposition hat einen eigenen Griff in Salbeigruen in der oberen Haelfte der Wellenform — bewusst eine andere Farbe und Zone als die kupferfarbenen Anfang/Ende-Griffe in der unteren Haelfte, damit sich die drei ziehbaren Punkte auf der schmalen Timeline nie in die Quere kommen: Ziehen oben bewegt die Abspielposition, Ziehen unten die gewaehlte Marke, und liegen Anfang und Ende uebereinander, greift immer die per Karte gewaehlte — nie versehentlich die falsche. Ein Play/Pause-Knopf hoert ab der Abspielposition durchgehend vor. Zwischen Anfang und Ende bleibt ein Mindestabstand von 25 Sekunden; "Ganze Datei verwenden" setzt auf den vollen Bereich zurueck. "Zurueck" uebernimmt die Auswahl in den Meditation-Editor (ist der Bereich praktisch die ganze Datei, wird kein Zuschnitt gespeichert); gespeichert oder verworfen wird ueber den aeusseren Editor (siehe shared-112). Im Edit-Sheet zeigt die Karte bei gesetztem Zuschnitt eine statische Mini-Wellenform mit hervorgehobenem Bereich, den Zeitraum und einen Textlink "Zuschnitt entfernen". Die Wellenform wird beim Import im Hintergrund vorberechnet und gecacht (der Import bleibt unveraendert schnell); fehlt sie bei Bestands-Meditationen nach einem Update, wird sie beim ersten Oeffnen einmalig berechnet (kurzer Ladezustand). Schlaegt die Dekodierung fehl, zeigt der Editor statt Balken eine schlichte Linie — die Funktion bleibt voll erhalten. Die Audiodatei selbst bleibt unveraendert (nicht-destruktiv, wie shared-105). (Ticket: shared-107)
- **Start- und End-Gong pro Meditation** - Im Edit-Sheet einer Meditation gibt es jetzt zwei unabhaengige Schalter "Gong am Anfang" und "Gong am Ende" (Standard: beide aus). Bei aktiviertem Start-Gong rahmt ein Gong den Beginn rituell — wie beim Meditationstimer: Beim Start spielt der Gong vollstaendig aus, gefolgt von einer kurzen Atempause (2 s), erst dann beginnt das Audio; mit konfigurierter Vorbereitungszeit spielt der Gong nach dem Countdown. Bei aktiviertem End-Gong klingt am Ende der Wiedergabe (Trim-Endpunkt aus shared-105 oder Dateiende) der End-Gong vollstaendig aus, bevor die Audio-Session freigegeben wird — auch bei gesperrtem Bildschirm (die Session bleibt aktiv, bis der Gong fertig ist; Praezedenzfall Lock-Screen-Gong-Bug). Der Gong-Klang ist pro Meditation waehlbar und gilt fuer beide Gongs: Sobald mindestens ein Schalter aktiv ist, erscheinen darunter dieselben vier Gong-Klaenge wie beim Timer (bewusst ohne Vibrations-Option); ein Tipp waehlt den Klang aus und spielt ihn zur Probe an. Die Auswahl ist unabhaengig von den Timer-Einstellungen — ein spaeter geaenderter Timer-Gong beeinflusst die Meditation nicht; nur die Lautstaerke folgt weiterhin der Gong-Lautstaerke des Timers. Resume nach Pause und Neustart nach Abschluss spielen keinen erneuten Start-Gong — der Gong markiert nur den Sitzungsbeginn. Die Einstellungen werden pro Meditation gespeichert und bleiben nach App-Neustart erhalten; bestehende Eintraege spielen unveraendert ohne Gong. Technisch: eigener kleiner `MeditationGongPlayer` (statt AudioService-Mitbenutzung, die Conflict-Handler und Keep-Alive doppelt registrieren wuerde); der Start-Ablauf nutzt die vorhandene Silent-Audio-Infrastruktur des Countdowns inklusive atomarer Transition, damit iOS die App bei gesperrtem Bildschirm nie suspendiert. (Ticket: shared-106)
- **Trim-Punkte fuer gefuehrte Meditationen — Einleitung und Schlussworte ueberspringen** - Viele Audio-Aufnahmen beginnen mit einer Anmoderation oder enden mit Schlussworten (teils Kurs-Werbung), die man nicht bei jeder Meditation hoeren will. Im Edit-Sheet einer Meditation gibt es jetzt zwei optionale Zeitfelder "Beginnen bei" und "Beenden bei" (Eingabe als m:ss, h:mm:ss oder ganze Minuten; leeres Feld = kein Trim). Die Wiedergabe startet dann am gesetzten Anfang und endet am gesetzten Ende — inklusive regulaerem Abschluss-Screen, auch bei gesperrtem Bildschirm (AVPlayer-Boundary-Observer statt UI-Polling). Die Datei selbst bleibt unveraendert (nicht-destruktiv); Werte sind jederzeit aender- oder loeschbar. Neben jedem Feld sitzt ein "Ab hier anhoeren"-Button, der die Aufnahme an der eingegebenen Stelle vorspielt (beim Endpunkt: die letzten 10 Sekunden davor, damit die Schnittstelle pruefbar ist) — nur im Edit-Modus, nicht beim Import. Ungueltige Eingaben (Anfang nach Ende, Punkt ausserhalb der Aufnahme, unlesbarer Text) zeigen einen Hinweis und deaktivieren Speichern. Bibliothek und Player zeigen die effektive (getrimmte) Dauer — das ist die Zeit, die man tatsaechlich meditiert; der Datei-Footer im Edit-Sheet zeigt weiterhin die volle Dateilaenge als Referenz. Skip ±10s im Player, ±15s und Scrubbing auf dem Lock Screen bleiben innerhalb des getrimmten Bereichs; die Lock-Screen-Anzeige rechnet Position und Dauer relativ zum Bereich. Neustart nach Abschluss beginnt wieder am Trim-Anfang, nicht bei der Anmoderation. Bestehende Meditationen ohne Trim-Punkte spielen unveraendert. Bewusst minimales UI — ein verfeinertes Auswahl-UI (z.B. Slider mit zwei Reglern) folgt ggf. als eigenes Ticket. (Ticket: shared-105)

### Added (Android)
- **Wellenform-Player „Tonkopf"** - Analog zu iOS shared-109: Der Wiedergabe-Screen einer gefuehrten Meditation zeigt in der Hauptphase jetzt die echte Wellenform der Aufnahme statt des Atemkreises. Die Welle scrollt an einer feststehenden, leuchtenden Jetzt-Linie in der Bildschirmmitte vorbei — Vergangenes links in Kupfer, Kommendes rechts blass (sichtbares Fenster ca. ±30 Sekunden, mit weichem Ausblenden an den Raendern). Gespult wird durch direktes Ziehen der Welle (links = vor, rechts = zurueck); beim Greifen pausiert die Wiedergabe, beim Loslassen laeuft sie ab der neuen Stelle weiter, und waehrenddessen zeigt die Mitte gross die Position als „Position von Gesamtlaenge". Eine dezente Eyebrow-Zeile darunter zaehlt die Restzeit herunter („NOCH 17:08", mit Sonderzustaenden „PAUSIERT" und „BEENDET"), eine Mini-Uebersicht der ganzen (getrimmten) Spur darunter zeigt den Gesamtfortschritt und springt beim Antippen oder Ziehen absolut an die gewuenschte Stelle. Bei gesetztem Zuschnitt beziehen sich Position, Restzeit und Gesamtlaenge auf den hoerbaren Bereich; ueber die Trim-Grenzen hinaus laesst sich nicht spulen. Die bisherigen In-App-Skip-Tasten entfallen — die Welle ist das Steuerelement; Lock-Screen-Seek/Skip bleibt ueber die MediaSession erhalten. Vorbereitungszeit und Start-/End-Gongs verhalten sich unveraendert (Pre-Roll behaelt den Atemkreis). Schlaegt die Wellenform-Berechnung fehl, bleibt der Player voll funktionsfaehig mit einer schlichten Mittellinie. Compose-spezifisch: das Scrollen laeuft zeichenseitig ueber ein `Canvas`, das zwischen den 500-ms-Positions-Ticks des Players per `withFrameNanos` interpoliert und auf die echte Audio-Position re-ankert (kein eigener Frame-Zaehler) — die reine Fenster-Mathematik (`PlayheadWindowGeometry`: px↔ms, drag-links=vor, Klemmung) ist als testbares Objekt ausgelagert, die Mini-Uebersicht mittelt die Samples (Energie-Huellkurve, keine Peaks) wie iOS. Lokaler Drag-State im ViewModel (`isDragging`/`dragPositionMs`) verhindert, dass der Positions-Flow waehrend einer Geste zappelt. (Ticket: shared-109)
- **Wellenform-Editor fuer den Wiedergabe-Bereich** - Analog zu iOS shared-107: Im Edit-Sheet einer gefuehrten Meditation gibt es jetzt unter der Ueberschrift „Wiedergabebereich" eine sichtbare Karte. Ungetrimmt zeigt sie „Ganze Datei · {Dauer}" und einen „Bereich waehlen"-Hinweis; ein Tipp oeffnet einen Vollbild-Editor mit der echten Wellenform der Aufnahme. Dort heben sich dichte Sprach-Bloecke (Einleitung, Schlussworte) sichtbar von der stillen Meditation ab — man zieht zwei Griffe direkt an die Kante, statt sich blind durch die Zeit zu hoeren. Der grosse Zeit-Readout und die „Anfang"/„Ende"-Karten zeigen den aktiven Punkt; Ziehen setzt ihn live, Loslassen spielt eine kurze Vorschau innerhalb des hoerbaren Bereichs (beim Anfang: die ersten Sekunden ab der Marke, beim Ende: die letzten Sekunden bis zur Marke — nie den abgeschnittenen Teil), und −1s/+1s justieren auf die Sekunde genau. Die Abspielposition hat einen eigenen Griff in Salbeigruen in der oberen Haelfte der Wellenform — bewusst eine andere Farbe und Zone als die kupferfarbenen Anfang/Ende-Griffe in der unteren Haelfte, damit sich die drei ziehbaren Punkte auf der schmalen Timeline nie in die Quere kommen: Ziehen oben bewegt die Abspielposition, Ziehen unten die gewaehlte Marke, und liegen Anfang und Ende uebereinander, greift immer die per Karte gewaehlte. Ein Play/Pause-Knopf hoert ab der Abspielposition durchgehend vor. Zwischen Anfang und Ende bleibt ein Mindestabstand von 25 Sekunden; „Ganze Datei verwenden" setzt auf den vollen Bereich zurueck. „Zurueck" uebernimmt die Auswahl in den Meditation-Editor (ist der Bereich praktisch die ganze Datei, wird kein Zuschnitt gespeichert); gespeichert oder verworfen wird ausschliesslich ueber den aeusseren Editor — der bisherige stille Datenverlust beim Zurueck-Tippen entfaellt (Paritaet zu iOS shared-112). Im Edit-Sheet zeigt die Karte bei gesetztem Zuschnitt eine Mini-Wellenform mit hervorgehobenem Bereich, den Zeitraum und einen Textlink „Zuschnitt entfernen". Technisch dekodiert Android die Wellenform selbst aus dem komprimierten Audio (`MediaExtractor` + `MediaCodec`, streaming-bucketed auf 2200 Peak-Samples mit Normalisierung gegen das Global-Maximum — identische Auflösung und Werte wie iOS). Die Wellenform wird beim Import im Hintergrund vorberechnet und als JSON gecacht (der Import bleibt unveraendert schnell); fehlt sie bei Bestands-Meditationen, wird sie beim ersten Oeffnen einmalig berechnet (kurzer Ladezustand). Schlaegt die Dekodierung fehl, zeigt der Editor statt Balken eine schlichte Linie — die Funktion bleibt voll erhalten. Die Audiodatei selbst bleibt unveraendert (nicht-destruktiv). (Tickets: shared-107, shared-112)
- **Zoom in die Wellenform des Trim-Editors** - Analog zu iOS shared-108: Bei langen Aufnahmen entspricht eine Sekunde auf der Spur nur Bruchteilen eines Punkts — sekundengenaues Ziehen war so kaum moeglich. Jetzt zoomt ein Tipp auf die Karte „Anfang" bzw. „Ende" auf ein Fenster um die Marke (ca. 18 % der Dateidauer, mindestens 2 Minuten), in dem sich die Marke praezise ziehen laesst; die Wellenform zeigt dabei echte zusaetzliche Details statt breit gezogener Balken, und die Zeitachse zeigt die Fenstergrenzen. Nach dem Loslassen oder Nudgen rueckt das Fenster die Marke wieder in den Blick. Ein schmaler Gesamtstreifen (Minimap) ueber der Spur zeigt die ganze Datei mit Bereich, Marken, Abspielposition und Fensterrahmen — Ziehen oder Tippen verschiebt den Ausschnitt. Liegt eine Marke ausserhalb des Fensters, erscheint am naeheren Spurrand ein antippbarer Hinweis-Chip (z. B. „Ende 19:05 ›"), der dorthin springt. „Ganze Datei" zoomt zurueck zur Uebersicht, ohne die Marken zu veraendern. Bei kurzen Dateien (bis 2 Minuten) gibt es schlicht keinen Zoom. (Ticket: shared-108)
- **Trim-Punkte fuer gefuehrte Meditationen — Einleitung und Schlussworte ueberspringen** - Analog zu iOS shared-105: Viele Audio-Aufnahmen beginnen mit einer Anmoderation oder enden mit Schlussworten (teils Kurs-Werbung), die man nicht bei jeder Meditation hoeren will. Eine Meditation hat jetzt einen optionalen Wiedergabe-Bereich (Anfang/Ende), gesetzt ueber den Wellenform-Editor (siehe oben). Die Wiedergabe startet am gesetzten Anfang und endet am gesetzten Ende — inklusive regulaerem Abschluss-Screen, auch bei gesperrtem Bildschirm (End-Boundary ueber den Fortschritts-Loop statt UI-Polling). Die Datei selbst bleibt unveraendert (nicht-destruktiv); der Bereich ist jederzeit aender- oder entfernbar. Bibliothek und Player zeigen die effektive (getrimmte) Dauer — das ist die Zeit, die man tatsaechlich meditiert; der Datei-Footer im Edit-Sheet zeigt weiterhin die volle Dateilaenge als Referenz. Lock-Screen-Seek (±15s) und Scrubbing bleiben innerhalb des getrimmten Bereichs; die Lock-Screen-Anzeige rechnet Position und Dauer relativ zum Bereich. Neustart nach Abschluss beginnt wieder am Trim-Anfang, nicht bei der Anmoderation. Bestehende Meditationen ohne Trim-Punkte spielen unveraendert. (Ticket: shared-105)
- **Start- und End-Gong pro Meditation** - Analog zu iOS shared-106 (und direkt im Karten-Picker-Endzustand aus shared-116): Im Bearbeiten-Screen einer gefuehrten Meditation gibt es jetzt unter der Ueberschrift „Zusaetzlicher Gong" zwei unabhaengige Schalter „Gong am Anfang" und „Gong am Ende" (Standard: beide aus). Bei aktiviertem Start-Gong rahmt ein Gong den Beginn rituell — wie beim Meditationstimer: Der Gong klingt vollstaendig aus, gefolgt von einer kurzen Atempause (2 s), erst dann beginnt das Audio; mit konfigurierter Vorbereitungszeit spielt der Gong nach dem Countdown. Bei aktiviertem End-Gong klingt am Ende der Wiedergabe (Trim-Endpunkt aus der Trim-Grundlage oder Dateiende) der End-Gong vollstaendig aus, bevor die Audio-Session freigegeben wird — auch bei gesperrtem Bildschirm (der Foreground-Service haelt Prozess und Session aktiv, bis der Gong fertig ist). Der Gong-Klang ist pro Meditation waehlbar und gilt fuer beide Gongs: Sobald mindestens ein Schalter aktiv ist, erscheint darunter derselbe ruhige Karten-Picker wie der Timer-Screen „Start & Ende" (Vorhoer-Button mit Ring-Animation, charakteristische Mini-Wellenform, Auswahl-Haekchen) — bewusst ohne Vibrations-Option und ohne Lautstaerke-Regler. Ein Tipp waehlt den Klang aus und spielt ihn zur Probe an. Die Auswahl ist unabhaengig von den Timer-Einstellungen — ein spaeter geaenderter Timer-Gong beeinflusst die Meditation nicht; nur die Lautstaerke folgt weiterhin der Gong-Lautstaerke des Timers. Resume nach Pause und Neustart nach Abschluss spielen keinen erneuten Start-Gong — der Gong markiert nur den Sitzungsbeginn. Die Einstellungen werden pro Meditation gespeichert und bleiben nach App-Neustart erhalten; bestehende Eintraege spielen unveraendert ohne Gong. Der Editor traegt jetzt zusaetzlich klare Serif-Section-Ueberschriften („Informationen", „Zusaetzlicher Gong"). Technisch: ein eigener, kleiner `MeditationGongPlayer` (statt der `AudioService`-Mitbenutzung des Timers, die Conflict-Handler und Session-Hoheit doppelt registrieren wuerde) spielt den Gong ueber die `MediaPlayerFactory` und gibt die `GUIDED_MEDITATION`-Session nie selbst frei; die Klang-Karten-Komponente ist aus dem Timer-Screen extrahiert und wird nun von Timer und Editor geteilt. (Tickets: shared-106, shared-116)

### Changed (iOS + Android)
- **Gong-Auswahl „Start & Ende" neu gestaltet** - Der Bildschirm zur Wahl des Start-/End-Gongs einer Timer-Meditation ist von einer flachen Liste auf ein ruhiges Karten-Layout im „Kerzenschein 2.0"-Stil gehoben (passend zu Player und Danke-Screen). Ueber der Klangliste steht ein Eyebrow-Label „Klang"; jede Zeile zeigt von links einen Vorhoer-Button, den Klangnamen und eine charaktertragende Mini-Wellenform — die ausgewaehlte Zeile zusaetzlich ein Haekchen und einen abgesetzten Hintergrund. Der Vorhoer-Button der ausgewaehlten Zeile ist die plastische Variante (Verlauf, Lichtsaum, getoenter Schatten, wie der Beginnen-Knopf), die uebrigen Zeilen tragen eine flache Variante mit Umrandung und Icon in Akzentfarbe. Die Mini-Wellenform ist bedeutungstragend statt dekorativ: jeder Klang hat eine feste Huellkurve (Anschlag links, Ausklang rechts), die Tiefe und Nachhall abbildet — auf beiden Plattformen mit identischen Werten. Beim Vorhoeren laeuft ein dezenter, weich expandierender Ring (~1,5 s), der bei aktivierter Einstellung „Bewegung reduzieren" entfaellt. Die Lautstaerke sitzt in einer eigenen, minimalistischen Karte (kleiner Lautsprecher links, Slider, grosser Lautsprecher rechts — ohne Prozentanzeige); beim Loslassen des Sliders wird der gewaehlte Klang in der eingestellten Lautstaerke vorgespielt. Waehlt man „Vibration", entfaellt die Lautstaerke-Karte und ein erklaerender Hinweistext erscheint; der Vorhoer-Button zeigt dann ein Haptik-Symbol und drei Punkte statt der Wellenform, und ein Antippen loest die Vibration aus. Klangnamen nutzen die App-Typografie (Geist), alle Farben kommen aus den semantischen Theme-Rollen — der Screen sieht in Hell und Dunkel korrekt aus. Funktional unveraendert: ein gemeinsamer Klang und eine gemeinsame Lautstaerke fuer Anfang und Ende, Vibration nur auf Telefonen. Erscheinungsbild und Verhalten auf iOS und Android identisch. (Ticket: shared-115)
- **Meditation-Editor jetzt Vollbild-Screen mit Schutz vor dem Verwerfen** - Der Editor zum Bearbeiten einer gefuehrten Meditation (und der inhaltsgleiche Editor beim Import) oeffnet sich jetzt als ruhiger Vollbild-Screen statt als halbhohes Sheet von unten — mehr Platz und ein fokussierteres Gefuehl, passend zum Praxis-Editor. Speichern (rechts) und Schliessen (X links) bleiben oben in der Leiste; gespeichert wird wie bisher nur ueber Speichern. Neu: Wer den Editor mit ungespeicherten Aenderungen verlaesst — ueber X, die Zurueck-Geste oder die Zurueck-Taste — wird zuerst gefragt „Aenderungen verwerfen?" mit „Verwerfen" und „Weiter bearbeiten". Ohne Aenderungen schliesst der Editor weiterhin sofort und kommentarlos. Damit geht eine angefangene Eingabe nie mehr versehentlich verloren. Verhalten auf iOS und Android identisch. (Ticket: shared-110)
- **Intervall-Gong-Einstellung im selben Karten-Layout wie „Start & Ende"** - Der Bildschirm zum Einstellen der Intervall-Gongs (die waehrend einer stillen Meditation in Abstaenden ertoenen) nutzt jetzt dasselbe ruhige Karten-Layout wie die Start-/End-Gong-Auswahl (shared-115). Die Klang-Auswahl ist von einem Aufklapp-Menue (iOS) bzw. einer schlichten Liste ohne Wellenform (Android) auf die gehobene Karten-Liste gehoben: unter einem Eyebrow-Label „Klang" zeigt jede Zeile von links einen Vorhoer-Button, den Klangnamen und eine charaktertragende Mini-Wellenform; die ausgewaehlte Zeile traegt ein Haekchen und einen abgesetzten Hintergrund. Ein Tipp auf die Zeile waehlt den Klang und spielt ihn zur Probe an (mit dezentem, ~1,5 s expandierendem Ring), ein Tipp nur auf den Vorhoer-Button spielt die Probe ohne die Auswahl zu aendern. Intervall-Dauer und Modus sitzen in einer eigenen Karte, die Lautstaerke in der minimalistischen Lautstaerke-Karte (entfaellt bei „Vibration", dann erscheint der erklaerende Hinweistext). Funktional unveraendert: Intervall-Dauer, Modus, Klang-Liste (inkl. „Sanfter Intervallton" und Vibration) und manuelle Lautstaerke bleiben erhalten. Erscheinungsbild und Verhalten auf iOS und Android identisch. (Ticket: shared-118)
- **Vorbereitungszeit-Screen neu gestaltet** - Der Timer-Screen „Vorbereitungszeit" (die kurze Stille vor dem Start) ist vom alten Listen-Stil mit Haekchen auf dasselbe ruhige Karten-Layout wie „Start & Ende" und „Intervall-Gongs" gehoben. Oben sitzt eine Karte mit Sanduhr-Symbol, Titel „Vorbereitungszeit" und einem Schalter; der Untertitel der Karte traegt die einzige Zweck-Erklaerung — eingeschaltet „Eine kurze Stille vor dem Start", ausgeschaltet „Aus — der Timer startet sofort". Bei eingeschaltetem Schalter erscheint darunter ein Eyebrow-Label „Dauer", eine grosse Serif-Zahl mit der Einheit „Sekunden" und eine Slider-Karte: Der Slider rastet in 5-Sekunden-Schritten von 5 Sekunden bis 1 Minute, mit den End-Labels „5 Sek." und „1 Min."; die grosse Zahl aktualisiert sich live beim Ziehen. Bei ausgeschaltetem Schalter entfaellt die Dauer-Auswahl, stattdessen laedt ein kurzer Hilfetext zum Einschalten ein. Aus- und Wieder-Einschalten stellt die zuletzt gewaehlte Dauer wieder her (kein Reset). Die Standard-Vorbereitungszeit ist jetzt 10 Sekunden (vorher 15); gueltige Werte sind 5,10,15,…,60 Sekunden statt der bisherigen festen Liste 5/10/15/20/30/45. Erscheinungsbild und Verhalten auf iOS und Android identisch. (Ticket: shared-119)
- **Intervall-Gongs — Master-Karte, Modus-Hinweis und Aus-Zustand** - Der Timer-Screen „Intervall-Gongs" (sanfte Klänge in Abständen während einer stillen Meditation) ist um die letzten Elemente der neuen Karten-Vorlage vervollständigt. Der An-/Aus-Schalter sitzt jetzt in einer Master-Karte mit einem Symbol für „wiederkehrend", dem Titel und einem Untertitel, der den Zustand in Worte fasst — eingeschaltet „Wiederkehrende Gongs während der Sitzung", ausgeschaltet „Aus — keine Gongs während der Sitzung". Ist der Schalter aus, lädt darunter ein kurzer Hilfetext zum Einschalten ein, statt einer leeren Fläche. Eingeschaltet stehen Intervall-Dauer und Modus jetzt in zwei getrennten, beschrifteten Abschnitten („Intervall" / „Modus") statt in einer gemeinsamen Karte. Unter der Modus-Auswahl erklärt ein Hinweistext in ganzen Sätzen, was der gewählte Modus konkret bedeutet — inklusive der eingestellten Dauer: „Ein Gong ertönt alle 5 Minuten während der gesamten Sitzung." (Regelmäßig), „Ein einzelner Gong, 5 Minuten nach Beginn der Sitzung." (Nach Start) bzw. „… vor dem Ende der Sitzung." (Vor Ende). Bei einer Minute ist der Satz grammatisch korrekt im Singular („jede Minute" / „eine Minute"). Klang-Auswahl, Vibration und Lautstärke bleiben unverändert (shared-118). Erscheinungsbild und Verhalten auf iOS und Android identisch. (Ticket: shared-120)
- **Hintergrundklang-Auswahl neu gestaltet** - Der Timer-Screen „Hintergrundklang" (Timer → Einstellungen → Hintergrundklang) nutzt jetzt dasselbe ruhige Karten-Muster wie „Start & Ende" und „Intervall-Gongs" statt der schlichten Icon-Liste. Oben lädt ein kurzer Einleitungstext zur Wahl ein; darunter zeigt jede Klang-Zeile von links einen runden Vorhör-Button, den Klangnamen und eine kurze Beschreibung, die ausgewählte Zeile trägt ein Häkchen und einen abgesetzten Hintergrund. Ein Tipp auf die Zeile wählt den Klang und startet sofort die Endlos-Vorschau, ein Tipp nur auf den Vorhör-Button schaltet die Vorschau an und aus, ohne die Auswahl zu ändern; während des Abspielens atmet der Button in einem ruhigen Glühen (steht bei „Bewegung reduzieren" still). „Stille" zeigt statt des Play-Symbols einen durchgestrichenen Lautsprecher, blendet den Lautstärke-Regler aus und erklärt in einem Hinweis, dass Stille vollkommene Ruhe bedeutet. Eigene importierte Dateien erscheinen mit ihrer Dauer als Beschreibung und tragen rechts ein Menü („⋮") zum Umbenennen und Entfernen. Lange Namen werden einzeilig abgeschnitten. Erscheinungsbild und Verhalten auf iOS und Android identisch. (Ticket: shared-121)

### Changed (iOS)
- **Klang-Auswahl im Meditation-Editor als Karten-Picker — plus Section-Ueberschriften** - Die Wahl des Gong-Klangs im Bearbeiten-Screen einer gefuehrten Meditation (Abschnitt „Zusaetzlicher Gong") war bisher eine schlichte Liste aus Tonnamen mit Haekchen. Sie nutzt jetzt dasselbe ruhige Karten-Muster wie der Timer-Screen „Start & Ende" (shared-115): Sobald „Gong am Anfang" oder „Gong am Ende" aktiv ist, erscheint unter einem Eyebrow-Label „Klang" eine Karte, in der jede Zeile von links einen Vorhoer-Button, den Klangnamen und eine charaktertragende Mini-Wellenform zeigt; die ausgewaehlte Zeile traegt ein Haekchen und einen abgesetzten Hintergrund. Ein Tipp auf die Zeile waehlt den Klang und spielt ihn zur Probe an, ein Tipp nur auf den Vorhoer-Button spielt die Probe ohne die Auswahl zu aendern (mit dezentem, ~1,5 s expandierendem Ring, der bei „Bewegung reduzieren" entfaellt). Die Klang-Zeilen sehen identisch zum Timer aus (gleiche Komponente); die Vibrations-Option bleibt bewusst ausgeschlossen, und einen Lautstaerke-Regler gibt es hier nicht — die Gong-Lautstaerke folgt weiterhin den Timer-Einstellungen. Zusaetzlich tragen die Abschnitte des Editors jetzt klare Serif-Ueberschriften (Newsreader): „Informationen", „Wiedergabebereich" und „Zusaetzlicher Gong"; das bisher doppelte Label in der Wiedergabe-Bereich-Karte entfaellt. (Ticket: shared-116)
- **Trim-Editor folgt der Speicher-Semantik des Meditation-Editors** - Der Wellenform-Editor fuer den Wiedergabe-Bereich hat keinen eigenen „Fertig"- und keinen eigenen „Verwerfen"-Knopf mehr, sondern nur noch „Zurueck". „Zurueck" uebernimmt die aktuelle Auswahl in den Meditation-Editor; eine gegenueber dem Original geaenderte Auswahl markiert ihn als veraendert. Gespeichert oder verworfen wird ausschliesslich ueber den aeusseren Editor (Speichern bzw. X mit Rueckfrage) — der bisherige stille Datenverlust beim Zurueck-Tippen entfaellt. „Ganze Datei verwenden" bleibt der Weg, den Schnitt innerhalb des Trim-Editors zurueckzusetzen. (Ticket: shared-112)

### Changed (Android)
- **Wellenform laedt schneller** - Beim Oeffnen einer langen Meditation (15+ Minuten) im Editor erscheint die Wellenform jetzt in wenigen Sekunden statt nach langem Warten. Statt die ganze Aufnahme abzutasten, ueberfliegt die App die Datei und nimmt regelmaessig Proben — das ergibt dieselbe gut erkennbare Form (laute und leise Stellen bleiben sichtbar), nur viel schneller. Kurze Aufnahmen werden weiterhin vollstaendig ausgewertet. (Ticket: android-080)

## [2.3.0] - 2026-05-21

### Added (iOS)
- **Vorhoeren mit Fortschritts-Slider in der Bibliothek** - Wenn man eine Meditation in der Bibliothek per Long-Press auf den Play-Button vorhoert, blendet sich unter der Zeile jetzt animiert ein schmaler Fortschritts-Slider mit Zeit-Labels ein (aktuelle Position links, Gesamtdauer rechts). Per Drag am Slider-Punkt springt man an jede Stelle der Meditation — Audio laeuft durchgehend weiter, ohne Pause oder Knacken (Apple-Music-Style Scrubbing). Damit kann man eine neue Meditation kurz an verschiedenen Stellen probieren, bevor man sie zum ersten Mal startet — vorher war nur der Anfang hoerbar. Der Slider verschwindet wieder bei Tap auf den Stop-Button, beim Vorhoeren einer anderen Zeile, beim Tab-Wechsel oder wenn das Audio das Ende erreicht. Funktioniert in der normalen Liste und in den Suchergebnissen. Der Meditations-Player selbst bleibt unangetastet — Vorhoeren passiert ausschliesslich in der Bibliothek. (Ticket: shared-098)

### Changed (iOS)
- **Danke-Screen Kerzenschein 2.0 — Doppel-Lotus-Mandala statt Glow, ruhigerer Satz** - Der Abschluss-Screen nach einer beendeten Meditation (Timer, Guided Meditation, Recovery-Overlay nach iOS-Termination) traegt jetzt das Kerzenschein-2.0-Vokabular: statt des bisherigen radialen Glow-Kreises sitzt ein statisches Doppel-Lotus-Mandala in der Bildschirmmitte (16 Petals — 8 lange aeussere, 8 kuerzere innere um 22.5° in den Luecken versetzt, alles als Stroke ohne Fill, dazu ein gefuellter Mittelpunkt mit dezentem Outline-Ring). Das Mandala ist bewusst statisch — kein Pulsieren, kein Atem-Vokabular, die Sitzung ist vorbei. Akzent-Farbe kommt aus `theme.interactive` und flippt zwischen Hell (Mahagoni-Kupfer) und Dunkel (helleres Mahagoni-Apricot). Der Headline-Text wechselt von "Danke, dass du dir diesen Moment genommen hast." zu "Danke, dass du dir diese Zeit geschenkt hast." (Englisch: "Thank you for giving yourself this time.") — aktiver und geschenkhafter im Ton. Der "Fertig"-Button bleibt der warme Primary-CTA wie im Timer-Idle-Screen ("Beginnen"): damit Start- und End-Aktion einer Sitzung dieselbe Sprache sprechen. Der Button sitzt fest am unteren Rand mit Safe-Area-Abstand, nicht in der vertikal zentrierten Mandala+Text-Gruppe, damit er auf kleineren Geraeten stabil unten bleibt. Bisheriger Trigger und Dismiss-Verhalten unveraendert: Tap auf "Fertig" schliesst den Screen, kein zusaetzliches X oben links, keine Stats oder Zahlen auf dem Screen. (Ticket: shared-097)
- **Library-Header — Suchfeld immer sichtbar, Titel "Bibliothek" raus** - Der Library-Tab hat oben jetzt eine eigene, dauerhaft sichtbare Header-Bar mit zwei Pillen: links ein Suchfeld mit Lupe und Placeholder "Suchen", rechts eine kombinierte Aktion-Pille mit "+" (Import) und "i" (Inhalts-Guide), durch eine duenne Trennlinie geteilt. Der bisherige NavigationBar-Titel "Bibliothek" ist weg — der Tab-Bar-Eintrag sagt bereits, wo der User ist, und der Title-Slot war bei groesserer Dynamic-Type-Einstellung schnell abgeschnitten. Tap auf die Such-Pille fokussiert das Feld, blendet die Aktion-Pille aus und zeigt rechts einen "Abbrechen"-Button in Akzentfarbe; die Such-Pille expandiert in den frei gewordenen Raum. Tap auf "Abbrechen" leert die Eingabe, entfernt den Fokus und kehrt in den Idle-Zustand zurueck. Die Such-Logik aus ios-041 (History/Idle/Results/Empty, Live-Suche, Match-Highlight, Persistenz, Reset bei Tab-Wechsel) bleibt unveraendert — nur der Trigger sitzt nicht mehr in der versteckbaren System-Suchleiste, sondern fest in der Header-Bar. Im Empty-State (leere Bibliothek) bleibt die Header-Bar verborgen; der bestehende Empty-State mit Import-Button und Quellen-Link wird wie bisher angezeigt. (Ticket: ios-051)
- **"Wo finde ich Meditationen?"-Sheet — mehr Abstand zum oberen Rand** - Der Title im Guide-Sheet (erreichbar ueber das Info-Icon in der Library) klebte direkt unter dem Drag-Indicator. Top-Padding von 8 auf 20 pt erhoeht, damit der Title spuerbar Atem bekommt. (Ticket: ios-048)
- **Typografie aus dem Handover uebernommen — Display in Newsreader (Serif), UI in Geist (Sans)** - Die App spricht jetzt mit zwei Schrift-Familien statt einer einzigen System-Font: Display-Texte (Hero- und Section-Titel, Body, Timer-Ziffern, Dialog-Titel) tragen die Serif Newsreader (16pt-Optical-Size, Light/Regular/Medium), UI-Texte (Library- und Track-Listen-Titel, Settings-Labels, Eyebrows, CTA-Buttons, Dial-Einheit, Code) tragen die Sans Geist (Light/Regular/Medium). Beide Familien sind aus Privacy-Gruenden statisch ins App-Bundle eingebunden (kein Laufzeit-Download), gemeinsame OFL-1.1-Lizenz liegt mit im Bundle. Der dekorative `.italic()`-Modifier auf dem "von X Minuten"-Label im Running-Timer ist raus, weil Italic nach Handoff nur fuer Hervorhebungen in Akzentfarbe vorgesehen ist. Dynamic Type skaliert weiterhin korrekt — Custom Fonts werden ueber `Font.custom(_:size:relativeTo:)` an die TextStyle-Skalierung gebunden. (Ticket: ios-048)
- **Player-Typografie auf Editorial-Voice umgestellt** - Der Guided-Meditation-Player traegt jetzt die "Kerzenschein 2.0"-Editorial-Sprache: der Lehrer-Name oben ist Newsreader Italic 17pt in Sunrise-Akzent (Rolle `.bodyItalic`), der Titel darunter Newsreader Light 30pt (Rolle `.title`, statt vorher Semibold 28 — leichter und ruhig, lange Titel umbrechen nicht mehr in drei Zeilen), das Restzeit-Label am unteren Rand ist Geist Regular 11pt in tracked Caps (Rolle `.micro` mit Uppercase, Plan-Spec ≈ 0.22 em Tracking). Italic ist ein eigener Token (`.bodyItalic`), der den Newsreader16pt-Italic-Schnitt aus dem Bundle bindet statt SwiftUIs synthetischer Italic-Variante. (Ticket: ios-048)
- **Halation-Kompensation fuer Dark Mode entfernt** - Der automatische Weight-Bump in Dark Mode (ultraLight→thin, light→regular usw.) war fuer SF Pro mit seinem feinen Weight-Spektrum gedacht. Bei Newsreader und Geist mit nur drei verfuegbaren Cuts (Light/Regular/Medium) ueberkompensiert ein Sprung 300→400 jedoch deutlich (33% dicker statt sanfter Korrektur) — Editorial-Titel im Player wirkten dadurch in Dark Mode fett statt ruhig. Newsreader-Light traegt selbst bei 62pt (Breath-Dial) auf dunklem Hintergrund gut, weil Serifen optisches Gewicht beisteuern. Konsequenz: Weight bedeutet jetzt was draufsteht — wenn eine Rolle in Dark Mode zu duenn wirkt, gezielt eine Stufe schwerer im Spec, kein versteckter Modus-Bump. (Ticket: ios-048)
- **Buttons + Stepper-Werte auf Geist umgestellt** - Der primaere und sekundaere Button-Style (Beginnen-Knopf, Sekundaer-Aktionen) sprachen bisher noch SF Pro Rounded — sie sind jetzt Geist Medium 17pt (Rolle `.bodyEmphasis`, gebunden an `.body`/Dynamic Type). Auch die Werte in der Timer-Idle-Liste (Vorbereitung, Gong, Intervall, Hintergrund) tragen statt SF Pro Rounded jetzt Geist Regular, konsistent mit den Labels daneben. Damit gehen alle echten UI-Texte der App durch das Typografie-System (`TextStyle`-Tokens). (Ticket: ios-048)
- **Debug-Werkzeug "Typography Reference" (nur Debug-Build)** - Eine neue Settings → Debug → Typography Reference Seite zeigt alle 10 Typografie-Tokens Side-by-Side in Light und Dark Mode auf einer Seite, mit Segmented-Picker fuer Dynamic-Type-Stufen (xS / L / AX1 / AX3 / AX5) und Toggle fuer das Bold-Text-Setting. Wird fuer visuelles Tuning genutzt — spart Navigation durch die App fuer jede Rolle einzeln. In Release-Builds nicht enthalten. (Ticket: ios-048)
- **Player-Refinement Kerzenschein 2.0 — ruhiger Ring statt atmender Glow** - Der Guided-Meditation-Player traegt jetzt das Kerzenschein-2.0-Vokabular: vertikaler Linear-Gradient-Hintergrund (oben backgroundPrimary, Mitte backgroundSecondary, unten accentBackground), dieselbe Norm wie der Rest der App — der bisherige radiale Mahagoni-Glow ist weg. Der Ring uebernimmt die Timer-Idle-Sprache: hauchduenner warmer Track (1 px), 1.5 px Restzeit-Bogen mit abgerundeten Enden und einer kleinen Akzent-Perle an der Vorderkante, die einmal pro Sekunde ihre Position aktualisiert. Die bisherige atmende Glow-Animation (16 s Skalierungs-Loop) ist komplett entfernt — auch der Reduced-Motion-Pfad entfaellt damit, weil sich in der Hauptphase nichts mehr bewegt ausser der Perle. Hinter dem Pause-Button sitzt eine statische, sehr dezente Gluehscheibe als visueller Anker (im Dunkelmodus leicht waermer und sichtbarer, im Hellmodus dezenter). Pre-Roll zeigt im Ring jetzt nur die Track-Linie — kein Sitzungs-Bogen, keine Perle; die Countdown-Zahl traegt allein die Information. Beim Uebergang Pre-Roll → Hauptphase blenden Bogen + Perle + Pause-Button mit 400 ms Cross-Fade ein, wie bisher. Im Pause-Zustand friert die Perle an ihrer Position ein und das Restzeit-Label zeigt zusaetzlich "PAUSIERT" als Prefix vor der Restzeit, damit der Pause-Zustand auch ohne Glyph-Blick erkennbar ist; beim Resume verschwindet das Prefix. Die Tab-Bar bleibt waehrend Pause weiterhin verborgen (Zen-Mode), weil der Player auch im Pause-Zustand die aktive Flaeche ist und der naechste Schritt Resume oder Schliessen sein soll, kein Tab-Wechsel. Light-Variante ist erstmals spezifiziert — beide Modi nutzen dieselbe Geometrie und Animation, nur die Tokens flippen. Der Player bekommt eine eigene Ring-Komponente (`PlayerRingView`); die `BreathingCircleView` bleibt fuer Timer-Idle erhalten. Auto-Start, Schliessen-Verhalten, Lockscreen-Spiegelung, Pre-Roll-Dauer-Konfiguration unveraendert. (Ticket: shared-096)
- **Running-Timer mit Mondphase statt aufsteigendem Vessel** - Die Hauptphase der stillen Meditation hat eine neue Visualisierung: ein ruhender Mond, dessen Schatten linear ueber die Sitzungsdauer nach links wandert — vom Neumond am Start (komplett verschattet) zum Vollmond am Ende. Der Mond bleibt an seinem Platz, nur die Schattenkante (Terminator) wandert. Drei Layer: ein weicher warmer Halo, der erst spaet sichtbar wird (smoothstep-Easing — bleibt lange unauffaellig, waechst zum Sitzungsende auf sanftes Maximum), eine Mond-Disc mit subtilem radialen Verlauf (Beleuchtung von oben-links, keine Krater oder Flecken), und eine Schatten-Scheibe, die linear nach links driftet und am Sitzungsende vollstaendig aus dem Bildausschnitt verschwindet — kein dunkler Rest links vom Mond. Layout-Umkehr gegenueber dem bisherigen Vessel: der Zeit-Block (Eyebrow "VERBLEIBEND", grosse MM:SS, kursives "von X Minuten") sitzt jetzt im oberen Drittel des Screens, der Mond im unteren Drittel; Close-Button bleibt oben links. Im Hellmodus haelt der Mond Plastizitaet durch einen kontrastreichen Disc-Verlauf von Weiss zu tiefem Ocker, der Schatten ist warmes Tinten-Dunkel statt Reinschwarz; im Dunkelmodus verschmilzt der Schatten visuell mit dem Hintergrund, die Disc traegt einen warmen Cream-zu-Ocker-Verlauf. Bei pausierter Sitzung friert die Animation auf der aktuellen Position ein. Bei aktivem "Bewegung reduzieren" springt der Schatten in Sekunden-Schritten statt fliessend zu interpolieren, der Fortschritt bleibt sichtbar. Mond-Durchmesser 220 pt auf Standard-Geraeten, 180 pt auf iPhone SE; der Halo-Container skaliert proportional mit. Begruendung: das Vessel-Bild erzaehlt "Aufladen", die Mondphase erzaehlt "Sitzung" — eine fast unmerkliche Schatten-Bewegung ueber 10 oder 20 Minuten passt besser zur Kerzenschein-2.0-Stimmung als ein steigender Fluessigkeitspegel mit Meniskus-Glanz. (Ticket: shared-095)
- **Theme-Refinement Kerzenschein 2.0 — waermer, plastischer, ruhigerer Uebergang zur Tabbar** - Die Farben der App sind feiner abgestimmt: im Hellmodus zeigt der Hintergrund jetzt einen gesaettigten Sonnenaufgangs-Verlauf statt blasser Pastell-Toene, die Tinte ist erdiger und der Akzent eine Spur tiefer. Karten heben sich klarer gegen den Hintergrund ab — sowohl oben gegen den hellen Verlaufsanfang als auch unten gegen den waermeren Akzentbereich. Der Beginnen-Knopf und die Play-Knoepfe in der Bibliothek wirken plastisch durch einen weichen vertikalen Verlauf, einen warmen Schlagschatten und einen feinen Lichtsaum am oberen Rand. Am unteren Rand von Bibliothek und Timer laeuft der Inhalt sanft in den Akzentbereich aus, statt hart an der Tabbar zu enden. Die Tabbar uebernimmt das iOS-Standard-Material — der aktive Tab traegt unsere Akzentfarbe (Glyph + Label in Kupfer), inaktive Tabs in textSecondary. Trennlinien zwischen Titeln derselben Lehrerin in der Bibliothek sind klar erkennbar und in der warmen Akzent-Familie statt in einem neutralen Grau. Im Dunkelmodus tragen Karten ihren Lift durch eine waermere Card-Farbe und einen warmen Border (kein neutraler Grau-Schimmer mehr). Die Farbwerte sind pixelgenau aus dem Design-Handover uebernommen — gleiches Erscheinungsbild auf iPhone SE bis Pro Max. (Ticket: shared-094)

### Removed (iOS)
- **Theme-Auswahl entfaellt — eine kuratierte Palette in Hell + Dunkel** - Der Theme-Picker in den Einstellungen (Kerzenschein, Wald, Mondlicht) ist weg. Es bleibt eine einzige Farbpalette, die unveraendert die bisherigen Kerzenschein-Werte uebernimmt und sich automatisch an die gewaehlte Darstellung (System/Hell/Dunkel) anpasst. Die Erscheinungsbild-Auswahl Hell/Dunkel/System bleibt unangetastet. Wer zuvor Wald oder Mondlicht gewaehlt hatte, sieht nach dem Update die neue (einzige) Palette — kein Hinweis, kein Crash. Hintergrund: drei Themes parallel zu pflegen kostet Energie ohne erkennbaren Nutzen; eine sorgfaeltig kuratierte Palette passt besser zur App-Philosophie und schafft Raum fuer ein folgendes Refinement. (Ticket: shared-093)

### Changed (iOS)
- **Running-Timer mit auffuellendem Vessel statt Atemkreis** - Die Hauptphase der stillen Meditation hat ein neues Visual: eine vertikale Glas-Capsule, deren Fluessigkeitspegel linear ueber die Sitzungsdauer **steigt** — das Glas fuellt sich auf, wie ein Akku, der durch die Meditation aufgeladen wird (Meniskus-Glanz auf der Wasserlinie, schmaler Glas-Reflex links). Rechts daneben steht die Restzeit prominent in MM:SS-Form (64 pt, monospaced) mit einem Eyebrow "VERBLEIBEND" darueber und einem kursiven "von X Minuten" darunter. Die Pegel-Farbe nimmt die Akzentfarbe des aktiven Themes auf (warmes Terrakotta in Kerzenschein, gedaempfter Olivton in Wald, tiefes Blau/Lavendel in Mondlicht — jeweils Light/Dark) und gewinnt raeumliche Tiefe durch einen Opacity-Verlauf (oben transparenter, unten kraeftiger). Der Verlauf ist an der Glas-Geometrie verortet: anfangs wird nur der gesaettigte Boden sichtbar, gegen Sitzungsende kommen die transparenteren Spitzentoene dazu. Bei aktivem "Bewegung reduzieren" snappt der Pegel im Sekundentakt an die korrekte Hoehe statt kontinuierlich zu steigen. Der bisherige Atemkreis bleibt fuer den Pre-Roll-Countdown und den Guided-Meditation-Player erhalten — er wird nur in der Hauptphase nicht mehr eingeblendet. Begruendung: eine Meditations-App soll nicht durch eine pulsierende Animation vorgeben, wann ein- und ausgeatmet wird; und ein steigender Pegel erzaehlt die richtige Geschichte ("Meditation fuellt dich auf, sie verbraucht dich nicht"), waehrend die Restzeit daneben praktisch runterzaehlt. (Ticket: ios-046)
- **Danke-Screen ueberarbeitet — ruhiger Glow statt Herz-Icon, waermere Botschaft** - Der Screen nach einer beendeten Meditation (Timer abgelaufen, geleitete Meditation fertig, App-Start nach Termination) zeigt statt des Herz-Icons jetzt einen statischen Glow: zwei konzentrische Radial-Gradient-Kreise (aeusserer Halo + innerer Kern), die die Akzentfarbe des aktiven Themes (Kerzenschein/Wald/Mondlicht) aufnehmen. Bewusst keine Animation — die Sitzung ist zu Ende, ein pulsierender Atem wuerde faelschlich Aktivitaet suggerieren. Die zweigeteilte Headline "Vielen Dank" + Subtitle weicht einer einzelnen warmen Botschaft: "Danke, dass du dir diesen Moment genommen hast." Der "Zurueck"-Button heisst jetzt "Fertig" — ein waermerer Abschluss, keine Rueckzugs-Sprache. Navigation, Hit-Target und Accessibility-Label ("Zurueck zur Bibliothek") bleiben unveraendert. Geteilte Komponenten wie `BreathingCircleView` und `MeditationPhase` werden nicht angefasst. (Ticket: shared-092)
- **Idle-Ring spricht jetzt dieselbe Sprache wie der laufende Timer** - Der Dauer-Picker im Timer-Idle-Screen uebernimmt die Ring-Sprache des laufenden Timers: duenner Track, duenner Fortschritts-Bogen und kleiner Punkt in Akzentfarbe statt dickem Ring mit umrahmtem Tropfen und pulsierendem Halo. Der Punkt waechst spuerbar waehrend des aktiven Drag und kehrt nach Loslassen zur Ruhegroesse zurueck — als greifbares Feedback, weil der Punkt im Ruhezustand klein ist. Die Touch-Flaeche reicht jetzt spuerbar ueber den sichtbaren Ring hinaus (24 pt nach aussen), damit das Anfassen nicht zur Praezisionsuebung wird. Der Idle-Ring atmet bewusst nicht — der Idle-Screen ist eine Auswahl-Phase, der Atem startet erst mit der Sitzung. Drag-Geste, Klemmung auf 1–60 Minuten, Mittelschrift und VoiceOver-Slider bleiben unveraendert. Idle und Running wirken jetzt als derselbe Ort. (Ticket: ios-045)
- **Edit-Sheet im Import-Flow: schnelles Korrigieren statt erneut tippen** - Beim Import einer Meditation (Share, "Oeffnen mit", DocumentPicker) sind die vorgeschlagenen Werte fuer Lehrer:in und Titel jetzt mit einem Tap zu verwerfen: in jedem Textfeld erscheint ein kleiner X-Button, sobald das Feld den Fokus hat und Text enthaelt — ein Tap leert das Feld. Lehrer:in und Titel sind im Edit-Sheet jetzt Pflichtfelder; der Save-Button ist gedimmt, bis beide Felder gefuellt sind. Die Lehrer-Vorschlagsliste hebt den passenden Buchstaben akzentfarben und in fetterem Strich hervor (konsistent mit der Library-Suche, ohne Background-Tint der auf warmem Card-Hintergrund verschwommen waere). Das Titel-Feld waechst bei langen Vorschlaegen vertikal mit (bis zu 3 Zeilen) statt mittig zu kuerzen — gerade beim Korrigieren des Vorschlags wichtig. Vorschlagsliste im Plain-Look mit feinen Trennlinien (frueher: weisse Karte mit Schatten, wirkte wie "alles selektiert"). Datei-Info als kompakter zweizeiliger Footer (Icon + Dateiname + Dauer) statt grosse File-Info-Sektion. Toolbar minimal gehalten: Cancel als X-Icon, Save mit Akzentfarbe und prominentem Label, kein Sheet-Titel (gab vorher Truncation-Probleme mit Liquid-Glass-Pills in iOS 26). Im Import-Modus springt der Cursor automatisch ins Titel-Feld, wenn der Vorschlag leer ist — bei einem nutzbaren Vorschlag passiert nichts, damit der User erst sieht, was vorgeschlagen wurde. Cancel und Swipe-Down verwerfen die importierte Datei sauber. Im klassischen Edit-Modus (bestehende Meditation bearbeiten) verhalten sich X-Button, Pflichtfeld, Highlight und Layout identisch. (Ticket: ios-044)
- **Bessere Filename-Trennung beim Import** - Der Prefill-Vorschlag aus dem Dateinamen splittet jetzt CamelCase (`MomentMal` → `Moment Mal`), Akronym-Ende vor klein geschriebenem Wort (`MBSRBodyscan` → `MBSR Bodyscan`) und Zahl-direkt-vor-Buchstabe (`04Fuesse` → `04 Fuesse`). Vorher wurden nur `_`, `-`, `.` als Trenner erkannt — Filesharing-Dateinamen ohne diese Zeichen kamen verklebt im Titel-Feld an. Diakritika-Rueckabbildung (`ue`→`ü`, `oe`→`ö`, `ss`→`ß`) findet bewusst nicht statt: die Heuristik produziert zu viele false positives (`Quelle` → `Quölle`). Verbliebene Umlaut-Ersatz-Schreibweisen korrigiert der User per Tap. (Ticket: ios-044)
- **Bessere Vorschlaege beim Meditation-Import** - Beim Import einer Audiodatei (DocumentPicker, Share Extension, "Oeffnen mit") schlaegt die App jetzt sinnvolle Werte fuer Lehrer:in und Titel vor. Encoder-Platzhalter wie `Unknown Artist`, `Untitled` oder Server-Defaults wie `audio.mp3` werden als unbrauchbar erkannt und ausgelassen, statt sie als Default ins Edit-Sheet zu schreiben. UUID-Filenames und Hash-IDs werden ebenfalls gefiltert. Aus dem Dateinamen werden Track-Praefixe (`01-…`) entfernt und Trenner (`_`, `-`) zu Leerzeichen — die Original-Schreibweise bleibt aber erhalten (kein erzwungenes Title-Case, gerade fuer Deutsch mit Praepositionen wie "im" wichtig). Steht bereits eine Lehrerin oder ein Lehrer aus der eigenen Bibliothek im Dateinamen, wird sie/er als Lehrer-Vorschlag uebernommen und aus dem Titel-Vorschlag entfernt — also `bodyscan-tara_brach.mp3` ergibt Lehrer "Tara Brach" und Titel "bodyscan" statt der Verdopplung. Die Audiodatei wird **erst beim Speichern** im Edit-Sheet in die Bibliothek uebernommen; Abbrechen verwirft den Import ohne Datei-Leichen. (Ticket: ios-043)
- **Share-Import ohne Typ-Auswahl — immer als Meditation** - Beim Teilen oder Oeffnen einer MP3/M4A (Share Extension, "Oeffnen mit", URL-Download) entfaellt die Zwischenfrage "Worum handelt es sich?" mit den Optionen Meditation/Klangkulisse. Die Datei landet direkt in der Bibliothek, der Edit-Dialog fuer die importierte Meditation oeffnet sich automatisch, der Bibliotheks-Tab ist aktiv. Klangkulissen werden weiterhin im Einstellungen-Pfad (bei der Hintergrund-Sound-Auswahl) importiert — der Eintrittspunkt dafuer hat sich nicht geaendert. Duplikat-Erkennung (Name + Groesse), Format-Fehler und der "kein Audio gefunden"-Dialog beim URL-Share funktionieren wie zuvor. (Ticket: ios-042)

### Added (iOS)
- **Suchfunktion in der Bibliothek** - Ueber der Liste der gefuehrten Meditationen erscheint ab dem ersten Eintrag ein Suchfeld. Live-Filter ab Zeichen 1, sucht gleichzeitig in Titel und Sprecher, case- und diakritika-insensitiv, mehrere Tokens werden mit UND verknuepft. Treffer werden flach gelistet, sortiert nach Wortanfangs-Match im Titel → Wortanfangs-Match im Sprecher → Substring im Titel → Substring im Sprecher; bei gleichem Rang gewinnt das juengere `dateAdded`. Alle Vorkommen des Suchbegriffs werden in der Akzentfarbe hervorgehoben. Fokussiertes Suchfeld bei leerer Eingabe zeigt die letzten 6 Suchbegriffe ("Zuletzt gesucht") mit "Leeren"-Button — Begriffe werden bei Return oder Treffer-Tap aufgenommen (kein Speichern bei 0 Treffern, Dedup case- und diakritika-insensitiv, neuester oben, FIFO max 6, persistent in UserDefaults und damit lokal). Tab-Wechsel und Player-Oeffnen setzen das Suchfeld zurueck. Empty-State "Nichts gefunden" mit Lupen-Symbol bei 0 Treffern, automatisch von VoiceOver angesagt. (Ticket: ios-041)

### Added (Android)
- **Import-Anleitungen im "Wo finde ich Meditationen?"-Sheet** - Analog zu iOS shared-039b: Direkt unter dem Intro im Inhalts-Guide stehen jetzt zwei Banner-Karten, die fuer neue Nutzer den Weg zur eigenen Bibliothek erklaeren. Oben "So importierst du aus dem Browser" (Public-Icon, Untertitel "Link lange tippen → Teilen → Still Moment."), darunter "So importierst du aus deinen Dateien" (Folder-Icon, Untertitel "„+" tippen → Aufnahme waehlen."). Beide Banner sitzen auf dem warmen Accent-Banner-Hintergrund (`interactive` @ 0.10) mit duenner Akzent-Border (0.28) und tragen rechts einen Chevron. Tap auf einen Banner schiebt den Sheet-Inhalt horizontal nach links und zeigt eine dreistufige Anleitung mit Eyebrow "Anleitung", grossem Titel, Intro und drei nummerierten Schritt-Karten — Badge auf `accentBubbleBackground`, Material-Icon (Browser: Share/Flame/CheckCircle, Dateien: Add/InsertDriveFile/CheckCircle), Titel und Body — verbunden durch eine duenne vertikale Linie zwischen den Karten. System-Back-Geste oder ein Back-Icon oben links im Detail-Modus fuehrt zurueck zur Quellenliste, das Sheet selbst bleibt offen (`BackHandler(enabled = activeGuide != null)` faengt nur im Detail-Modus, sonst laeuft Back wie bisher als Sheet-Dismiss). Drag-down am Grabber schliesst das Sheet — gleicher akzeptierter Trade-off wie auf iOS. Compose-spezifisch: state-basierte Sub-Navigation mit `AnimatedContent` (250 ms horizontaler Slide + Fade, Slide-Distanz `width / 8`) statt Sheet-on-Sheet oder Vollscreen-Route — naehmt sich iOS' NavigationStack-Push am besten. Texte 1:1 aus den iOS-Localizables uebernommen (DE + EN). Theme-Tokens `accentBannerBackground` / `accentBannerBorder` / `accentBubbleBackground` waren seit shared-094 schon im Theme vorhanden und werden hier zum ersten Mal verwendet. TalkBack liest Banner als "<Titel>, <Untertitel>" + Button-Role, Schritt-Karten als "Schritt N von 3, <Titel>, <Body>". Kein Tracking, kein Logging. (Ticket: shared-104)
- **Vorhoeren mit Fortschritts-Slider in der Bibliothek** - Analog zu iOS shared-098: Wenn man eine Meditation in der Bibliothek per Long-Press auf den Play-Button vorhoert, blendet sich unter der Zeile jetzt animiert (250 ms fadeIn+expandVertically) ein schmaler Material-3-Slider mit Zeit-Labels ein (aktuelle Position links, Gesamtdauer rechts; mm:ss-Format ohne Locale-Bindung). Per Drag am Slider-Punkt springt man an jede Stelle der Meditation — Audio laeuft durchgehend weiter, ohne Pause oder Knacken (Apple-Music-Style Scrubbing via `MediaPlayer.seekTo`). Damit kann man eine neue Meditation kurz an verschiedenen Stellen probieren, bevor man sie zum ersten Mal startet — vorher war nur der Anfang hoerbar. Der Slider verschwindet wieder bei Tap auf den Stop-Button, beim Vorhoeren einer anderen Zeile, beim Tab-Wechsel oder wenn das Audio das Ende erreicht (`MediaPlayer.setOnCompletionListener` emittiert dann einen Completion-`SharedFlow`, den das ViewModel collected und `previewingMeditationId = null` setzt). Funktioniert in der normalen Liste und in den Suchergebnissen (gleicher `MeditationListItem` mit drei neuen optionalen Parametern). Der Meditations-Player selbst bleibt unangetastet — Vorhoeren passiert ausschliesslich in der Bibliothek. Compose-spezifisch: lokaler `draftSeconds`-Float-State im Slider + `isDragging`-Flag verhindern dass der 10-Hz-Polling-Loop des `AudioService` waehrend einer aktiven Drag-Geste in den Slider funkt — `LaunchedEffect(currentTimeMs, isDragging)` synct nur wenn nicht gedraggt. `onValueChangeFinished` ruft `viewModel.seekPreview(positionMs)` exakt einmal, ohne Frame-by-Frame-Seek-Burst. Slider-Farben uebernehmen `interactive` (thumb + active track) und `controlTrack` (inactive track) aus dem Theme. TalkBack liest den Slider als "Vorhoer-Position" / "Preview position" und springt in den Material-3-Default-Schritten (~5 %). (Ticket: shared-098)
- **Suchfunktion in der Bibliothek** - Analog zu iOS ios-041: Ueber der Liste der gefuehrten Meditationen erscheint ab dem ersten Eintrag ein Suchfeld. Live-Filter ab Zeichen 1, sucht gleichzeitig in Titel und Sprecher, case- und diakritika-insensitiv (via `java.text.Normalizer` NFD + Combining-Mark-Strip + `Locale.ROOT`-Lowercase, vermeidet die Tuerkisch-Falle), mehrere Tokens werden mit UND verknuepft. Treffer werden flach gelistet, sortiert nach Wortanfangs-Match im Titel → Wortanfangs-Match im Sprecher → Substring im Titel → Substring im Sprecher; bei mehreren Tokens gewinnt der beste Bucket pro Meditation (best-match-wins), bei gleichem Rang das juengere `dateAdded`. Alle Vorkommen des Suchbegriffs werden in der Akzentfarbe und in SemiBold-Weight hervorgehoben (kein Background-Tint — der warme Card-Background macht den unauffaellig). Fokussiertes Suchfeld bei leerer Eingabe zeigt die letzten 6 Suchbegriffe ("Zuletzt gesucht") mit "Leeren"-Button — Begriffe werden bei IME-Done oder Treffer-Tap aufgenommen (kein Speichern bei 0 Treffern, Dedup case- und diakritika-insensitiv, neuester oben, FIFO max 6, persistent in einem eigenen `preferencesDataStore`-File `search_history` als JSON-`List<String>`, lokal). Tab-Wechsel und Player-Oeffnen setzen das Suchfeld zurueck (`NavBackStackEntry`-Lifecycle `ON_PAUSE`-Observer triggert `viewModel.resetSearch()`). Empty-State "Nichts gefunden" mit Lupen-Symbol bei 0 Treffern, automatisch von TalkBack angesagt (`liveRegion = Polite`). Scrollen in der Trefferliste klappt die Tastatur ein (`LazyListState.isScrollInProgress` + `LocalSoftwareKeyboardController.hide()`). Suchfeld nutzt warmes `OutlinedTextField` in Card-Container statt Material-3 `SearchBar` — visuelle Konsistenz mit iOS hat Vorrang vor Material-3-Default; Akzentfarbe in Cursor und Clear-X. (Ticket: shared-101)

### Changed (Android)
- **Share-Import-Verbesserungen — Bessere Vorschlaege, X-Button, Pflichtfelder, schlankere Edit-Sheet-Toolbar** - Analog zu iOS ios-042 + ios-043 + ios-044: Beim Teilen oder Oeffnen einer MP3/M4A entfaellt die Zwischenfrage "Worum handelt es sich?" mit den Optionen Meditation/Klangkulisse. Die Datei landet direkt in der Bibliothek, der Edit-Dialog fuer die importierte Meditation oeffnet sich automatisch, der Bibliotheks-Tab ist aktiv. Klangkulissen werden weiterhin im Einstellungen-Pfad (bei der Hintergrund-Sound-Auswahl) importiert. Beim Import einer Audiodatei schlaegt die App jetzt sinnvolle Werte fuer Lehrer:in und Titel vor: Encoder-Platzhalter wie `Unknown Artist`, `Untitled` oder Server-Defaults wie `audio.mp3` werden als unbrauchbar erkannt und ausgelassen, statt sie als Default ins Edit-Sheet zu schreiben. UUID-Dateinamen und Hash-IDs werden ebenfalls gefiltert. Aus dem Dateinamen werden Track-Praefixe (`01-…`) entfernt und Trenner (`_`, `-`) zu Leerzeichen — die Original-Schreibweise bleibt aber erhalten (kein erzwungenes Title-Case, gerade fuer Deutsch mit Praepositionen wie "im" wichtig). Der Prefill-Vorschlag aus dem Dateinamen splittet jetzt CamelCase (`MomentMal` → `Moment Mal`), Akronym-Ende vor klein geschriebenem Wort (`MBSRBodyscan` → `MBSR Bodyscan`) und Zahl-direkt-vor-Buchstabe (`04Fuesse` → `04 Fuesse`). Diakritika-Rueckabbildung findet bewusst nicht statt (zu viele false positives wie `Quelle` → `Quölle`). Steht bereits eine Lehrerin/ein Lehrer aus der eigenen Bibliothek im Dateinamen, wird sie/er als Lehrer-Vorschlag uebernommen und aus dem Titel-Vorschlag entfernt — `bodyscan-tara_brach.mp3` ergibt Lehrer "Tara Brach" und Titel "bodyscan". Die Audiodatei wird **erst beim Speichern** im Edit-Sheet in die Bibliothek uebernommen; Abbrechen verwirft den Import ohne Datei-Leichen. Im Edit-Sheet sind die vorgeschlagenen Werte mit einem Tap zu verwerfen: in jedem Textfeld erscheint ein kleiner X-Button, sobald das Feld den Fokus hat und Text enthaelt. Lehrer:in und Titel sind im Edit-Sheet jetzt Pflichtfelder; der Save-Button ist gedimmt, bis beide Felder gefuellt sind. Die Lehrer-Vorschlagsliste hebt den passenden Buchstaben akzentfarben und in fetterem Strich hervor (konsistent mit der Library-Suche, ohne Background-Tint, der auf warmem Card-Hintergrund verschwommen waere). Das Titel-Feld waechst bei langen Vorschlaegen vertikal mit (bis zu 3 Zeilen). Vorschlagsliste im Plain-Look mit feinen Trennlinien. Datei-Info als kompakter zweizeiliger Footer (Icon + Dateiname + Dauer). Toolbar minimal: Cancel als X-Icon, Save mit Akzentfarbe und prominentem Pill-Label, kein Sheet-Titel mehr. Im Import-Modus springt der Cursor automatisch ins Titel-Feld, wenn der Vorschlag leer ist. Cancel und Swipe-Down verwerfen die importierte Datei sauber. Im klassischen Edit-Modus (bestehende Meditation bearbeiten) verhalten sich X-Button, Pflichtfeld, Highlight und Layout identisch. Bestehende Library-Eintraege mit `Unknown Artist` als Lehrer bleiben unveraendert — sie koennen ueber das Edit-Sheet manuell korrigiert werden. Persistenz-intern wurde der bisherige Override-Mechanismus (`customTeacher`/`customName`) komplett ausgebaut: `teacher` und `name` sind jetzt die einzige Wahrheit. Vorhandene JSON-Library-Eintraege mit den alten Override-Feldern werden beim ersten App-Start einmalig gefaltet (Pre-Decode-Sweep ueber `kotlinx.serialization.JsonElement` mit Idempotenz-Flag in `SettingsDataStore`), sodass keine User-Anpassungen verloren gehen. Metadaten-Extraktion ueber `MediaMetadataRetriever` wandert in einen eigenen `AudioMetadataService` (Domain-Interface + `AndroidAudioMetadataService`-Impl), damit das Repository schlank bleibt und die Prefill-Pipeline testbar isoliert ist. (Ticket: shared-103)
- **Library-Header — Suchfeld immer sichtbar, Titel "Bibliothek" raus** - Analog zu iOS ios-051: Der Library-Tab hat oben jetzt eine eigene, dauerhaft sichtbare Header-Bar mit zwei Pillen: links ein Suchfeld mit Lupe und Placeholder "Suchen", rechts eine kombinierte Aktion-Pille mit "+" (Import) und "i" (Inhalts-Guide), durch eine duenne Trennlinie geteilt. Der bisherige `StillMomentTopAppBar`-Titel "Bibliothek" ist weg — der Tab-Bar-Eintrag sagt bereits, wo der User ist, und der Title-Slot war bei groesserer System-Font-Scale schnell abgeschnitten. Tap auf die Such-Pille fokussiert das Feld, blendet die Aktion-Pille aus und zeigt rechts einen "Abbrechen"-Button in Akzentfarbe; die Such-Pille expandiert ueber `Modifier.weight(1f)` in den frei gewordenen Raum. Tap auf "Abbrechen" leert die Eingabe, entfernt den Compose-Focus (`FocusManager.clearFocus()`) plus die Tastatur und kehrt in den Idle-Zustand zurueck. Die Such-Logik aus shared-101 (History/Idle/Results/Empty, Live-Suche, Match-Highlight, Persistenz, Reset bei Tab-Wechsel via `ResetLibrarySearchOnPause`) bleibt unveraendert — nur der Trigger sitzt nicht mehr als Material-`TextField` im Body, sondern fest in der Header-Bar. Im Empty-State (leere Bibliothek) bleibt die Header-Bar verborgen; der bestehende Empty-State mit Import-Button und Quellen-Link wird wie bisher angezeigt. Compose-spezifisch: Such-Pille und Aktion-Pille sind eigene Composables (`LibrarySearchBar` als refactorter Capsule-Container mit `BasicTextField` statt Material-`TextField`-56-dp-Default, neuer `LibraryActionPill` mit zwei `IconButton`-Geschwistern und 1 dp-Trenner). Switch Idle ↔ Active animiert via `AnimatedContent` mit `fadeIn + scaleIn(0.95) togetherWith fadeOut + scaleOut(0.95)`, 200 ms — analog zur iOS-Transition `.opacity.combined(with: .scale(scale: 0.95))`. Tap-auf-Pille propagiert den Focus an das `BasicTextField` ueber einen `FocusRequester` plus `pointerInput`-Beobachter, damit auch der Lupen-/Platzhalter-Bereich klickbar bleibt ohne dem Field den Focus zu stehlen. Die Pille respektiert `Modifier.heightIn(min = 40.dp)` statt einer fixen Hoehe, damit Font-Scale Largest sie mitwachsen laesst statt zu clippen. (Ticket: shared-102)
- **Idle-Ring spricht jetzt dieselbe Sprache wie der laufende Timer** - Analog zu iOS ios-045: Der Dauer-Picker im Timer-Idle-Screen uebernimmt die Ring-Sprache des laufenden Timers (Player-Ring aus shared-096): duenner Track (1 dp), duenner Fortschritts-Bogen (1.5 dp) und kleiner gefuellter Punkt in Akzentfarbe statt dickem Ring mit umrahmtem Tropfen und pulsierendem Halo. Der Punkt waechst spuerbar waehrend des aktiven Drag (12 dp → 18 dp, 150 ms EaseOut) und kehrt nach Loslassen zur Ruhegroesse zurueck — als greifbares Feedback, weil der Punkt im Ruhezustand klein ist. Die Touch-Flaeche reicht jetzt spuerbar ueber den sichtbaren Ring hinaus (24 dp nach aussen), damit das Anfassen nicht zur Praezisionsuebung wird. Der Idle-Ring atmet bewusst nicht — der Idle-Screen ist eine Auswahl-Phase, der Atem startet erst mit der Sitzung; die bisherige `rememberInfiniteTransition`-Halo-Pulsation und der Reduce-Motion-Branch entfallen vollstaendig. Drag-Geste, Klemmung auf 1–60 Minuten, Mittelschrift und TalkBack-Slider mit Increment/Decrement bleiben unveraendert. Idle und Running wirken jetzt als derselbe Ort. Die Ring-Konstanten (Track-Strichstaerke, Bogen-Strichstaerke, Bead-Durchmesser, Halo-Multiplikator, Alphas) leben jetzt in einem geteilten `RingMetrics`-Objekt, das `BreathDial` und `PlayerRing` gemeinsam lesen — Spec-Aenderungen ziehen beide Komponenten automatisch zusammen. Die Theme-Tokens `dialDropletCore`/`dialDropletHalo` entfallen mit dem Umbau. (Ticket: shared-100)
- **Danke-Screen Kerzenschein 2.0 — Doppel-Lotus-Mandala statt Herz-Icon, ruhigerer Satz** - Analog zu iOS shared-097: Der Abschluss-Screen nach einer beendeten Meditation (Timer, Guided Meditation, Recovery-Overlay nach App-Termination) traegt jetzt das Kerzenschein-2.0-Vokabular. Statt des bisherigen Herz-Icons in einem warmen Kreis sitzt ein statisches Doppel-Lotus-Mandala in der Bildschirmmitte (16 Petals — 8 lange aeussere, 8 kuerzere innere um 22.5° in den Luecken versetzt, alles als Stroke ohne Fill, dazu ein gefuellter Mittelpunkt mit dezentem Outline-Ring). Das Mandala ist bewusst statisch — kein Pulsieren, kein Atem-Vokabular, die Sitzung ist vorbei. Akzent-Farbe kommt aus der `primary`-Rolle des aktuellen Themes und flippt zwischen Hell (Mahagoni-Kupfer) und Dunkel (helleres Mahagoni-Apricot). Der Headline-Text wechselt von "Vielen Dank" + Subtitle ("Schoen, dass du dir diese Zeit genommen hast.") zu einem einzelnen aktiven Satz: "Danke, dass du dir diese Zeit geschenkt hast." (Englisch: "Thank you for giving yourself this time.") — geschenkhafter im Ton, der `completion_subtitle`-Resource entfaellt komplett. Der "Fertig"-Button ist der gleiche warme Primary-CTA wie der "Beginnen"-Button im Timer-Idle: vertikaler Plastik-Gradient, warmer Drop-Shadow, feiner Lichtsaum oben — damit Start- und End-Aktion einer Sitzung dieselbe Sprache sprechen. Der Button sitzt fest am unteren Rand mit `navigationBarsPadding()` + 56 dp Abstand, nicht in der vertikal zentrierten Mandala+Text-Gruppe, damit er auf kleineren Geraeten stabil unten bleibt. Der bisherige Solid-Color-Hintergrund (`MaterialTheme.colorScheme.background`) ist weg, sodass der App-globale `WarmGradientBackground` (shared-094) durchscheint — identisch zum Player nach shared-096. Bisheriger Trigger und Dismiss-Verhalten unveraendert: Tap auf "Fertig" schliesst den Screen, kein zusaetzliches X oben links, keine Stats oder Zahlen auf dem Screen. TalkBack-Label fuer den Button ist jetzt ein Pflicht-Parameter ("Zurueck zum Timer" im Timer-Pfad, "Zurueck zur Bibliothek" im Player- und Recovery-Pfad) — kein Default-Leakage moeglich. (Ticket: shared-097)
- **Player-Refinement Kerzenschein 2.0 — ruhiger Ring statt atmender Glow** - Analog zu iOS shared-096: Der Guided-Meditation-Player traegt jetzt das Kerzenschein-2.0-Vokabular: der App-globale Linear-Gradient-Hintergrund (oben backgroundPrimary, Mitte backgroundSecondary, unten accentBackground) scheint durch — der bisherige radiale Mahagoni-Glow ist weg. Der Ring uebernimmt die Timer-Idle-Sprache: hauchduenner warmer Track (1 dp), 1.5 dp Restzeit-Bogen mit abgerundeten Enden und einer kleinen Akzent-Perle an der Vorderkante, die einmal pro Sekunde ihre Position aktualisiert. Die bisherige atmende Glow-Animation (16 s Skalierungs-Loop) ist komplett entfernt — auch der Reduced-Motion-Pfad entfaellt damit, weil sich in der Hauptphase nichts mehr bewegt ausser der Perle. Hinter dem Pause-Button sitzt eine statische, sehr dezente Gluehscheibe als visueller Anker (im Dunkelmodus leicht waermer und sichtbarer, im Hellmodus dezenter). Pre-Roll zeigt im Ring jetzt nur die Track-Linie — kein Sitzungs-Bogen, keine Perle; die Countdown-Zahl traegt allein die Information. Beim Uebergang Pre-Roll → Hauptphase blenden Bogen + Perle + Pause-Button mit 400 ms Cross-Fade ein, wie bisher. Im Pause-Zustand friert die Perle an ihrer Position ein und das Restzeit-Label zeigt zusaetzlich "PAUSIERT" als Prefix vor der Restzeit, damit der Pause-Zustand auch ohne Glyph-Blick erkennbar ist; beim Resume verschwindet das Prefix. Die Tab-Bar bleibt waehrend Pause weiterhin verborgen (Zen-Mode), weil der Player auch im Pause-Zustand die aktive Flaeche ist und der naechste Schritt Resume oder Schliessen sein soll, kein Tab-Wechsel. Light-Variante ist erstmals spezifiziert — beide Modi nutzen dieselbe Geometrie und Animation, nur die Tokens flippen. Der Player bekommt eine eigene Ring-Komponente (`PlayerRing`); die `BreathingCircle` bleibt fuer Timer-Idle und Pre-Roll-Atemkreis erhalten. Auto-Start, Schliessen-Verhalten, Lockscreen-Spiegelung, Pre-Roll-Dauer-Konfiguration unveraendert. (Ticket: shared-096)
- **Running-Timer mit Mondphase statt Atemkreis** - Analog zu iOS shared-095: Die Hauptphase der stillen Meditation hat eine neue Visualisierung: ein ruhender Mond, dessen Schatten linear ueber die Sitzungsdauer nach links wandert — vom Neumond am Start (komplett verschattet) zum Vollmond am Ende. Der Mond bleibt an seinem Platz, nur die Schattenkante (Terminator) wandert. Drei Layer: ein weicher warmer Halo, der erst spaet sichtbar wird (smoothstep-Easing — bleibt lange unauffaellig, waechst zum Sitzungsende auf sanftes Maximum), eine Mond-Disc mit subtilem radialen Verlauf (Beleuchtung von oben-links, keine Krater oder Flecken), und eine Schatten-Scheibe, die linear nach links driftet und am Sitzungsende vollstaendig aus dem Bildausschnitt verschwindet — kein dunkler Rest links vom Mond. Layout-Umkehr gegenueber dem bisherigen Atemkreis-Layout: der Zeit-Block (Eyebrow "VERBLEIBEND", grosse MM:SS, kursives "von X Minuten") sitzt jetzt im oberen Drittel des Screens, der Mond im unteren Drittel; Close-Button bleibt oben links. Im Hellmodus haelt der Mond Plastizitaet durch einen kontrastreichen Disc-Verlauf von Weiss zu tiefem Ocker, der Schatten ist warmes Tinten-Dunkel statt Reinschwarz; im Dunkelmodus verschmilzt der Schatten visuell mit dem Hintergrund, die Disc traegt einen warmen Cream-zu-Ocker-Verlauf. Bei pausierter Sitzung friert die Animation auf der aktuellen Position ein. Bei aktivierter System-Einstellung "Animationen entfernen" (`TRANSITION_ANIMATION_SCALE = 0`) springt der Schatten in Sekunden-Schritten statt fliessend zu interpolieren, der Fortschritt bleibt sichtbar. Mond-Durchmesser 220 dp auf Standard-Geraeten, 180 dp auf kompakten Geraeten (Screen-Hoehe < 700 dp); der Halo-Container skaliert proportional mit. Pre-Roll-Countdown und Guided-Meditation-Player behalten den Atemkreis aus shared-090 — der Mond ist Timer-Hauptphase-exklusiv. Die Farbwerte (Disc-Verlauf, Schatten, Halo) sind 1:1 aus iOS uebernommen, sodass beide Plattformen denselben Mond zeigen. (Ticket: shared-095)
- **Theme-Refinement Kerzenschein 2.0 — waermer, plastischer, ruhigerer Uebergang zur Tabbar** - Analog zu iOS shared-094: Die Farben der App sind feiner abgestimmt: im Hellmodus zeigt der Hintergrund jetzt einen gesaettigten Sonnenaufgangs-Verlauf statt blasser Pastell-Toene, die Tinte ist erdiger und der Akzent eine Spur tiefer. Karten heben sich klarer gegen den Hintergrund ab — sowohl oben gegen den hellen Verlaufsanfang als auch unten gegen den waermeren Akzentbereich. Der Beginnen-Knopf und die Play-Knoepfe in der Bibliothek wirken plastisch durch einen weichen vertikalen Verlauf, einen warmen Schlagschatten und einen feinen Lichtsaum am oberen Rand. Am unteren Rand von Bibliothek und Timer laeuft der Inhalt sanft in den Akzentbereich aus, statt hart an der Tabbar zu enden. Die Tabbar uebernimmt ein opakes, warm getoentes Material (= cardBackground) mit feiner warmer Top-Linie — der aktive Tab traegt unsere Akzentfarbe (Glyph + Label in Kupfer), inaktive Tabs in textSecondary. Trennlinien zwischen Titeln derselben Lehrerin in der Bibliothek sind klar erkennbar und in der warmen Akzent-Familie statt in einem neutralen Grau. Im Dunkelmodus tragen Karten ihren Lift durch eine waermere Card-Farbe und einen warmen Border (kein neutraler Grau-Schimmer mehr). Die Farbwerte sind pixelgenau aus dem iOS-Theme uebernommen — gleiches Erscheinungsbild auf beiden Plattformen. Compose-spezifisch wird der Soft-Fade als echte Alpha-Maske via `BlendMode.DstIn` + `CompositingStrategy.Offscreen` umgesetzt; der Doppel-Lift-Schatten kommt ueber zwei gestapelte `Modifier.shadow(...)`-Layer mit warmem `spotColor`/`ambientColor` (ab API 28; auf API 26/27 faellt der Tint auf System-Neutral zurueck — der Schatten bleibt sichtbar). (Ticket: shared-094)
- **Typografie aus dem Handover uebernommen — Display in Newsreader (Serif), UI in Geist (Sans)** - Analog zu iOS shared-099 / ios-048: Die App spricht jetzt mit zwei Schrift-Familien statt einer einzigen System-Font: Display-Texte (Hero- und Section-Titel, Body, Timer-Ziffern, Dialog-Titel) tragen die Serif Newsreader (16pt-Optical-Size, Light/Regular), UI-Texte (Library- und Track-Listen-Titel, Settings-Labels, Eyebrows, CTA-Buttons, Dial-Einheit) tragen die Sans Geist (Light/Regular/Medium). Beide Familien sind aus Privacy-Gruenden statisch ins App-Bundle eingebunden (kein Laufzeit-Download), gemeinsame OFL-1.1-Lizenz liegt mit im Bundle. Das bisherige `TypographyRole`-System (24 Rollen, Nunito Variable Font) ist durch ein 10-Token-System ersetzt (`display`, `title`, `screenTitle`, `section`, `body`, `bodyEmphasis`, `bodyItalic`, `caption`, `micro`, `eyebrow`) — identisch zur iOS-Variante. Das System-Font-Scale-Setting skaliert weiterhin korrekt mit (`sp`-Einheit). (Ticket: shared-099)
- **Player-Typografie auf Editorial-Voice umgestellt** - Der Guided-Meditation-Player traegt jetzt die "Kerzenschein 2.0"-Editorial-Sprache: der Lehrer-Name oben ist Newsreader Italic 17sp in Sunrise-Akzent (Rolle `.bodyItalic`), der Titel darunter Newsreader Light 30sp (Rolle `.title`, statt vorher SemiBold 28sp — leichter und ruhig, lange Titel umbrechen nicht mehr in drei Zeilen), das Restzeit-Label am unteren Rand ist Geist Regular 11sp (Rolle `.micro` mit `monospacedDigits` fuer stabile Ziffer-Breite). Italic ist ein eigener Token (`.bodyItalic`), der den Newsreader-Italic-Schnitt aus dem Bundle bindet statt Composes synthetischer Italic-Variante. (Ticket: shared-099)
- **Halation-Kompensation fuer Dark Mode entfernt** - Der automatische Weight-Bump in Dark Mode (Nunito-Light → Normal, Normal → Medium usw.) war fuer eine Variable Font mit feinem Weight-Spektrum gedacht. Bei Newsreader und Geist mit nur zwei bis drei verfuegbaren Cuts (Light/Regular/Medium/SemiBold) ueberkompensiert ein Sprung 300 → 400 jedoch deutlich (33% dicker statt sanfter Korrektur) — Editorial-Titel wirkten dadurch in Dark Mode fett statt ruhig. Konsequenz: Weight bedeutet jetzt was draufsteht — wenn eine Rolle in Dark Mode zu duenn wirkt, gezielt eine Stufe schwerer im Spec, kein versteckter Modus-Bump. (Ticket: shared-099)
- **Buttons + Material-Komponenten auf Geist umgestellt** - Material3-Buttons (`Button`, `OutlinedButton`, `TextButton`), Dialog-Titel und TextField-Labels lasen bisher den Default-`Typography`-Block, der ueberall Nunito sprach. Sie sprechen jetzt durchgaengig Geist (Body in Regular, CTAs in Medium), weil die Material-`Typography`-Slot-Bindung in `Typography.kt` an unsere zehn Tokens gehaengt ist. Damit gehen alle echten UI-Texte der App durch das Typografie-System. (Ticket: shared-099)
- **System-Bold-Text-Setting wird honoriert** - Auf Android 12+ kann der User in den Bedienungshilfen "Schwere Schrift" aktivieren (entspricht `Configuration.fontWeightAdjustment = 300`). Die App mapped das auf einen Cut-Bump: Geist Regular → Geist Medium, Geist Medium → Geist SemiBold, Newsreader Light → Newsreader Regular, Italic bleibt Italic. Auf aelteren Android-Versionen (API 26-30) gibt es das Setting noch nicht. (Ticket: shared-099)
- **Debug-Werkzeug "Typography Reference" (nur Debug-Build)** - Eine neue Settings → Debug → Typography Reference Seite zeigt alle 10 Typografie-Tokens auf einer Seite, mit FilterChips fuer System-Font-Scale-Stops (0.85x / 1.0x / 1.3x / 1.6x / 2.0x) und Toggle fuer das System-Bold-Text-Setting (auf API < 31 ausgegraut mit Hinweis "Ab Android 12 verfuegbar"). Wird fuer visuelles Tuning genutzt — spart Navigation durch die App fuer jede Rolle einzeln. In Release-Builds nicht enthalten. (Ticket: shared-099)

### Fixed (Android)
- **Typografie-Paritaet zu iOS, zweiter Durchgang — Empty-States und Library-Detailtexte uebernehmen iOS-Hierarchie** - Folge-Fix nach dem ersten Token-Parity-Durchgang (eyebrow-uppercase + Player + ContentGuideSheet-Source-Row). Acht weitere Stellen in der Library gleichen sich jetzt der iOS-Token-Wahl an: Der "Nichts gefunden"-Empty-State (Suchergebnis ohne Treffer) bekommt seinen Titel als `screenTitle` statt `section` (iOS-Spec; klingt ruhiger gegenueber dem Suchfeld darueber), die Untertitel-Zeile faellt von `body` auf `caption`. Der Empty-State der leeren Bibliothek tauscht ebenfalls die Beschreibung sowie den "Wo finde ich Meditationen?"-Link-Button von `body` auf `caption` — beide stehen jetzt deckungsgleich zur iOS-Variante in einer Stufe leichter. Im Suchverlauf-Header faellt der "Leeren"-Button von `body` auf `caption` (iOS macht das gleiche; das Action-Wort soll nicht groesser sein als der Verlauf-Header daneben). Der Vorhoer-Slider unter Bibliothek-Zeilen (shared-098) bekommt `monospacedDigits = true` an beiden Zeit-Labels (links und rechts) — sonst springt die Ziffer-Breite waehrend "0:42" durch "0:43" zu "0:44" und der Slider zappelt sichtbar im Mikrobereich. Im "Wo finde ich Meditationen?"-Sheet faellt das Intro-Untertitel-Stueck von `body` auf `caption`; in der Quellen-Zeile mit Autor (z.B. "Audio Dharma · Gil Fronsdal") fallen der Trenner und der Autor-Name von `body` auf `caption`, weil iOS dort den ersten Teil (Hostname/Marke) groesser laesst als die Attribution. Token-Definitionen unveraendert; nur die Anwendung. (Nacharbeit zu shared-099, Teil 2)
- **Typografie-Paritaet zu iOS — Eyebrow-Tokens uppercasen jetzt automatisch, Player-Restzeit und Inhalts-Guide gleichen sich iOS an** - Beim Newsreader/Geist-Umbau (shared-099) hatte die `TextStyle`-Enum zwar das `uppercase = true`-Flag fuer `.eyebrow` definiert, der Compose-Helper `toComposeTextStyle()` hat es aber ignoriert — Composes `TextStyle` hat keine `textCase`-Property, das musste am Text-Argument passieren. Drei Stellen rendern dadurch mit Letter-Spacing 2.4 sp aber lowercase: das "verbleibend"-Label im Timer-Focus-Screen, der Section-Header in den Library-Suchergebnissen und der "Zuletzt gesucht"-Header in der Library. Drei weitere Stellen (BreathDial-Dial-Einheit, Debug-Typografie-Referenz) riefen manuell `.uppercase()` auf — visuell korrekt, aber inkonsistent im Pattern. Neuer Helper `TextStyle.applyCase(text)` (Pendant zu iOS' `.textCase(.uppercase)` im `TextStyleModifier`) ist jetzt der einheitliche Weg — alle sechs Call-Sites benutzen ihn. Zusaetzlich passt der Guided-Meditation-Player das Restzeit-Label am unteren Rand jetzt iOS an: `TextStyle.micro` → `TextStyle.eyebrow` mit `monospacedDigits` — also UPPERCASE mit Tracking statt normaler Schrift; "10 MIN VERBLEIBEND" statt "10 min verbleibend". Und die Quellen-Zeile im "Wo finde ich Meditationen?"-Sheet uebernimmt die iOS-Hierarchie: Beschreibung von `body` auf `caption`, Host von `caption` auf `micro` — die Zeile wirkt jetzt eine Stufe leichter, identisch zur iOS-Darstellung. Token-Definitionen aus shared-099 unveraendert; nur die Anwendung wird konsistent. (Nacharbeit zu shared-099)

### Removed (Android)
- **Theme-Auswahl entfaellt — eine kuratierte Palette in Hell + Dunkel** - Der Theme-Picker in den Einstellungen (Kerzenschein, Wald, Mondlicht) ist weg. Es bleibt eine einzige Farbpalette, die unveraendert die bisherigen Kerzenschein-Werte uebernimmt und sich automatisch an die gewaehlte Darstellung (System/Hell/Dunkel) anpasst. Die Erscheinungsbild-Auswahl Hell/Dunkel/System bleibt unangetastet. Wer zuvor Wald oder Mondlicht gewaehlt hatte, sieht nach dem Update die neue (einzige) Palette — kein Hinweis, kein Crash. Hintergrund: drei Themes parallel zu pflegen kostet Energie ohne erkennbaren Nutzen; eine sorgfaeltig kuratierte Palette passt besser zur App-Philosophie und schafft Raum fuer ein folgendes Refinement. (Ticket: shared-093)

## [2.2.0] - 2026-05-06

### Changed (iOS)
- **Timer-Display analog zum Player (Atemkreis-Visualisierung)** - Der Meditations-Timer (stille Praxis) bekommt das gleiche visuelle Vokabular wie der Guided-Meditation-Player aus shared-087. Pre-Roll: Atemkreis mit statischem Track und gedaempftem Glow ohne Atem-Animation, Countdown-Zahl + "Vorbereitung" im Inneren, Hint "GLEICH GEHT'S LOS" unter dem Ring. Hauptphase: Atemkreis mit Track, mitwachsendem Restzeit-Bogen, Sonnen-Punkt am vorderen Bogen-Ende und atmendem Glow (~16 s Zyklus); das Innere bleibt bewusst leer (der Timer hat keine Pause-Funktion), darunter "NOCH 8:32 MIN". StartGong und EndGong verhalten sich visuell wie die Hauptphase. Entfernt: die Begruessungs-Headline "Schoen, dass du da bist" waehrend der Sitzung, die rotierenden Affirmations-Texte (Pre-Roll und Running) sowie der alte Progress-/Preparation-Ring. Idle- und Completion-Screen bleiben unveraendert. Die `BreathingCircleView`-Komponente wandert nach `Presentation/Views/Shared/`, wird mit `outerSize`-Parameter responsiv (280 px Standard, 240 px iPhone SE) und der Phase-Typ heisst neutral `MeditationPhase` (zwei Cases: `.preRoll` und `.playing`). Bei aktivem "Bewegung reduzieren" steht der Glow still, der Restzeit-Bogen aktualisiert sich weiter. (Ticket: shared-090)
- **Timer-Idle-Screen: flache Settings-Liste statt Karten-Grid, Atemkreis ohne +/- Buttons** - Der Idle-Screen zeigt jetzt eine flache, ruhige Liste von genau vier Settings-Zeilen (Vorbereitung, Gong, Intervall, Hintergrund — in dieser zeitlichen Reihenfolge) statt des bisherigen 2x2-Karten-Grids. Jede Zeile zeigt links das Label und rechts den aktuellen Wert in der Akzentfarbe mit dezentem Chevron, getrennt durch hauchduenne Trennlinien. Tap auf die Zeile oeffnet den jeweiligen Picker (Vorbereitungszeit, Gong-Klang, Intervall, Hintergrund-Klangkulisse). Inaktive Werte (Vorbereitung "Aus", Intervall "Aus", Hintergrund "Stille") daempfen die gesamte Zeile mit einer weichen 200 ms-Transition; Gong hat keinen inaktiven Zustand. Die +/- Buttons radial am Atemkreis sind entfernt — die Drag-Geste auf dem Ring und die VoiceOver-Slider-Adjust-Action bleiben. Die Sub-Headline "Passe den Timer an" zwischen Atemkreis und Liste entfaellt. Layout passt auf iPhone SE bis Pro Max ohne Scrollen, Spacings skalieren mit der Geraetehoehe. Zwei neue semantische Theme-Tokens (`settingsDivider`, `settingsValueAccent`) tragen alle drei Themes (Kerzenschein/Wald/Mondlicht) × Light/Dark automatisch; die Karten-spezifischen Tokens (`settingCardBackground`, `settingCardBorder`, `dialButtonBackground`, `dialButtonBorder`) entfallen. (Ticket: shared-089)

### Fixed (iOS)
- **URL-Share akzeptiert Audio-Links ohne Datei-Endung** - Audio-URLs ohne `.mp3`/`.m4a` im Pfad (z. B. `https://www.audiodharma.org/talks/25401/download`) werden jetzt akzeptiert. Frueher hat die Share Extension solche URLs stumm verworfen — der User hat die URL geteilt, nichts ist passiert, kein Feedback. Die Share Extension prueft nur noch das Schema (HTTP/HTTPS); die finale Audio-Pruefung erfolgt anhand des Server-Content-Types beim Download (URLSession folgt 30x-Redirects automatisch, MP3 hinter 302 → S3 funktioniert dadurch out-of-the-box). Liefert der Server kein Audio (z. B. `text/html`), erscheint ein eigener Fehler-Dialog "Keine Aufnahme gefunden" / "Wir konnten unter diesem Link keine Aufnahme finden." mit nur "Schliessen" — keine sinnlose Retry-Option wie beim Netzwerk-Fehler. (Ticket: shared-091)

### Removed (iOS)
- **Einstimmungs-Feature komplett entfernt** - Die optionale Einstimmungs-Phase (Attunement, z.B. gefuehrte Atemuebung nach dem Start-Gong) wurde vollstaendig aus dem Meditations-Timer entfernt. Audio-Import bietet nur noch "Gefuehrte Meditation" und "Klangkulisse"; das Setting-Cards-Grid zeigt vier Karten (Vorbereitung · Hintergrund · Gong · Intervall) statt fuenf. Bestehende Einstimmungs-Konfigurationen und importierte Einstimmungs-Audio-Dateien werden beim ersten App-Start nach dem Update stillschweigend entfernt — kein Dialog, kein Hinweis. Der Timer durchlaeuft jetzt `idle → preparation → startGong → running → endGong → completed` ohne optionale Attunement-Phase. (Ticket: shared-088)

### Changed (Android)
- **Timer-Display analog zum Player (Atemkreis-Visualisierung)** - Analog zu iOS shared-090: der Meditations-Timer (stille Praxis) bekommt das gleiche visuelle Vokabular wie der Guided-Meditation-Player aus shared-087. Pre-Roll: Atemkreis mit statischem Track und gedaempftem Glow ohne Atem-Animation, Countdown-Zahl + "Vorbereitung" im Inneren, Hint "GLEICH GEHT'S LOS" unter dem Ring. Hauptphase: Atemkreis mit Track, mitwachsendem Restzeit-Bogen, Sonnen-Punkt am vorderen Bogen-Ende und atmendem Glow (~16 s Zyklus); das Innere bleibt bewusst leer (der Timer hat keine Pause-Funktion), darunter "NOCH 8:32 MIN". StartGong und EndGong verhalten sich visuell wie die Hauptphase. Entfernt: die Begruessungs-Headline "Schoen, dass du da bist" / "Lovely to see you" waehrend der Sitzung, die rotierenden Affirmations-Texte (Pre-Roll und Running) sowie der alte `TimerRing` mit zwei `CircularProgressIndicator`-Layern. Idle- und Completion-Screen bleiben unveraendert. Die `BreathingCircle`-Komponente liegt seit shared-087 in `presentation/ui/common/` und wird vom Player und Timer geteilt; der Atemkreis-Slot-Inhalt (Pre-Roll-Countdown) und das Bottom-Label (Pre-Roll-Hint vs. Restzeit-Label) wurden mit shared-090 nach `MeditationDisplayContent.kt` extrahiert (`PreRollCircleContent`, `MeditationBottomLabel`). Der Atemkreis-Durchmesser ist mit `screenHeightDp < 700` als Compact-Schwelle responsiv (280 dp Standard, 240 dp Compact). Bei aktivem System-Reduce-Motion (`rememberIsReducedMotion()`) steht der Glow still und Cross-Fade-Phase-Uebergaenge laufen mit Dauer 0; der Restzeit-Bogen aktualisiert sich weiter. 12 Lokalisierungs-Keys (DE+EN) fielen mit dem Cleanup weg: `affirmation_preparation_1..5`, `affirmation_running_1..5`, `welcome_title`, `state_ready`, `state_completed`. (Ticket: shared-090)
- **Timer-Idle-Screen: Atemkreis-Picker mit flacher Settings-Liste statt Wheel-Picker und Pills** - Analog zu iOS shared-089 (und shared-086 in einem Zug): der Wheel-Picker, das Hands-Heart-Bild und die Konfigurations-Pills sind weg. Der Idle-Screen zeigt jetzt eine ruhige Komposition aus Headline ("Wie viel Zeit schenkst du dir?"), Atemkreis-Picker (Drag-Geste, kein +/- Buttons, kein Sub-Headline), flacher 4-Zeilen-Settings-Liste (Vorbereitung · Gong · Intervall · Hintergrund) und Beginnen-Button. Jede Zeile zeigt links das Label, rechts den aktuellen Wert in der Akzentfarbe mit dezentem Chevron, getrennt durch hauchduenne `HorizontalDivider`. Tap auf eine Zeile navigiert direkt in den jeweiligen Sub-Screen (Vorbereitung, Gong, Intervall, Hintergrund) — der `PraxisEditor`-Index-Screen wird nicht mehr durchlaufen. Inaktive Werte (Vorbereitung "Aus", Intervall "Aus", Hintergrund "Stille") daempfen die gesamte Zeile mit `Modifier.alpha(0.45f)` und einer 200 ms `EaseInOut`-Transition. Layout passt auf Pixel 3a bis Pixel Tablet ohne Scrollen, Spacings skalieren mit der Geraetehoehe (`screenHeightDp < 700` als Compact-Schwelle, Atemkreis-Durchmesser 180 dp/220 dp). Bei aktiver System-Reduce-Motion (`Settings.Global.TRANSITION_ANIMATION_SCALE == 0`) bleibt der Tropfen-Halo statisch. TalkBack erkennt den Atemkreis als Slider mit Increment/Decrement, jede Listen-Zeile als Button mit sprechendem Label. Fuenf neue semantische Theme-Tokens (`settingsDivider`, `settingsValueAccent`, `dialActiveArc`, `dialDropletHalo`, `dialDropletCore`) und zwei neue Typo-Rollen (`DialValue`, `DialUnit`) tragen alle drei Themes (Kerzenschein/Wald/Mondlicht) × Light/Dark automatisch. (Ticket: shared-089 + shared-086 in einem Zug)

### Removed (Android)
- **Einstimmungs-Feature komplett entfernt** - Analog zu iOS: Die Einstimmungs-Phase, die "Einstimmung"-Zeile im Praxis-Editor und die "Einstimmung"-Option im Import-Sheet sind weg. Der Timer durchlaeuft `Idle → Preparation → StartGong → Running → EndGong → Completed`. Beim ersten App-Start nach dem Update laeuft eine einmalige stille Migration: alte `introductionId`/`introductionEnabled`-Felder im Praxis-JSON werden via `ignoreUnknownKeys` ignoriert, Eintraege mit `"type":"ATTUNEMENT"` aus der Custom-Audio-Liste gefiltert (vor dem ersten Decode, damit Soundscapes nicht verloren gehen) und das Verzeichnis `filesDir/custom_audio/attunements/` rekursiv geloescht. Der `AttunementResolver` und die `Attunement`-Domain-Klasse entfallen, der `TimerReducer` verliert den `attunementResolver`-Parameter, `MeditationTimer` wird um `silentPhaseStartRemaining`/`attunementDurationSeconds` reduziert. Die zwei gebundelten Audio-Dateien (`intro_breath_de.mp3`, `intro_breath_en.mp3`) und 16 Lokalisierungs-Keys pro Sprache sind aus dem APK entfernt. (Ticket: shared-088)

### Fixed (Android)
- **Timer-Idle: Beginnen-Button nicht mehr abgeschnitten auf Pixel-8-Klasse** - Auf Geraeten wie Pixel 8 (`screenHeightDp ≈ 890dp`, aber durch Bottom-Navigation und System-Insets verbleiben nur ~740dp Container-Hoehe) lief das Idle-Layout vertikal ueber, weil die Compact-Schwelle `screenHeightDp < 700` die nutzbare Hoehe ueberschaetzt hat. Fix: Schwelle laeuft jetzt gegen die echte `BoxWithConstraints.maxHeight` des Layout-Containers (`< 840dp` → Compact). Damit fallen Pixel-8-Klasse-Phones in den Compact-Mode (180 dp Atemkreis, kompaktere Spacings, 11 dp Listen-Padding) und der Beginnen-Button bleibt vollstaendig sichtbar. Tablets behalten die Regular-Sizes.
- **URL-Share: non-standard `audio/mp3` Content-Type wird akzeptiert** - Beim Teilen von audiodharma.org-Links (z. B. `https://www.audiodharma.org/talks/25407/download`) blieb der Download im "Keine Aufnahme gefunden"-Dialog haengen, weil das S3-Backend (linodeobjects.com) den non-standard Content-Type `audio/mp3` statt des offiziellen `audio/mpeg` sendet — und der Allowlist-Check nur `audio/mpeg` kannte. `audio/mp3` ist jetzt ebenfalls in `SUPPORTED_CONTENT_TYPES`. iOS hat den Fall bereits ueber den allgemeinen `audio/`-Prefix-Check in `AudioDownloadService.validateContentType` abgedeckt — dort nur ein Regression-Test ergaenzt. (Hotfix zu shared-091)
- **URL-Share akzeptiert Audio-Links ohne Datei-Endung** - Analog zu iOS shared-091: Audio-URLs ohne `.mp3`/`.m4a` im Pfad (z. B. `https://www.audiodharma.org/talks/25401/download`) werden jetzt akzeptiert. Frueher hat `UrlAudioValidator.isAudioUrl` solche URLs stumm verworfen — der User hat den Link aus Chrome geteilt, nichts ist passiert, kein Feedback. Der Validator prueft jetzt nur noch das Schema (HTTP/HTTPS); die finale Audio-Pruefung erfolgt anhand des Server-Content-Types beim Download (`HttpURLConnection` folgt 30x-Redirects automatisch, MP3 hinter 302 → S3 funktioniert dadurch out-of-the-box). Der Filename wird primaer aus dem `Content-Disposition`-Header gelesen (RFC 6266: sowohl `filename="..."` als auch `filename*=UTF-8''...`), Fallback ist der URL-Pfad-Filename, dann ein Content-Type-basierter Default `audio.mp3` / `audio.m4a` — so landet die Datei in der Bibliothek auch dann mit einem sinnvollen Namen, wenn die URL nichts hergibt. Liefert der Server kein Audio (z. B. `text/html`), erscheint ein eigener Fehler-Dialog "Keine Aufnahme gefunden" / "Wir konnten unter diesem Link keine Aufnahme finden." mit nur "Schliessen" — keine sinnlose Retry-Option wie beim Netzwerk-Fehler. Wird text/plain ohne brauchbaren HTTP-Link geteilt (Freitext, mailto:, leer), erscheint analog ein Dialog "Kein Link gefunden" / "In dem geteilten Inhalt war kein Link enthalten." — kein silent fail mehr fuer User, die "Still Moment" im Share-Sheet aktiv ausgewaehlt haben. Die Klassifikation lebt als `UrlAudioValidator.classifyShareText` mit `ShareTextResult.AudioUrl` / `NotALink` als Domain-Sealed-Class. Download-Fehler sind jetzt typisiert (`UrlAudioDownloadError.NotAudio` / `Http(code)` / `Network(cause)`), sodass der UI-Layer differenzierten Dialog anzeigen kann statt String-Matching auf Exception-Messages. (Ticket: shared-091)
- **URL-Share haengt im Loading-Dialog** - Beim Teilen eines direkten MP3-Links aus Chrome (Long-Press → Link teilen → Still Moment) blieb der "Meditation wird geladen"-Dialog fuer immer sichtbar, weil `DownloadUrlEffect` in `NavGraph.kt` den `pendingDownloadUrl`-State **vor** dem Download leerte und damit `LaunchedEffect` self-cancelte (Key-Aenderung waehrend Coroutine lief → `isDownloading` blieb `true`). Fix: `clearDownloadUrl()` ans Ende des Effects nach dem `result.fold()` verschoben. (Ticket: android-075)
- **URL-Share scheitert beim Import (file:// URI abgewiesen)** - Nach dem Loading-Dialog-Fix lief der Download durch, aber `FileOpenHandler.canHandle()` wies die heruntergeladene `file://`-URI als „Unsupported format" ab. Grund: `ContentResolver.query()` liefert seit Android 7+ `null` fuer `file://`-URIs, dadurch wurde der Fallback-Filename `"Unknown"` ohne Extension. Fix: Special-Case fuer `uri.scheme == "file"` in `getFileName()` und `queryFileSize()` (in `FileOpenHandler` + `GuidedMeditationRepositoryImpl`) — Filename und Groesse werden direkt aus dem URI-Path gelesen. (Ticket: android-076)
- **URL-Download: Cache-Prefix aus Importierten Filenamen entfernen** - Per Browser-Share importierte Meditationen hiessen in der Bibliothek `dl_<timestamp>_Moment-mal-01Atem.mp3` statt einfach `Moment-mal-01Atem.mp3`. Fix: `UrlAudioDownloader` legt die heruntergeladene Datei in einem Per-Download-Sub-Ordner (`cacheDir/dl_<timestamp>/`) ab, sodass der Filename selbst sauber bleibt. Mehrfache Downloads kollidieren weiterhin nicht. (Ticket: android-077)
- **Edit-Sheet zeigte alte Metadaten nach Save (stale lambda capture)** - Nach einem Save im Edit-Sheet zeigte ein erneuter Edit-Swipe in der Bibliothek die alten Metadaten — ein App-Restart loeste das Problem auf. Grund: `rememberSwipeToDismissBoxState` cached die `confirmValueChange`-Lambda, die das alte `onEditClick` (mit alter Meditation als Closure-Capture) festhielt. Fix: `rememberUpdatedState` fuer `onEditClick`/`onDelete` in `SwipeToEditDeleteItem`, sodass die Swipe-Lambda immer den aktuellen Callback aufruft. (Ticket: android-078)

### Changed (iOS)
- **Meditationen-Tab als erster Tab** - Die Tab-Bar ist jetzt nach Kernfeature sortiert: Meditationen · Timer · Einstellungen (frueher: Timer · Meditationen · Einstellungen). Beim allerersten App-Start landet man auf dem Meditationen-Tab; bei spaeteren Starts wird weiterhin der zuletzt gewaehlte Tab geoeffnet (Persistenz unveraendert). Bestandsuser mit gespeicherter Tab-Auswahl behalten ihre Praeferenz — die neue Reihenfolge ist nur visuell. (Ticket: shared-084)

### Changed (Android)
- **Meditationen-Tab als erster Tab** - Analog zu iOS: Die Bottom-NavigationBar ist jetzt nach Kernfeature sortiert: Meditationen · Timer · Einstellungen (frueher: Timer · Meditationen · Einstellungen). Beim allerersten App-Start (oder nach dem Loeschen der App-Daten) landet man auf dem Meditationen-Tab; bei spaeteren Starts wird weiterhin der zuletzt gewaehlte Tab geoeffnet (Persistenz unveraendert). Bestandsuser mit gespeicherter Tab-Auswahl behalten ihre Praeferenz — die neue Reihenfolge ist nur visuell. Zusaetzlich wurde das Einstellungen-Tab-Icon von `QueueMusic` auf `Tune` (drei horizontale Slider) gewechselt — analog zum iOS-Pendant `slider.horizontal.3`, semantisch passender als das alte Listen-/Playlist-Icon. (Ticket: shared-084)

### Added (iOS)
- **Atemkreis-Player fuer Guided Meditations** - Der Player ist auf eine Geste reduziert: Pause/Play in der Hauptphase ist die einzige sichtbare Bedienung. Auto-Start beim Oeffnen — kein initialer Play-Tap mehr. Slider, Skip ±10 s und Elapsed-Anzeige sind entfernt. Der zentrale Atemkreis (280 × 280) zeigt drei Schichten: statischer Track, Restzeit-Bogen (waechst mit Fortschritt) mit kleiner „Sonne" am vorderen Bogen-Ende und atmender Glow (~16 s Zyklus, kontinuierlich, unabhaengig vom Audio — auch bei Pause weiter). In der Hauptphase sitzt ein Glas-Pause-Button (`.ultraThinMaterial`) mittig im Glow; bei Pre-Roll bleibt der Ring bewusst leer (nur der duenne Track) und der Countdown laeuft im Inneren mit dem Hint "GLEICH GEHT'S LOS" unter dem Ring. Restzeit-Label "NOCH 8:32 MIN" als ruhiges, sekundaeres Label unter dem Ring. Bei aktivem "Bewegung reduzieren" laeuft die Atem-Animation nicht; Restzeit-Bogen aktualisiert sich weiterhin (Information). Layout responsiv von iPhone SE bis Pro Max ohne Scrollen. (Ticket: shared-087)
- **Atemkreis-Picker statt Wheel-Picker** - Der Wheel-Picker fuer die Sitzungsdauer ist durch einen Atemkreis-Picker ersetzt: Drag-Geste auf dem Ring waehlt grob ("ungefaehr 20 Minuten"), zwei radial platzierte +/- Buttons mit Long-Press-Beschleunigung (320 ms Initial-Delay, danach 80 ms Tick) liefern minutengenaue Korrektur. Der pulsierende Tropfen auf dem Ring zeigt die Drag-Position; bei aktivem "Bewegung reduzieren" bleibt der Halo statisch. Der Idle-Screen bekommt zusaetzlich eine Headline ("Wie viel Zeit schenkst du dir?"), einen Section-Trenner ("Passe den Timer an") und Sentence-Case-Card-Labels. Atemkreis und alle Sektionen verteilen sich vertikal responsiv von iPhone SE bis iPhone 15 Pro Max. Fuenf neue semantische Theme-Tokens (dialActiveArc, dialDropletCore, dialDropletHalo, dialButtonBackground, dialButtonBorder) und drei neue Typo-Rollen (cardLabel, dialValue, dialUnit) tragen alle drei Themes (Kerzenschein/Wald/Mondlicht) × Light/Dark automatisch. VoiceOver erkennt den Atemkreis als adjustable Slider, +/- Buttons haben sprechende Labels. (Ticket: shared-086)
- **Setting-Karten direkt am Timer-Konfig-Screen** - Statt drei kryptischer Pills unter dem Minuten-Picker zeigt der Idle-Screen jetzt fuenf sichtbar tippbare Karten (Vorbereitung · Einstimmung · Hintergrund · Gong · Intervall) im 3+2-Layout. Jede Karte zeigt Label, Icon und aktuellen Wert; ein Tap pusht direkt in die zugehoerige Detail-Auswahl. Off-States (Vorbereitung aus, keine Einstimmung, Intervall aus) sind durch Opazitaet 0.45 erkennbar. Hintergrund- und Gong-Karte sind nie gedimmt — "Stille" ist eine bewusste Auswahl. Der frueher zwischengeschaltete Praxis-Editor-Index entfaellt; die neue Vorbereitungszeit-Detail-View ersetzt das Toggle+Picker-Paar mit einer schlichten Liste ("Aus" + 5/10/15/20/30/45 Sek.). Aenderungen schreiben sofort durch (Live-Save) — keine Race-Condition mehr beim Zurueckschwingen. HandsHeart-Bild und die Frage "Wie viel Zeit schenkst du dir?" sind entfernt, damit das neue Layout auch auf iPhone SE ohne Scrollen passt. Zwei neue semantische Theme-Tokens (`settingCardBackground`, `settingCardBorder`) leiten sich aus `textPrimary` ab und tragen alle drei Themes × Light/Dark automatisch. (Ticket: shared-083)
- **Download-Modal mit Konstellations-Animation** - Beim URL-Import (Browser-Share oder Direkt-Link) erscheint statt des generischen `ProgressView` ein theme-aware Modal mit pulsierendem Kern und 5 orbitalen Lichtpunkten. Cancel-Button bricht den Download sofort ab und das Modal verblasst mit 200ms Fade. Animation pausiert im Hintergrund (`scenePhase != .active`) zum CPU-Schutz und nimmt den Lauf nach dem Aufwachen ohne Sprung wieder auf (Elapsed-Akkumulator). Konstellation und Cancel-Pill nutzen `theme.interactive`, Card nutzt `theme.cardBackground`/`cardBorder` — alle drei Themes × Light/Dark out-of-the-box. (Ticket: shared-082)
- **Danke-Screen ueberlebt App-Termination** - Wenn eine gefuehrte Meditation natuerlich endet und iOS die App anschliessend suspendiert oder terminiert, erscheint beim naechsten Oeffnen der App der Danke-Screen. Der Marker wird via `@SceneStorage` gespeichert und bleibt bis zum expliziten Schliessen oder Start einer neuen Meditation erhalten. Aktive Abbrechvorgaenge (Schliessen-Button, Audio-Konflikt) hinterlassen keinen Marker. (Ticket: shared-080)
- **Empty State + Content Guide** - Die leere Bibliothek begruesst Nutzer mit einem Waveform-Glow-Icon, einer Titel-/Body-Botschaft und zwei CTAs: "Meditation importieren" oeffnet den Document Picker, "Wo finde ich Meditationen?" oeffnet ein neues Sheet mit kuratierten, kostenlosen Quellen pro Locale. Ein neues `info.circle`-Icon in der Toolbar macht den Guide auch bei gefuellter Liste erreichbar. Source-Inhalte (Name, Autor, Beschreibung, Host, URL) liegen pro Locale in `meditation_sources.json`. Links oeffnen im System-Browser, kein Tracking. (Ticket: shared-039)
- **Import-Anleitungen im Content Guide** - Das Quellen-Sheet zeigt zwei Banner-Karten direkt unter dem Intro: "So importierst du aus dem Browser" und "So importierst du aus deinen Dateien". Tap auf einen Banner pusht eine Anleitungs-View mit Eyebrow, Titel und drei nummerierten Schritten (mit Verbindungslinie zwischen den Badges). Native Chevron-Left Back-Button kehrt zur Quellenliste zurueck. Drei neue semantische Theme-Tokens (`accentBannerBackground`, `accentBannerBorder`, `accentBubbleBackground`) leiten sich aus `interactive` ab und tragen alle drei Themes (Kerzenschein/Wald/Mondlicht) automatisch. Kein Tracking. (Ticket: shared-039b)

### Added (Android)
- **Atemkreis-Player fuer Guided Meditations** - Analog zu iOS: der Player ist auf eine Geste reduziert (Pause/Play in der Hauptphase). Auto-Start beim Oeffnen, kein initialer Play-Tap. Slider, Skip ±10 s und Elapsed-Anzeige sind weg. Der zentrale Atemkreis (280 dp, 240 dp auf compact-height-Geraeten) zeigt drei Schichten: statischer Track (Material `outline`), Restzeit-Bogen (waechst mit Fortschritt) mit kleiner „Sonne" am vorderen Bogen-Ende und atmender Glow (~16 s Zyklus, easeInOut, kontinuierlich, unabhaengig vom Audio — auch bei Pause weiter, via `rememberInfiniteTransition`). In der Hauptphase sitzt ein Glas-Pause-Button mittig im Glow (semitransparenter Fill + duenner Akzent-Border als spec-konformer Backdrop-Blur-Fallback); bei Pre-Roll bleibt der Ring leer und der Countdown laeuft im Inneren mit dem Hint "GLEICH GEHT'S LOS" unter dem Ring. Restzeit-Label "NOCH 8:32 MIN" als ruhiges, sekundaeres Label. Bei aktiver System-Reduce-Motion (`Settings.Global.TRANSITION_ANIMATION_SCALE == 0`) laeuft die Atem-Animation nicht; der Restzeit-Bogen aktualisiert sich weiterhin. Sanfter Tick-Haptic beim Pause-Tap. (Ticket: shared-087)
- **Danke-Screen ueberlebt App-Termination** - Wenn eine gefuehrte Meditation natuerlich endet und das System die App anschliessend beendet, erscheint beim naechsten Oeffnen der App der Danke-Screen. Der Marker wird via `SavedStateHandle` in einem activity-scoped ViewModel gespeichert und bleibt bis zum expliziten Schliessen oder Start einer neuen Meditation erhalten. Aktive Abbrechvorgaenge (Schliessen-Button, Audio-Konflikt) hinterlassen keinen Marker. (Ticket: shared-080)
- **Empty State + Content Guide** - Die leere Bibliothek zeigt ein Waveform-Glow-Icon, Titel/Body und zwei CTAs: "Meditation importieren" oeffnet den Storage-Access-Picker, "Wo finde ich Meditationen?" oeffnet einen `ModalBottomSheet` mit kuratierten Quellen pro Locale. Ein zusaetzlicher Info-Button in der Top-App-Bar macht den Guide auch bei gefuellter Liste erreichbar. Source-Inhalte liegen in `assets/meditation_sources.json`. Links oeffnen via `Intent.ACTION_VIEW` im System-Browser, kein Tracking. (Ticket: shared-039)
- **Download-Modal mit Konstellations-Animation** - Beim URL-Import (Browser-Share oder URL-Share) erscheint statt des generischen `CircularProgressIndicator` ein theme-aware Modal mit pulsierendem Kupfer-Kern und 5 orbitalen Lichtpunkten. Cancel-Button bricht den Download ab und schliesst das Modal sofort — neue `UrlAudioDownloaderProtocol.cancel()`-API uebersetzt den Abbruch in `Result.failure(CancellationException)`, sodass der Error-Dialog dabei nicht erscheint. Animation pausiert im Hintergrund (`Lifecycle.Event.ON_PAUSE`) zum CPU-Schutz. (Ticket: shared-082)

## [2.1.0] - 2026-04-10

### Fixed (iOS)
- **Tab-Bar aktiver Tab besser erkennbar** - Inaktive Tabs erhalten explizite Farbe (textSecondary@50% Opacity) statt iOS-System-Default. Aktiver Tab ist jetzt auf allen Themes (Light + Dark) sofort erkennbar. UIKit-Bridge wird bei Theme-Wechsel korrekt aktualisiert (Ticket: ios-038)

### Changed (iOS)
- **Legacy Timer-Settings-Store aufgeraeumt** - `UserDefaultsTimerSettingsRepository` ist jetzt read-only (nur Migration). `save()`, `TimerSettingsRepository`-Protocol, `TimerEffect.saveSettings` und tote `hasSeenSettingsHint`-Tests entfernt. `PraxisRepository` ist alleinige Quelle fuer Timer-Settings. (Ticket: ios-039)
- **AudioService als einzelne geteilte Instanz** - `TimerViewModel`, `GuidedMeditationsListViewModel` und `PraxisEditorViewModel` teilen sich jetzt eine `AudioService`-Instanz statt je eine eigene zu erstellen. Behebt strukturelle Bugs: falscher Session-Release durch fremde Instanz und Conflict-Handler-Überschreibung im `AudioSessionCoordinator`. `StillMomentApp` erstellt die Instanz einmalig in `init()` und gibt sie per Constructor-Injection weiter. (Ticket: ios-040)

### Added (iOS)
- **Vibration als Gong-Signal** - "Vibration" ist jetzt als Gong-Option auswaehlbar (Start/Ende-Gong und Intervall-Gong). Bei aktiver Vibrations-Option wird kein Ton abgespielt, der Lautstaerke-Slider wird ausgeblendet. Funktioniert auch auf dem Lock Screen (aktive AVAudioSession durch Keep-Alive). Antippen der Option loest eine Haptic-Vorschau aus. (Ticket: shared-076)
- **Share Sheet Import** - Audio-Dateien (MP3, M4A) koennen ueber das System-Share-Sheet direkt an Still Moment gesendet werden — aus Safari, Mail, WhatsApp oder anderen Apps. Die App oeffnet sich, zeigt die Import-Typ-Auswahl und importiert die Datei in die Bibliothek. Bei URL-Shares (z.B. direkter MP3-Link aus Safari) wird die Datei automatisch heruntergeladen. Duplikate werden mit Titel und Lehrername erkannt (Ticket: shared-046)
- **Long-Press Preview in der Meditations-Bibliothek** - Play-Icon in der Meditationsliste kann lang gedrueckt werden, um eine Audio-Vorschau abzuspielen. Loslassen stoppt die Wiedergabe mit kurzem Fade-out. Visuelles Feedback (Scale-Effekt) und haptisches Feedback beim Start (Ticket: shared-075)

### Added (Android)
- **Vibration als Gong-Signal** - "Vibration" ist jetzt als Gong-Option auswaehlbar (Start/Ende-Gong und Intervall-Gong). Bei aktiver Vibrations-Option wird kein Ton abgespielt, der Lautstaerke-Slider wird ausgeblendet. (Ticket: shared-076)
- **Long-Press Preview in der Meditations-Bibliothek** - Play-Icon in der Meditationsliste kann lang gedrueckt werden (~0.5s), um eine Audio-Vorschau abzuspielen. Tippen auf das Stop-Icon beendet die Wiedergabe mit kurzem Fade-out (~0.3s). Haptisches Feedback beim Start. (Ticket: shared-075)

## [2.0.0] - 2026-03-05

### Fixed (Android)
- **Custom Audio korrekt aufgeloest** - Custom Einstimmungen und Klangatmosphaeren wurden in Pills, Editor und TimerReducer nicht erkannt, weil nur der Built-in-Katalog geprueft wurde. Neue AttunementResolver und SoundscapeResolver loesen IDs transparent auf — egal ob built-in oder importiert (Ticket: shared-074)
- **Custom Einstimmung im Timer** - Custom Einstimmung (Attunement) wurde als "No introduction" angezeigt, weil TimerViewModel parallel von SettingsDataStore und PraxisDataStore las und SettingsDataStore custom UUIDs herausfilterte. PraxisDataStore ist jetzt Single Source of Truth fuer Timer-Settings (Ticket: android-074)
- **Custom Audio Resolution** - Einheitliche Resolver (`AttunementResolver`, `SoundscapeResolver`) fuer transparente Aufloesung von Built-in und importierten Audio-IDs. Infrastructure-Implementierungen mit Hilt DI, Test-Mocks und Unit-Tests (Ticket: shared-074)

### Fixed (iOS)
- **Custom Audio Resolution** - Einheitliche Resolver (`AttunementResolver`, `SoundscapeResolver`) fuer transparente Aufloesung von Built-in und importierten Audio-IDs. Timer-Reducer, Pill-Anzeige und Playback nutzen jetzt zentrale Resolver statt duplizierter Katalog-Lookups. Behebt: Custom Einstimmungen wurden im Reducer nicht erkannt, Pill-Labels zeigten Fallback-Text (Ticket: shared-074)
- **Custom Soundscape Playback** - `AudioService` convenience init fehlte `CustomAudioRepository`, eigene Soundscapes spielten nicht ab (Ticket: shared-065)

### Changed (iOS)
- **Datei-Import mit Typ-Auswahl** - Beim Teilen einer Audio-Datei mit der App erscheint ein Auswahl-Sheet mit drei Optionen: Gefuehrte Meditation, Klangkulisse oder Einstimmung. Nach der Auswahl navigiert die App zur passenden Stelle und oeffnet die Edit-View. Laufende Meditationen (Timer und Gefuehrte) werden automatisch beendet (Ticket: shared-073)
- **Einstimmung Toggle statt Picker-Option** - Einstimmungs-Auswahl im Praxis-Editor nutzt jetzt ein Toggle-Pattern (an/aus) mit bedingter Liste statt einer Picker-Option "Ohne Einstimmung", konsistent mit dem Vorbereitungszeit-Muster (Ticket: shared-072)
- **Sound-Auswahl UX-Konsistenz** - Hintergrundklang- und Einstimmungs-Listen mit Overflow-Menue (3 Punkte) fuer Custom Audio, permanenten Icons links mit farblicher Hervorhebung bei Auswahl, und Hoerprobe fuer Einstimmungen beim Antippen (Ticket: shared-069)
- **Guided-Meditation-Einstellungen in globale Settings verschoben** - Vorbereitungszeit ist jetzt im Settings-Tab unter "Geführte Meditationen" konfigurierbar (Ticket: shared-070)
  - Settings-Button in der Bibliotheks-Navigationsleiste entfernt
  - Import-Button (Plus) rechtsbündig in der Navigationsleiste
  - Settings-Tab-Icon durch Guided-Meditations-Icon (`music.note.list`) ersetzt
- **Tab "Bibliothek" umbenannt zu "Meditationen"** - Tab-Label und Accessibility-Label aktualisiert, Icon von `music.note.list` auf `waveform` geaendert (Ticket: shared-071)
- **Praxis vereinfacht zu Einzelkonfiguration** - Kein Pill-Button, kein Auswahl-Sheet, keine benannten Presets mehr; stattdessen zeigt der Timer-Screen unter dem Duration-Picker tappbare Konfigurationspills, die direkt in den Editor fuehren (Ticket: shared-068)
  - Konfigurationspills zeigen: Vorbereitung, Start-Gong, Hintergrundklang, Einstimmung (falls aktiv), Intervall-Gong-Status
  - Antippen oeffnet den Praxis-Editor via Push-Navigation (kein Sheet)
  - Editor ohne Name-Feld und ohne Loeschen-Button
  - PraxisRepository vereinfacht auf `load()`/`save()`, Migration aus altem Multi-Praxis-Format erhalten
- **Praxis-Editor ersetzt Settings-Sheet** - Alle Timer-Konfigurationen leben jetzt im Praxis-Editor statt im alten Settings-Sheet (Ticket: shared-064)
- **Settings-Gear-Button entfernt** - Timer-Screen zeigt keinen Zahnrad-Button mehr

### Added (iOS)
- **Timer Completion Screen** – Nach Ablauf des Meditationstimers erscheint ein warmherziger Danke-Screen mit Herz-Icon statt der leeren 00:00-Anzeige, sanfter Slide-in-Animation und "Zurueck"-Button (Ticket: shared-052)
- **Zen-Modus** – Tab-Bar wird bei laufender Meditation fliessend ausgeblendet (Timer und Geführte Meditationen), maximale Immersion ohne ablenkende UI-Elemente (Ticket: shared-066)
- **Custom Audio Import** - Eigene Audio-Dateien (MP3, M4A, WAV) als Soundscapes und Einstimmungen importieren (Ticket: shared-065)
  - "Eigene Datei importieren" in Soundscape- und Einstimmungs-Subscreens
  - Sektion "Meine Klaenge" / "Meine Einstimmungen" mit Auswahl und Loeschen
  - Bestaetigungsdialog mit Praxis-Verwendungswarnung beim Loeschen
  - Betroffene Praxis-Presets fallen nach Loeschen auf Stille/Keine Einstimmung zurueck
  - Dauer-Erkennung automatisch; bei Fehler "Unbekannt"
- **Fullscreen Praxis-Editor** - Neuer Editor mit Sektionen fuer Vorbereitung, Audio und Gongs (Ticket: shared-064)
  - Einleitungs-, Hintergrund-Sound-, Gong- und Intervall-Gong-Subscreens im Praxis-Editor
- **Praxis-Auswahl auf Timer Screen** - Pill-Button zeigt aktive Praxis und öffnet Auswahl-Sheet mit allen gespeicherten Praxis-Presets (Ticket: shared-063)
  - Pill-Button "Praxis: [Name]" im Idle-Zustand oberhalb des Titels
  - Bottom Sheet mit allen Praxis-Presets, Checkmark bei aktiver Praxis
  - Kontextmenü pro Eintrag (Bearbeiten, Löschen mit Bestätigung)
  - "Neue Praxis erstellen" Button am Ende der Liste
  - Auswahl lädt Konfiguration (Gong, Hintergrund, Dauer etc.) und schließt Sheet
  - TimerViewModel: neue `applyPraxis()` Methode und `displayPraxisName` Computed Property
- **Geführte Meditation Abschluss-Screen** - Nach natürlichem Audio-Ende erscheint ein Completion-Screen statt der Player-Controls (Ticket: shared-053)
  - Herz-Icon (gefüllt, Indigo-Ton) in kreisförmigem Container als visuelles Zentrum
  - Headline "Vielen Dank" (DE) / "Thank you" (EN), zentriert
  - Untertitel "Schön, dass du dir diese Zeit genommen hast." (DE/EN)
  - Einziger Button "Zurück" – schliesst den Player, kehrt zur Bibliothek zurück
  - Slide-in-from-Bottom Animation mit Fade-in beim Übergang
  - Player-Controls, Slider, Zeitanzeige und X-Button im Completion-Zustand ausgeblendet
  - Kein Meditationstitel im Completion-Zustand (Stille nach der Praxis)
  - Bei manuellem Schliessen (X-Button während Playback) kein Completion-Screen
  - Visuell konsistent mit Timer-Completion-Screen (shared-052)
  - Lokalisiert (DE + EN)
- **Praxis-Datenmodell** - Neues Domain-Modell für benannte, speicherbare Timer-Konfigurationen (Ticket: shared-062)
  - `Praxis`: Immutables Value Object mit UUID, Name und allen Timer-Feldern (1:1 zu MeditationSettings)
  - `PraxisRepository`-Protokoll: CRUD-Operationen, aktive Praxis-ID, Mindestens-eine-Praxis-Invariante
  - Migration-Initializer: `Praxis(migratingFrom: MeditationSettings)` für spätere Settings-Migration
  - `shortDescription`: Berechnete Kurzbeschreibung (z.B. "10 Min · Stille · Tempelglocke · 15s Vorbereitung")
  - `UserDefaultsPraxisRepository`: JSON-basierte Persistenz in UserDefaults mit automatischer Migration bestehender MeditationSettings
- **Einstellungen-Tab** - Neuer dritter Tab mit App-weiten Einstellungen (Ticket: shared-061)
  - Tab-Bar zeigt 3 Tabs: Timer, Bibliothek, Einstellungen (`gearshape`-Icon)
  - Einstellungen-Tab: Sektion "Erscheinungsbild" (Theme, Darstellungsmodus)
  - Einstellungen-Tab: Sektion "Info & Rechtliches" (Klang-Nachweise, Datenschutz, App-Version)
  - Theme und Darstellungsmodus aus Timer-Settings-Sheet entfernt (leben nur noch im Einstellungen-Tab)
  - Klang-Nachweise: Statischer Screen mit Pixabay-Quellen aller Sounds
  - Datenschutz: Link zur App-Website
  - Tab-Auswahl wird persistiert (letzter Tab bei Neustart wiederhergestellt)

### Changed (iOS)
- **TimerDisplayState eliminiert** - Computed Properties (`formattedTime`, `isPreparation`, `isRunning`) als Extensions auf `MeditationTimer` statt eigener DisplayState-Struct
  - ViewModel haelt direkt `MeditationTimer?` (nil = idle) statt `TimerDisplayState`
  - Reducer vereinfacht zum reinen Effect Mapper: `(Action, TimerState, Settings) -> [TimerEffect]` (kein State-Return mehr)
  - `.tick`-Action im Reducer entfaellt, kein Felder-Kopieren mehr
  - State-Transitions (endGong→completed, reset→nil) als Effects modelliert — alle Entscheidungen zentral im Reducer
  - `currentAffirmationIndex` und `errorMessage` verbleiben im ViewModel (UI-only State)
  - Ticket: shared-057

### Changed (Android)
- **Datei-Import mit Typ-Auswahl** - Beim Teilen einer Audio-Datei mit der App erscheint ein Auswahl-Sheet mit drei Optionen: Gefuehrte Meditation, Klangkulisse oder Einstimmung. Laufende Meditationen werden automatisch beendet (Ticket: shared-073)
- **PraxisEditor Auto-Save** - Änderungen werden beim Zurücknavigieren automatisch gespeichert, ohne explizite Abbrechen/Fertig-Buttons (Ticket: android-073)
  - TopAppBar zeigt Zurück-Pfeil statt Cancel/Done-Buttons
  - System-Back und Zurück-Pfeil speichern Änderungen implizit (iOS Settings-Pattern)
- **Dauer-Picker aus PraxisEditor entfernt** - Die Dauer wird nur noch auf dem Timer-Hauptscreen eingestellt, nicht mehr redundant im Editor (Ticket: android-065)
- **Sound-Auswahl UX-Konsistenz** - Hintergrundklang- und Einstimmungs-Listen mit Overflow-Menue (3 Punkte) fuer Custom Audio, permanenten Icons links mit farblicher Hervorhebung bei Auswahl, und Hoerprobe fuer Einstimmungen beim Antippen (Ticket: shared-069)
- **Guided-Meditation-Einstellungen in globale Settings verschoben** - Vorbereitungszeit ist jetzt im Settings-Tab unter "Geführte Meditationen" konfigurierbar (Ticket: shared-070)
  - Settings-Button in der Bibliotheks-Navigationsleiste entfernt
  - Import-Button (Plus) rechtsbündig in der Navigationsleiste
- **Tab "Bibliothek" umbenannt zu "Meditationen"** - Tab-Label aktualisiert, Icon von `LibraryMusic` auf `GraphicEq` (Waveform) geaendert (Ticket: shared-071)
- **Einstimmungs-Einstellung als Toggle** – Statt Picker mit "Keine"-Option zeigt die Einstimmungs-Sektion jetzt einen Toggle (an/aus) mit bedingtem Inhalts-Picker, konsistent mit dem Vorbereitungszeit-Pattern (Ticket: shared-072)
- **Zen-Modus** - Bottom Navigation Bar gleitet bei laufender Meditation fliessend nach unten aus dem Bildschirm (350ms EaseInOut-Animation statt abruptem Ein-/Ausblenden) (Ticket: shared-066)
- **TimerDisplayState eliminiert** - ViewModel haelt direkt `MeditationTimer?` statt `TimerDisplayState` Data Class
  - Reducer vereinfacht zum reinen Effect Mapper: `(Action, TimerState, Int, Settings) -> List<TimerEffect>` (kein State-Return mehr)
  - `.tick`-Action und `.selectDuration`-Action aus Reducer entfernt, kein Felder-Kopieren mehr
  - State-Transitions (StartGong->Running, EndGong->Completed) als Effects modelliert
  - `currentAffirmationIndex` und `errorMessage` verbleiben im ViewModel (UI-only State)
  - Ticket: shared-057

### Added (Android)
- **Background Sound Library erweitert** - Sound-Katalog von 2 auf 5+ Optionen erweitert (Wald, Regen, Ozean, Voegel), Architektur auf datengetriebenes JSON-Muster umgestellt analog zu iOS (Ticket: android-072)
- **Timer Completion Screen** - Nach Ablauf des Meditationstimers erscheint ein warmherziger Danke-Screen mit Herz-Icon, sanfter Slide-in-Animation und "Zurueck"-Button statt der leeren 00:00-Anzeige (Ticket: shared-052)
- **Geführte Meditation Abschluss-Screen** – Nach natürlichem Audio-Ende erscheint ein Completion-Screen: Herz-Icon, "Vielen Dank", Untertitel, "Zurück"-Button mit Slide-in-Animation. Player-Controls, Slider und X-Button im Completion-Zustand ausgeblendet. Visuell konsistent mit Timer-Completion-Screen (Ticket: shared-053)
- **Fullscreen Praxis-Editor** - Neuer Editor mit Sektionen fuer Vorbereitung, Audio und Gongs (Ticket: shared-064)
  - Einleitungs-, Hintergrund-Sound-, Gong- und Intervall-Gong-Subscreens
  - Settings-Zahnrad auf Timer-Screen durch Konfigurationspills ersetzt
  - TimerViewModel laedt Konfiguration aus PraxisRepository statt SettingsRepository
- **Custom Audio Import** - Eigene Audio-Dateien (MP3, M4A, WAV) als Soundscapes und Einstimmungen importieren (Ticket: shared-065)
  - "Eigene Datei importieren" in Soundscape- und Einstimmungs-Subscreens via SAF File Picker
  - Sektion "Meine Klaenge" / "Meine Einstimmungen" mit Auswahl und Loeschen
  - Overflow-Menue (3 Punkte) pro Custom-Audio-Eintrag mit Loeschen-Option
  - Bestaetigungsdialog mit Praxis-Verwendungswarnung beim Loeschen
  - Betroffene Praxis faellt nach Loeschen auf Stille/Keine Einstimmung zurueck
  - Dauer-Erkennung automatisch via MediaMetadataRetriever; bei Fehler "Unbekannt"
  - AudioService: `startBackgroundAudioFromFile()` und `playIntroductionFromFile()` fuer Custom-Audio-Wiedergabe

### Changed (iOS & Android)
- **tick() emittiert Domain Events** - `MeditationTimer.tick()` gibt jetzt `(MeditationTimer, [TimerEvent])` zurueck statt nur `MeditationTimer`
  - Neues `TimerEvent`-Enum: `.preparationCompleted`, `.meditationCompleted`, `.intervalGongDue`
  - Neues `IntervalSettings`-Struct/Data Class fuer Intervall-Gong-Konfiguration an tick()
  - Intervall-Gong-Erkennung ins Domain-Modell verschoben (vorher im ViewModel)
  - ViewModel: `previousState`, `handlePhaseTransitions()`/`handleStateTransition()`, `checkIntervalGongs()`/`checkIntervalGong()` entfernt
  - `intervalGongPlayedForCurrentInterval` aus TimerDisplayState entfernt
  - `.intervalGongPlayed` Action entfernt, `markIntervalGongPlayed()` aus TimerServiceProtocol/TimerRepository entfernt
  - Ticket: shared-056

### Changed (iOS & Android)
- **EndGong-Phase im Timer-Zustandsautomaten** - Wenn der Timer 0 erreicht, wechselt er in `.endGong` statt direkt nach `.completed`
  - Completion-Gong spielt vollstaendig aus bevor die "Meditation beendet"-Ansicht erscheint
  - iOS: Audio-Session bleibt waehrend des End-Gongs aktiv (Keep-Alive)
  - Android: Foreground Service bleibt waehrend des End-Gongs aktiv (Notification sichtbar)
  - Neuer Zustand `.endGong` und neue Action `.endGongFinished` (Audio-Callback)
  - Neues Computed Property `isActive` auf `TimerDisplayState` (schliesst EndGong ein)
  - Ticket: shared-055

### Changed (iOS & Android)
- **Preview-Audio von Timer-Lifecycle getrennt** - Gong- und Hintergrund-Vorhoeren nutzt eigene Audio-Session (.preview / PREVIEW) statt Timer-Session
  - Kein Session-Lifecycle-Leck mehr (Preview gibt Session nach Abschluss frei)
  - Preview startet kein Keep-Alive
  - Bei Timer-Start wird laufendes Preview via Conflict Handler gestoppt
  - Ticket: shared-054
- **Keep-Alive strukturell abgesichert** - Lautlose Audio-Datei laeuft jetzt durchgehend von Timer-Start bis Timer-Ende
  - Neue API: `activateTimerSession()` / `deactivateTimerSession()` statt verstreuter Start/Stop-Aufrufe
  - Keep-Alive wird nicht mehr bei Audio-Transitions gestoppt/gestartet (Always-On)
  - Nach Audio-Unterbrechung (Anruf, Siri): Keep-Alive wird automatisch neu gestartet
  - Verhindert App-Suspension bei Audio-Transitions (bekannte Bugs Nov 2025 - Feb 2026)
  - Ticket: shared-059

### Added (iOS & Android)
- **Optionale Einleitung fuer Meditationstimer** - Gefuehrte Einleitung (z.B. Atemuebung) vor der stillen Meditation
  - Neue Section "Einleitung" in den Timer-Einstellungen (zwischen Gong und Intervallklaenge)
  - Erste Einleitung: "Atemuebung" (ID: breath, Dauer: 1:35, Deutsch)
  - Einleitung startet erst nach dem Start-Gong (sequenziell, nicht gleichzeitig)
  - Einleitungszeit zaehlt zur Gesamtmeditationszeit
  - Hintergrund-Sound und Intervall-Gongs starten erst nach der Einleitung
  - Section wird nur angezeigt wenn Einleitungen fuer die Geraetesprache verfuegbar sind
  - Bei Sprachwechsel: Fallback auf "Keine" wenn Einleitung nicht mehr verfuegbar
  - Lokalisiert (DE + EN)
  - Ticket: shared-050

## [1.10.0] - 2026-02-12

### Added (iOS & Android)
- **Flexible Intervallklänge** - Intervallklänge frei konfigurierbar (1-60 Min.)
  - Drei Modi: Regelmäßig, Nach Start, Vor Ende
  - Eigener Sound für Intervallklänge (5 Optionen inkl. "Sanfter Intervallton")
  - Stepper (1-60 Min.) statt fester 3/5/10-Auswahl
  - Eigene Lautstärkeregelung und Sound-Vorschau
  - Dynamische Beschreibung zeigt aktuelle Konfiguration
  - Eigene Settings-Section (getrennt von Gong-Section)
  - 5-Sekunden-Schutz verhindert Kollision mit Ende-Gong
  - Bestehende Einstellungen migrieren automatisch
  - Lokalisiert (DE + EN)
  - Ticket: shared-049

### Removed (iOS & Android)
- **Timer Pause-Button entfernt** - Meditation Timer hat keinen Pause/Resume-Button mehr
  - Laufende Meditation kann nur ueber Close (X) beendet werden
  - State Machine vereinfacht: Running geht nur noch zu Completed oder Idle
  - Guided Meditation Player behaelt Play/Pause (Audio-Steuerung, nicht Meditation-Pause)
  - Nicht mehr benoetigte Lokalisierungs-Strings entfernt (DE + EN)
  - Ticket: shared-048

### Improved (Android)
- **Semantische Farben in Views** - Alle Views nutzen jetzt die eigenen semantischen Farbrollen statt Material3-Defaults
  - Timer-Ring: `progress`-Farbe statt `primary`
  - Toggle/Slider inaktiver Track: `controlTrack`-Farbe (WCAG >= 3:1)
  - Card-Hintergruende: `cardBackground` statt `surfaceVariant`
  - Dark Mode: Cards zeigen subtilen Border (`cardBorder`), Light Mode: transparent
  - Betrifft: TimerFocusScreen, SettingsSheet, GuidedMeditationSettingsSheet, GuidedMeditationPlayerScreen, MeditationListItem, GeneralSettingsSection
  - Ticket: android-063

### Improved (iOS)
- **Theme-Picker Icons + Haptic Feedback** - SF-Symbol-Icons (flame, leaf.fill, moon.fill) fuer visuelle Theme-Orientierung im Picker + Haptic Feedback bei Theme-Wechsel
  - Ticket: shared-034
- **Card Visual Separation** - Meditations-Cards heben sich visuell klar vom Gradient-Hintergrund ab
  - Light Mode: weicher Drop-Shadow fuer moderne Tiefenwirkung
  - Dark Mode: subtiler Border (0.5pt, aufgehellt) fuer klare Kartengrenzen
  - Neue semantische Farbrolle `cardBorder` und Opacity-Token `opacityCardShadow`
  - Einheitlicher `cardRowBackground()` ViewModifier fuer alle Listen-Views
  - Ticket: ios-035

### Fixed (iOS)
- **Toggle/Slider Theme-Sichtbarkeit** - WCAG-konforme Kontrastfarben fuer Toggle- und Slider-Controls
  - Neue semantische Farbrolle `controlTrack` fuer inaktive Control-Tracks (>= 3:1 Kontrast gegen cardBackground)
  - Custom ToggleStyle mit Theme-Farben (On = `interactive`, Off = `controlTrack`)
  - UISlider maximumTrackTintColor folgt dem Theme via UIAppearance
  - Betrifft Timer-Settings (2 Toggles, Volume-Slider) und Guided-Meditation-Settings (1 Toggle)
  - Ticket: ios-036
- **Picker-Label Theme-Farben** - Alle Picker-Labels in den Settings nutzen jetzt das Typography-System
  - Labels "Dauer", "Gong-Ton", "Intervall", "Klang", "Farbthema" sind in allen Themes gut lesbar
  - Settings-Hint-Tooltip Shadow nutzt Theme-Farbe statt hardcodiertem Schwarz
  - Ticket: ios-034

### Added (iOS)
- **File Association ("Oeffnen mit")** - MP3- und M4A-Dateien koennen aus der Files-App direkt mit Still Moment geoeffnet werden
  - Long-Press auf Audio-Datei → "Oeffnen mit" → Still Moment
  - Import ueber bestehenden Flow (Datei kopieren, Metadaten extrahieren, Library aktualisieren)
  - Duplikat-Erkennung ueber Dateiname + Dateigroesse
  - Fehlermeldungen fuer korrupte Dateien und nicht unterstuetzte Formate
  - Lokalisiert (DE + EN)
  - Ticket: shared-045

### Improved (iOS & Android)
- **Settings Appearance Section** - Section-Header von "Allgemein" zu "Erscheinungsbild" umbenannt
  - Sichtbares Label "Darstellung" ueber dem System/Hell/Dunkel-Picker
  - Ticket: shared-042

### Added (iOS & Android)
- **Appearance Mode Selection** - Darstellungsmodus (System / Hell / Dunkel) in den Einstellungen
  - Segmented Control in der Erscheinungsbild-Section neben dem Theme-Picker
  - "System" folgt dem Geraete-Setting (bisheriges Verhalten, Default)
  - "Hell"/"Dunkel" erzwingt den jeweiligen Modus unabhaengig vom System
  - Auswahl wird persistent gespeichert und wirkt sofort
  - Lokalisiert (DE + EN)
  - Ticket: shared-041

### Added (iOS & Android)
- **Customizable Color Themes** - 3 Farbthemen (Candlelight, Forest, Moon) mit automatischem Light/Dark Mode
  - 6 Paletten (3 Themes x light/dark), Farben folgen dem System-Setting
  - Theme-Auswahl in beiden Settings-Sheets (Timer + Library)
  - Wiederverwendbare "Allgemein"-Section fuer app-weite Einstellungen
  - Sofortiger Farbwechsel bei Theme-Auswahl (Gradient, Buttons, Text, TabBar)
  - Theme-Wahl wird persistent gespeichert (iOS: @AppStorage, Android: DataStore)
  - Lokalisiert (DE + EN)
  - Ticket: shared-032
- **Finalisierte Dark Mode Paletten** - Alle 6 Paletten mit echten, abgestimmten Farbwerten
  - Candlelight: Morning Glow (light) / Evening Cocoa (dark)
  - Forest: Woodland Floor (light) / Deep Woods (dark)
  - Moon: Sterling Silver (light) / Midnight Shimmer (dark)
  - Visuell konsistent zwischen iOS und Android (identische RGB-Werte)
  - WCAG 2.1 AA Kontrast validiert (alle Kombinationen ≥ 4.5:1)
  - Ticket: shared-033, shared-035

### Technical (iOS & Android)
- **Zentrales Typography System** - Semantische Typografie-Rollen mit automatischer Dark Mode Halation-Kompensation
  - 20 TypographyRole-Rollen (Timer, Headings, Body, Settings, Player, List, Edit)
  - Font Weight wird im Dark Mode automatisch eine Stufe schwerer (verhindert optisch duennere Schrift)
  - iOS: `.themeFont(.screenTitle)` ViewModifier mit `@Environment`-Integration
  - Android: `TypographyRole.ScreenTitle.textStyle()` Composable mit Nunito Variable Font
  - Unit Tests fuer Halation-Kompensation und Rollen-Eindeutigkeit
  - Ticket: shared-037

### Technical (iOS)
- **UIKit-Control-Rebuild** - Slider und Picker(.segmented) werden bei Theme-Wechsel via `.id(theme)` neu erstellt, damit UIAppearance-Aenderungen greifen
- **Theme-Architektur** - Migration von statischen Color-Properties zu @Environment-basiertem ThemeColors-System
  - ThemeColors struct + EnvironmentKey fuer reaktive Farben
  - ThemeRootView resolved Theme + colorScheme und injiziert in Environment
  - ViewModifier-Bridge fuer ButtonStyle/Font+Theme (Call Sites unveraendert)
  - Asset Catalog Colorsets durch Inline-RGB in ThemeColors+Palettes ersetzt

### Technical (Android)
- **Theme-Architektur** - Material3 ColorScheme-Mapping fuer 3 Themes
  - 6 ColorSchemes mit resolveColorScheme() Funktion
  - Dynamische StatusBar/NavigationBar-Farben via SideEffect
  - GeneralSettingsSection als wiederverwendbare Compose-Component

## [1.9.1] - 2026-01-23 (iOS Bugfix)

### Added (iOS)
- **Fastlane deliver für App Store** - Automatisierte Store-Uploads
  - `deliver` Lane für Metadata und Screenshots konfiguriert
  - Metadata-Verzeichnis mit Beschreibungen (DE, EN-GB)
  - Release und TestFlight Upload Lanes
  - Setup-Anleitung in `dev-docs/guides/fastlane-ios.md`
  - Ticket: shared-026

### Fixed (iOS)
- **App-Suspendierung bei Vorbereitungszeit** - App bleibt jetzt im Hintergrund aktiv
  - Bug: Bei geführten Meditationen mit Vorbereitungszeit wurde die App suspendiert, wenn der Bildschirm während des Countdowns gesperrt wurde
  - Ursache: silence.m4a wurde vom System nicht als legitime Audio-Wiedergabe erkannt
  - Lösung: silence.mp3 Format + Repository-basierter Lookup für Audio-Dateinamen

- **Countdown-Timer bei gesperrtem Bildschirm** - Guided Meditation startet jetzt zuverlässig
  - Bug: Bei geführten Meditationen mit Vorbereitungszeit startete die MP3 nicht, wenn der Bildschirm während des Countdowns gesperrt wurde
  - Ursache: `Timer.publish(on: .main, in: .common)` wird von iOS pausiert bei gesperrtem Bildschirm
  - Lösung: `DispatchSourceTimer` statt `Timer.publish` in `SystemClock.swift` - läuft auf DispatchQueue und ist von RunLoop-Mode unabhängig

### Technical (iOS)
- Screenshot-Tests verwenden jetzt Launch Arguments statt ScreenshotSettingsConfigurer
  - `-DisablePreparation` Flag für konsistente Screenshots
  - Ticket: ios-030

## [1.9.0] - 2026-01-17

### Added (iOS & Android)
- **Vorbereitungszeit für geführte Meditationen** - Countdown vor MP3-Start
  - Settings-Button (⚙) in Library-Toolbar öffnet Settings-Sheet
  - Toggle für Vorbereitungszeit + Picker für Dauer (5s, 10s, 15s, 20s, 30s, 45s)
  - Countdown-Ring ersetzt Controls während Ablauf
  - Progress-Slider und Zeit-Labels bleiben während Countdown sichtbar
  - Nach Countdown: Stiller Übergang direkt zur MP3 (kein Gong)
  - Einstellung persistent (bleibt für alle MP3s erhalten)
  - Lokalisiert (DE + EN)
  - Unit Tests für State-Machine und Persistence
  - Ticket: shared-023

- **Intervall-Gong-Lautstärkeregler** - Separate Lautstärke für Intervall-Gong
  - Slider erscheint nur wenn Intervall-Gong aktiviert ist
  - Default: 75% (unabhängig von Start/Ende-Gong Lautstärke)
  - Persistiert in MeditationSettings
  - Lokalisiert (DE + EN)
  - Unit Tests für Domain Model
  - Ticket: shared-022

### Added (Shared)
- **Release Notes Skill** - `/release-notes` generiert App Store Release Notes
  - Liest [Unreleased] aus CHANGELOG.md, filtert user-facing Einträge
  - Übersetzt automatisch nach DE + EN
  - Schreibt in Fastlane-Struktur für beide Plattformen
  - Zeichenlimit-Prüfung (Android 500, iOS 4000)
  - Versions-Vorschlag nach Semantic Versioning
  - Aktualisiert CHANGELOG.md nach Bestätigung
  - Ticket: shared-030

### Added (Android)
- **Fastlane supply für Play Store** - Automatisierte Store-Uploads
  - `supply` Lane für AAB/APK Upload konfiguriert
  - Metadata-Verzeichnis mit Beschreibungen (DE, EN)
  - Screenshots-Integration aus Screengrab
  - Ticket: shared-027

### Changed (Android)
- **Screenshot-Migration** - Paparazzi → Fastlane Screengrab
  - Bessere Zuverlässigkeit und Performance
  - Konsistent mit iOS Screenshot-Workflow
  - `make screenshots` für automatische Generierung

### Added (Website)
- **Android Beta Page** - Installationsanleitung für Android Beta
  - Download-Link für APK
  - Schritt-für-Schritt Anleitung
- **Back-to-Home Links** - Navigation auf allen Unterseiten

## [1.8.0] - 2026-01-10 (Settings-Entdeckbarkeit)

### Added (iOS & Android)
- **Neues Settings-Icon** - Intuitiveres Slider-Icon ersetzt Kebab-Menü
  - iOS: `slider.horizontal.3` SF Symbol
  - Android: `Tune` Material Icon
  - Bessere Affordance für Einstellungen
  - Ticket: shared-021

- **Onboarding-Hint für Erstnutzer** - Dezenter Hinweis auf Settings
  - Erscheint beim ersten App-Start mit Fade-Animation
  - Verschwindet nach Antippen des Settings-Icons
  - Persistenz via @AppStorage (iOS) / DataStore (Android)
  - Lokalisiert: "Tippe hier für Einstellungen" / "Tap here for settings"
  - Unit Tests für Hint-State Persistenz
  - Ticket: shared-021

### Changed (Shared)
- **Dokumentation reorganisiert** - Release-Docs in eigenem Ordner
  - `dev-docs/release/` für alle Release-Dokumente
  - Bessere Übersichtlichkeit

### Changed (iOS)
- **App Store Screenshots aktualisiert** - Neue Screenshots für iPhone 17 Pro Max

## [1.7.0] - 2026-01-09 (Gong-Auswahl & Lautstärkeregler)

### Added (iOS & Android)
- **Wählbare Gong-Klänge** - 4 verschiedene Töne für Start, Ende und Intervall
  - Temple Bell, Classic Bowl, Deep Resonance, Clear Strike
  - `GongSound` Domain Model mit lokalisierten Namen (DE/EN)
  - Settings Picker mit automatischer Sound-Vorschau
  - Persistent via `MeditationSettings.startGongSoundId`
  - Vollständige Accessibility Labels und Hints
  - Ticket: shared-016

- **Background-Sound Lautstärkeregler** - Slider zur Anpassung der Hintergrund-Lautstärke
  - Slider erscheint unterhalb der Sound-Auswahl (nur wenn nicht "Stille" gewählt)
  - Slider-Bereich: 0% bis 100%, Standard: 15%
  - Preview in Settings spielt mit aktueller Slider-Lautstärke
  - Lokalisiert: "Volume" / "Lautstärke"
  - Ticket: shared-019

- **Gong-Lautstärkeregler** - Slider zur Anpassung der Gong-Lautstärke
  - Slider immer sichtbar in Gong-Sektion
  - Eine globale Einstellung für alle Gong-Typen (Start, Ende, Intervall)
  - Slider-Bereich: 0% bis 100%, Standard: 100%
  - Lautstärke bleibt bei Sound-Wechsel erhalten
  - Ticket: shared-020

- **Sound-Vorschau in Einstellungen** - 3-Sekunden-Preview mit Fade-Out
  - Preview bei Auswahl von Background-Sounds und Gong-Klängen
  - Gegenseitiges Stoppen (nur ein Preview gleichzeitig)
  - Preview stoppt automatisch beim Schliessen der Settings
  - Ticket: shared-017

- **Konfigurierbare Vorbereitungszeit** - Einstellbare Dauer vor Meditationsbeginn
  - Wählbar: 10, 15, 20 oder 30 Sekunden (Standard: 15)
  - Toggle zum Aktivieren/Deaktivieren
  - Visueller Countdown mit rotierenden Affirmationen
  - Accessibility-Announcements für Dauer
  - Ticket: ios-029, android-057

- **Lock Screen Artwork** - App-Icon bei geführten Meditationen
  - iOS: `LockScreenArtwork` Image Asset, `MPMediaItemPropertyArtwork`
  - Android: `METADATA_KEY_ART` in `MediaSessionManager`
  - Ticket: shared-018

### Changed (Android)
- **Settings Card Layout** - Verbessertes Settings-Design
  - Card-basierte Gruppierung mit visueller Hierarchie
  - Section-Titel außerhalb der Cards
  - Warm Dropdown Styling mit abgerundeten Ecken
  - Ticket: android-059, android-060

- **Sofortiges Settings-Speichern** - Änderungen werden sofort übernommen
  - Kein Save-Button mehr nötig
  - Callback-System für sofortige UI-Updates
  - Ticket: android-058

### Fixed (iOS)
- **Intervall-Gong spielt jetzt mehrfach** - Bug behoben bei dem nur der erste Intervall-Gong spielte
  - `TimerServiceProtocol.markIntervalGongPlayed()` hinzugefügt
  - `TimerViewModel` ruft nach jedem Gong beide State-Tracking-Mechanismen auf
  - Regressionstest `testIntervalGongPlaysMultipleTimes_NotJustOnce` hinzugefügt

### Fixed (Android)
- **Detekt Lint Issues** - Code-Qualitätsprobleme behoben
  - Timer Views und Code-Generierung korrigiert

### Changed (Shared)
- **Ubiquitous Language Alignment** - Einheitliche Begriffe auf beiden Plattformen
  - `countdown` → `preparation` (Vorbereitungszeit)
  - `background_sound` → `soundscape` (Klanglandschaft)
  - Lokalisierungs-Keys vereinheitlicht

## [1.4.0] - 2025-12-26 (Deine Meditations-Bibliothek)

### Added (Android)
- **MediaSession Lock Screen Controls** - Lock Screen und Notification Controls für Guided Meditations
  - `MediaSessionManager` mit MediaSessionCompat für System-Integration
  - `MeditationNotificationManager` für Media-Notifications mit Play/Pause Controls
  - `MeditationPlayerForegroundService` für Background-Playback
  - Now Playing Info auf Lock Screen (Titel, Artist)
  - Play/Pause Controls in Notification und auf Lock Screen
  - Bluetooth/Headphone Button Support (inkl. kabelgebundene Kopfhörer mit ACTION_PLAY_PAUSE)
  - Feature-Parität mit iOS MediaSession

- **Audio Player Screen UI** - Full-screen Player für Guided Meditations
  - `GuidedMeditationPlayerScreen` Composable mit Progress Ring
  - Play/Pause Button mit Icon-Toggle
  - Seek Slider mit Position/Duration Anzeige
  - Skip Forward/Backward (±10 Sekunden)
  - Meditation-Info Header (Teacher, Name)
  - Back Navigation
  - Vollständige Accessibility Labels (DE + EN)

- **TabView Navigation** - Bottom Navigation mit zwei Tabs
  - Tab 1: Timer (Icon: Timer)
  - Tab 2: Library (Icon: LibraryMusic)
  - Separate Navigation pro Tab mit State-Erhaltung
  - Bottom Bar wird im Player ausgeblendet
  - Accessibility Labels für Tab-Navigation (DE + EN)
  - Feature-Parität mit iOS TabView

- **Audio Session Coordinator** - Exklusive Audio-Verwaltung zwischen Features
  - `AudioSource` Enum für Timer und Guided Meditation
  - `AudioSessionCoordinatorProtocol` Interface in Domain Layer
  - `AudioSessionCoordinator` Singleton-Implementierung mit Hilt DI
  - Conflict Handler Pattern für sauberen Audio-Wechsel zwischen Features
  - `AudioService` integriert den Coordinator
  - Unit Tests für alle Coordinator-Funktionen
  - Feature-Parität mit iOS Audio-Koordination

### Changed (Android)
- **Player UI vereinfacht** - Progress-Ring aus Guided Meditation Player entfernt
  - Redundantes UI-Element entfernt (Ring zeigte gleiche Info wie Slider)
  - Zeit-Labels zeigen nun Position und verbleibende Zeit (wie iOS)
  - Layout konsistent mit iOS Player Design

### Fixed (Android)
- **setDataSource Fix** - Guided Meditations spielen nach App-Neustart ab
  - `AudioPlayerService.play()` verwendet nun FileDescriptor statt URI
  - `GuidedMeditationsListScreen` nimmt persistable Permission im Activity Context
  - SAF (Storage Access Framework) URIs behalten Berechtigung über App-Neustart
  - Spezifische Fehlerbehandlung für SecurityException und FileNotFoundException
  - Aussagekräftige Fehlermeldungen bei Berechtigungs- oder Dateiproblemen

- **Affirmationen i18n** - Deutsche Nutzer sehen nun deutsche Affirmationen
  - Hardcoded englische Strings aus `TimerViewModel` entfernt
  - Affirmationen werden via `getString(R.string.affirmation_*)` geladen
  - Strings waren bereits in `strings.xml` und `strings-de.xml` definiert

### Changed (iOS)
- **Timer View Responsive Layout** - Bessere Anpassung an kleine Bildschirme
  - Start-Button auf iPhone SE vollständig sichtbar
  - Flexible `Spacer(minLength:)` statt fester Mindesthöhen
  - Proportionale Größen für Bild, Picker und Timer-Kreis
  - Keine visuellen Regressionen auf größeren Geräten

## [1.3.0] - 2025-12-21 (iOS Polish & UX Improvements)

### Added (iOS)
- **Ambient Sound Fade In** - Sanftes Einblenden des Hintergrundtons beim Timer-Start
  - 3 Sekunden Fade In beim Start und Resume
  - Sofortiger Stop bei Pause, Reset und Timer-Ende
  - Native `AVAudioPlayer.setVolume(_:fadeDuration:)` API

- **Remember Last Tab** - App merkt sich zuletzt verwendeten Tab
  - Timer oder Library Tab wird gespeichert
  - Beim nächsten Start automatisch wiederhergestellt

- **Delete Confirmation Dialog** - Bestätigungsdialog vor dem Löschen
  - Verhindert versehentliches Löschen von Meditationen
  - Zeigt Meditation-Namen im Dialog
  - Roter "Löschen"-Button für destruktive Aktion

- **Play-Icon in Meditation List** - Visueller Hinweis auf Abspielen
  - Dezentes Play-Icon links vom Titel
  - Verbessert Affordance (macht klar, dass Zeile tappbar ist)

- **Simplified Empty State** - Minimalistischer Library-Leerstand
  - Icon/Emoji entfernt, nur Text + Import-Button

- **Timer Text Adjustments** - Verbesserte Textinhalte
  - Completion-Text: "danke dir" / "thank you" statt "fertig"
  - Neue Affirmation: "Du machst das wunderbar" / "You are doing wonderfully"
  - Lock Screen Hint entfernt

- **Overflow Menu** - Modernere Listenaktionen
  - ⋮ Menü statt Edit-Icon in Meditationsliste
  - Menü enthält "Bearbeiten" und "Löschen"

- **Hands-Heart Image** - Eigenes Bild im Timer Idle-State
  - Ersetzt Emoji durch 150x150pt Bild
  - Passt zum warmherzigen Design

- **Automated Screenshots** - Automatische Screenshot-Generierung
  - XCUITest-basiert mit Fastlane Snapshot
  - Generiert App Store Screenshots (6.7" iPhone)
  - Screenshots für DE + EN via `make screenshots`

### Changed (iOS)
- **Player Skip Duration** - 10 statt 15 Sekunden Skip
  - Konsistent mit Android und anderen Meditations-Apps
  - Icons: `gobackward.10` / `goforward.10`

- **Player Stop Button Removed** - Modernere UI
  - Stop-Button entfernt (Pause + Close reichen aus)
  - Konsistent mit modernen Audio-Playern

- **Timer Reducer Architecture** - Verbesserte Architektur
  - Unidirectional Data Flow (UDF) Pattern
  - State-Übergänge in Pure Function zentralisiert
  - Side Effects von State-Logik getrennt
  - Bessere Testbarkeit

### Fixed (iOS)
- **Edit Sheet Accessibility** - VoiceOver-Verbesserungen
  - Accessibility Hints für alle Formularfelder
  - "Original"-Hinweis entfernt wenn nicht relevant
  - Verbesserte Navigation mit Screen Reader

- **Library Accessibility** - Verbesserte Identifier
  - accessibilityIdentifier und Hints für Library-Elemente
  - Bessere VoiceOver-Unterstützung

## [1.2.0] - 2025-12-18 (iOS 16 Support & Bugfixes)

### Added
- **iOS 16 Support** - Erweiterte Geräte-Kompatibilität
  - Deployment Target von iOS 17.0 auf iOS 16.0 gesenkt
  - App läuft jetzt auf Geräten mit iOS 16.0+
  - Erreicht mehr Nutzer mit älteren iPhones (iPhone 8+)

### Fixed
- **Kopfhörer Play/Pause** - Kabelgebundene Kopfhörer (EarPods) funktionieren jetzt
  - `togglePlayPauseCommand` im Remote Command Center hinzugefügt
  - Play/Pause über Mittelbutton am Kabel funktioniert bei Guided Meditations
  - Betrifft auch ältere Bluetooth-Geräte und manche CarPlay-Konfigurationen

## [1.1.0] - 2025-12-14 (Verbesserungen & Bugfixes)

### Added
- **Teacher Name Autocomplete** - Schnellere Metadaten-Eingabe
  - Autovervollständigung beim Bearbeiten von Lehrer-Namen
  - Zeigt Vorschläge aus bestehenden Lehrern in der Bibliothek
  - Maximale 5 Vorschläge, case-insensitiv
  - Neue `AutocompleteTextField`-Komponente mit Unit Tests

- **Localization Automation** - Qualitätskontrolle für UI-Strings
  - `scripts/check-localization.sh` - Findet hardcodierte UI-Strings (CI-blocking)
  - `scripts/validate-localization.sh` - Validiert .strings Dateien mit Apple's `plutil`
  - Makefile-Targets: `make check-localization` und `make validate-localization`
  - Schutz gegen String-Interpolation-Bug in SwiftUI Text()

- **Localization Keys** - Neue UI-Elemente
  - 7 neue Keys für häufige UI-Patterns (common.error, common.ok, etc.)
  - Alle Keys in Deutsch und Englisch vorhanden
  - Total: 111 Lokalisierungs-Keys (100% Coverage)

### Changed
- **Responsive Layout** - Bessere Darstellung auf allen Geräten
  - GeometryReader für dynamische Spacer-Größen
  - Optimiert für iPhone SE bis iPhone 15 Pro Max
  - Deterministische Layout-Berechnung

- **Semantic Color System** - Konsistentes Farbsystem
  - Einheitliche Farbverwendung über alle Views
  - `.textPrimary`, `.textSecondary`, `.interactive` Rollen
  - Verbesserte Wartbarkeit des Designs

### Fixed
- **UI Layout** - TabBar-Überlappung behoben
  - Buttons überlappen nicht mehr mit TabBar auf kleinen Geräten
  - Minimum-Abstände garantiert (40pt zum TabBar)
  - Getestet auf iPhone 13 mini

- **GuidedMeditationEditSheet** - String-Interpolation-Bug
  - "Original:"-Label zeigte Lokalisierungs-Key statt Übersetzung
  - Korrigiert mit `String(format: NSLocalizedString(...), value)`

- **Localization** - Vollständige Lokalisierung
  - Alle UI-Strings in TimerView, GuidedMeditationsListView, etc. lokalisiert
  - Accessibility-Labels für VoiceOver korrigiert
  - Keine hardcodierten Strings mehr im Code

## [0.5.0] - 2025-11-07 (Multi-Feature Architecture mit TabView)

### Changed
- **Navigation Architecture** - Equal feature status
  - Replaced single-view app with TabView navigation
  - Two tabs: Timer and Library (Bibliothek)
  - Each tab has independent NavigationStack
  - Removed toolbar button navigation from Timer view
  - Tab labels localized in German and English
  - Full accessibility support for tab navigation

- **File Organization** - Feature-based structure
  - Reorganized Presentation/Views into feature directories:
    - `Views/Timer/` - Timer feature (TimerView, SettingsView)
    - `Views/GuidedMeditations/` - Library feature (List, Player, Edit views)
    - `Views/Shared/` - Shared UI components (ButtonStyles, Color+Theme)
  - Maintains Clean Architecture layer separation
  - Better scalability for adding 1-2 more features

### Fixed
- **TabBar Layout** - Button overlap on small devices
  - Fixed control buttons overlapping with TabBar on iPhone 13 mini
  - Replaced flexible Spacer layout with GeometryReader
  - Background gradient respects Safe Area properly
  - Minimum spacing (40pt) between buttons and TabBar
  - Deterministic layout prevents UI issues on smaller screens

### Technical
- TabView with SF Symbol icons (timer, music.note.list)
- NavigationStack (iOS 16+) for each feature tab
- GeometryReader for responsive layout across device sizes
- Tab labels use NSLocalizedString for i18n
- Accessibility labels for VoiceOver support
- Git history preserved for all moved files

### Benefits
- Timer and Library are now visually equal features
- Clearer separation of concerns
- Easier to add new features (just add new tabs)
- Better user discoverability (no hidden toolbar buttons)
- Standard iOS navigation pattern
- Consistent layout across all iPhone models

## [0.4.0] - 2025-10-26 (Geführte Meditationen)

### Added
- **Guided Meditations Feature** - Complete meditation library management
  - Import MP3 files from Files App (iCloud Drive, local storage, etc.)
  - Automatic ID3 tag extraction (Artist → Teacher, Title → Name)
  - Security-scoped bookmarks for external file access
  - List view grouped by teacher, alphabetically sorted
  - Full-featured audio player with background support
  - Edit metadata (teacher and meditation name) after import
  - Swipe-to-delete meditations from library
  - UserDefaults persistence for meditation library

- **Audio Player** - Professional playback experience
  - Play/Pause/Stop controls
  - Seek slider with real-time progress
  - Skip forward/backward (±15 seconds)
  - Current time and remaining time display
  - Background audio playback (continues when app is backgrounded)
  - Lock screen controls (play, pause, seek)
  - Now Playing metadata on lock screen
  - Audio session interruption handling (phone calls, etc.)

- **Navigation** - Seamless integration
  - Toolbar button in Timer view (music note icon)
  - Sheet-based navigation to meditation library
  - Full German/English localization
  - Warm earth tone design consistent with v0.3

- **Architecture** - Clean implementation
  - 15 new files following Clean Architecture
  - Domain: GuidedMeditation, AudioMetadata models + 3 service protocols
  - Infrastructure: AudioMetadataService, GuidedMeditationService, AudioPlayerService
  - Application: 2 ViewModels (List, Player)
  - Presentation: 3 Views (List, Player, Edit Sheet)
  - Logger extensions (Logger.guidedMeditation, Logger.audioPlayer)

### Technical
- AVFoundation for audio playback and metadata extraction
- AVPlayer with periodic time observer for progress tracking
- MediaPlayer framework for lock screen integration (MPRemoteCommandCenter, MPNowPlayingInfoCenter)
- URL bookmarkData API for security-scoped file access
- Combine publishers for reactive audio state management
- @MainActor for thread-safe ViewModel updates

## [0.3.0] - 2025-10-26 (Warmherziges Design & Internationalisierung)

### Added
- **Internationalization** - Full German and English support
  - Localized UI text (German and English)
  - Localized affirmations for countdown and running states
  - Automatic language switching based on system settings
  - Localized accessibility labels and hints
- **Warm Earth Tone Design** - Complete visual redesign
  - New color palette: Warm Cream, Warm Sand, Pale Apricot, Terracotta
  - Warm gradient backgrounds across all screens
  - SF Pro Rounded font throughout the app
  - Custom button styles with shadows and rounded corners
- **Rotating Affirmations** - Warmhearted messages
  - 4 countdown affirmations (rotates each session)
  - 5 running affirmations including silence option
  - German: "Atme sanft", "Alles darf sein", "Du bist hier, das reicht", etc.
  - English: "Breathe softly", "All is welcome", "You're here, that's enough", etc.
- **New UI Elements**
  - 🤲 Emoji on setup screen
  - "Du verdienst diese Pause" / "You deserve this pause" footer text
  - "Der Bildschirm darf ruhen 💫" / "The screen may rest 💫" during meditation
  - New color theme files (Color+Theme.swift, ButtonStyles.swift)

### Changed
- **Welcome Message** - Changed from "Still Moment" to warmhearted greeting
  - German: "Schön, dass du da bist"
  - English: "Lovely to see you"
- **Setup Screen**
  - Question: "Wie viel Zeit schenkst du dir?" / "How much time do you want to gift yourself?"
  - Redesigned with warm gradient background
  - SF Pro Rounded font for all text
- **Timer Display**
  - Thinner ring (20pt → 8pt) for elegance
  - Terracotta progress color with subtle glow effect
  - Warm sand background ring
- **Buttons**
  - Primary buttons: Terracotta with shadow (Start, Resume)
  - Secondary buttons: Warm sand background (Pause, Reset)
  - Button text: "Kurze Pause" / "Brief pause", "Neu beginnen" / "Start over"
  - Press animations (scale effect)
- **Settings Icon** - Changed from gear to ellipsis (rotated 90°)
- **All Text** - SF Pro Rounded design system-wide
  - Headings: 28-34pt, light weight
  - Body: 16pt, regular weight
  - Captions: 13-15pt, light weight
  - Buttons: 18pt, medium weight

### Technical
- Created Localizable.strings for de (German) and en (English)
- Automatic language detection from system settings
- Updated all views to use NSLocalizedString
- Added localization support to ViewModels
- Updated unit tests for new features
- Updated UI tests for localized content
- Maintained 85%+ test coverage

### Design
- Color palette based on 2024-2025 warm minimalism trend
- WCAG AA compliant contrast ratios (4.5:1+)
- warmBlack on warmCream: 10.5:1 (AAA)
- warmGray on warmCream: 4.8:1 (AA)
- Consistent spacing and padding throughout
- Smooth animations and transitions

## [0.2.0] - 2025-10-26 (Enhanced Background Audio & Interval Gongs)

### Added
- **15-Second Countdown** - Visual countdown before meditation starts
  - Countdown state in TimerState enum
  - Large countdown display in UI
  - Smooth transition to running state
- **Start Gong** - Tibetan singing bowl marks meditation beginning
  - Plays when countdown completes (countdown→running transition)
  - New `playStartGong()` method in AudioService
- **Interval Gongs** - Optional periodic reminders during meditation
  - Configurable intervals: 3, 5, or 10 minutes
  - Toggle in settings to enable/disable
  - Smart tracking to prevent duplicate gongs
  - New `playIntervalGong()` method in AudioService
  - `shouldPlayIntervalGong()` logic in MeditationTimer
- **Background Audio Modes** - Apple Guidelines compliant
  - **Silent Mode**: Volume 0.15 (15% of system volume) - keeps app active, clearly audible
  - **Forest Ambience Mode**: Volume 0.15 (15% of system volume) - audible focus aid
  - Continuous loop during meditation legitimizes background mode
  - New `BackgroundAudioMode` enum in Domain
- **Settings UI** - Configure meditation preferences
  - New `SettingsView` with Form-based UI
  - Background audio mode picker
  - Interval gongs toggle + interval picker
  - Accessible via gear icon in TimerView
  - Settings persisted to UserDefaults
- **MeditationSettings Model** - User preferences management
  - `intervalGongsEnabled: Bool`
  - `intervalMinutes: Int` (3/5/10)
  - `backgroundAudioMode: BackgroundAudioMode`
  - Codable for persistence
  - Load/save via UserDefaults

### Changed
- **AudioService** - Enhanced with multiple audio streams
  - Separate players for gongs and background audio (forest ambience)
  - Volume control based on background mode
  - No longer uses `.mixWithOthers` (primary audio)
- **TimerService** - Now handles countdown state
  - Countdown starts at 15 seconds before timer begins
  - Tick logic handles both countdown and running states
- **TimerViewModel** - State transition management
  - Detects countdown→running transition for start gong
  - Starts background audio when meditation begins
  - Stops background audio on completion/reset
  - Settings load/save management
  - Interval gong timing logic
- **Info.plist** - Background audio mode re-enabled
  - UIBackgroundModes: audio (now legitimized by continuous audio)
  - NSUserNotificationsUsageDescription for notifications

### Fixed
- Background mode now Apple Guidelines compliant
  - Added legitimate audible content (start/interval/completion gongs)
  - Continuous background audio legitimizes background mode

### Technical
- Extended AudioServiceProtocol with new methods
- Added countdown tracking to MeditationTimer
- Interval gong timing with lastIntervalGongAt property
- Settings persistence via UserDefaults
- State transition detection in ViewModel
- Updated all tests to match new protocol

## [0.1.0] - Quality Improvements

### Added
- **SwiftLint Integration** - Automated code quality checks with 50+ rules
- **SwiftFormat Integration** - Automated code formatting for consistency
- **GitHub Actions CI/CD Pipeline** - Automated testing, building, and deployment
  - Continuous Integration workflow for all pushes and PRs
  - Code coverage reporting with 80% threshold
  - Automated UI tests
  - Static code analysis
  - Coverage report comments on Pull Requests
  - Automated release workflow for tagged versions
- **Pre-commit Hooks** - Automated quality checks before each commit
  - SwiftFormat auto-formatting
  - SwiftLint validation
  - Secret detection
  - YAML validation
- **OSLog Logging Framework** - Production-ready structured logging
  - Categorized loggers (timer, audio, notifications, viewModel, etc.)
  - Performance monitoring helpers
  - Metadata support
  - Debug/Info/Warning/Error/Critical levels
- **Comprehensive Test Coverage** (~85% total)
  - AudioService unit tests (15 test cases)
  - NotificationService unit tests (15 test cases)
  - Extended domain model tests
- **Accessibility Support**
  - VoiceOver labels for all interactive elements
  - Semantic hints for buttons
  - Time announcements in natural language
  - State descriptions
- **Setup Scripts**
  - `scripts/setup-hooks.sh` - One-command development setup
  - `scripts/generate-coverage-report.sh` - Local coverage reports

### Changed
- **MeditationTimer Init** - Changed from `precondition` to throwing `init`
  - Safer error handling without runtime crashes
  - Testable validation logic
  - Added `MeditationTimerError` enum
- **Error Handling** - Replaced print statements with OSLog
  - TimerService now uses structured logging
  - AudioService logs all operations
  - ViewModel logs user interactions
- **Test Structure** - Updated all tests to handle throwing init
  - Added edge case tests for invalid durations
  - Improved test coverage for error paths

### Removed
- **ContentView.swift** - Removed unused Xcode-generated boilerplate

### Fixed
- Potential runtime crashes from invalid timer durations
- Missing test coverage for service layers
- Inconsistent code formatting

### Documentation
- Added comprehensive `IMPROVEMENTS.md` detailing all changes
- Added `CHANGELOG.md` (this file)
- Enhanced inline documentation with OSLog usage examples

## [0.1.0] - 2025-10-26 (MVP)

### Added
- Initial MVP release
- Core meditation timer functionality
  - 1-60 minute duration selection
  - Start/Pause/Resume/Reset controls
  - Circular progress indicator
  - Time display in MM:SS format
- Background audio support
  - Timer continues when screen is locked
  - Audio session configured for background playback
- Completion sound playback
  - Custom MP3 sound files
  - Tibetan singing bowl sound
- Local notifications
  - Notification on timer completion
  - Custom sound support
- Clean Architecture implementation
  - Domain Layer (business logic)
  - Application Layer (ViewModels)
  - Presentation Layer (SwiftUI Views)
  - Infrastructure Layer (services)
- MVVM architecture
- Protocol-based service design
- Combine reactive updates
- Basic unit tests
  - Domain model tests
  - ViewModel tests
  - Service tests
- UI tests for critical flows
- SwiftUI Previews for all states

### Technical Stack
- iOS 16+
- Swift 5.9+
- SwiftUI
- AVFoundation
- UserNotifications
- Combine
- XCTest

---

## Version History Summary

### v1.8.0 (Current) - Settings-Entdeckbarkeit
Neues Settings-Icon (Slider statt Kebab-Menü), Onboarding-Hint für Erstnutzer.

### v1.7.0 - Gong-Auswahl & Lautstärkeregler
Wählbare Gong-Klänge, Lautstärkeregler für Sounds und Gongs, Sound-Vorschau, konfigurierbare Vorbereitungszeit, Lock Screen Artwork.

### v1.4.0 - Deine Meditations-Bibliothek
MediaSession Lock Screen Controls, Audio Player UI, TabView Navigation, Audio Session Coordinator.

### v1.3.0 - iOS Polish & UX Improvements
Ambient Sound Fade In, Remember Last Tab, Delete Confirmation, Overflow Menu, Automated Screenshots.

### v1.2.0 - iOS 16 Support & Bugfixes
iOS 16 Support, Kopfhörer Play/Pause Fix.

### v1.1.0 - Verbesserungen & Bugfixes
Teacher Name Autocomplete, Localization Automation, Responsive Layout, Semantic Color System.

---

## How to Contribute

1. Check the [DEVELOPMENT.md](DEVELOPMENT.md) for development guidelines
2. See [IMPROVEMENTS.md](IMPROVEMENTS.md) for architecture details
3. Run `./scripts/setup-hooks.sh` to set up your environment
4. Follow the existing code style (enforced by SwiftLint/SwiftFormat)
5. Write tests for new features
6. Ensure CI passes before submitting PRs

---

## Links

- [Repository](https://github.com/stillmoment-app/stillmoment)
- [Issues](https://github.com/stillmoment-app/stillmoment/issues)
- [Development Guide](DEVELOPMENT.md)
- [Improvements Documentation](IMPROVEMENTS.md)
