---
id: ios-071
title: "Geführte Meditation: Vorbereitung beginnt ohne Pause nach dem Raumbild"
status: in-progress
phase: 4-Polish
priority: mittel
depends_on: []
---

# Ticket ios-071: Geführte Meditation: Vorbereitung beginnt ohne Pause nach dem Raumbild

**Plan**: `dev-docs/tickets/plans/ios-071.md`

## Was

**Beobachtet:** Nach dem Öffnen einer geführten Meditation steht zuerst nur die Kulisse (das Raumbild). Der Ring mit der Vorbereitungszeit erscheint erst spürbar später und blendet dann noch ein.

**Erwartet:** Der Ring mit der Vorbereitungszeit erscheint zusammen mit der Kulisse. Die Vorbereitungszeit läuft ab dem Moment, in dem sie zu sehen ist.

**Umstände:** Bei jedem Öffnen einer geführten Meditation; am deutlichsten beim ersten Öffnen nach dem Start der App. Dieselbe Pause liegt vor dem leeren Ring (Start-Gong ohne Vorbereitungszeit) und vor der Ansicht der laufenden Meditation (weder Vorbereitungszeit noch Start-Gong).

## Warum

Der Moment nach dem Antippen ist der Übergang in die Stille. Ein leeres Bild, auf dem zunächst nichts geschieht, wirkt wie ein Hänger: Man weiß nicht, ob die Meditation gestartet ist. Die Pause ist keine Absicht, sondern entsteht, weil die App erst alles für den Ton vorbereitet, bevor sie etwas zeigt.

---

## Akzeptanzkriterien

- [x] Meditation mit Vorbereitungszeit: Der Ring mit der vollen Sekundenzahl ist zu sehen, sobald die Kulisse zu sehen ist — es gibt keinen Zustand, in dem nur die Kulisse steht
- [x] Das gilt auch, wenn das Laden der Audiodatei lange dauert (Beispiel: 2 Sekunden): Der Ring ist sofort da und zählt bereits
- [x] Meditation mit Start-Gong, ohne Vorbereitungszeit: Der leere Ring ist zusammen mit der Kulisse zu sehen
- [x] Meditation ohne Vorbereitungszeit und ohne Start-Gong: Titel, Wellenform und Pause-Knopf erscheinen ohne die bisherige Pause
- [x] Der Play-Knopf blitzt weiterhin nicht auf, bevor die Vorbereitung zu sehen ist
- [x] Lässt sich die Audiodatei nicht laden, erscheint weiterhin die Fehlermeldung — auch wenn die Vorbereitungszeit schon läuft; die Meditation beginnt dann nicht
- [x] Der Ton der Meditation beginnt weiterhin erst nach Ablauf der Vorbereitungszeit (und nach Start-Gong und Atempause), nie früher
- [ ] Die Vorbereitungszeit läuft weiterhin bei gesperrtem Bildschirm zu Ende, auch wenn der Bildschirm in der ersten Sekunde gesperrt wird; danach beginnt die Meditation
- [ ] Der Sperrbildschirm zeigt weiterhin ab Beginn der Wiedergabe das Cover der Kulisse

---

## Reproduktion

1. In den Einstellungen eine Vorbereitungszeit für geführte Meditationen wählen (z.B. 15 Sekunden)
2. App beenden und neu starten
3. In der Bibliothek eine geführte Meditation antippen
4. Beobachten: Das Raumbild steht, der Ring fehlt zunächst und blendet dann ein
5. Erwartung: Raumbild und Ring mit „15“ erscheinen zusammen

---

## Manueller Test

Das Verhalten bei gesperrtem Bildschirm und das tatsächliche Tempo zeigen sich nur am Gerät; der Simulator ist schneller und sperrt den Bildschirm nicht wie ein iPhone.

1. Am iPhone die App neu starten, eine geführte Meditation mit Vorbereitungszeit öffnen
2. Erwartung: Der Ring ist ohne wahrnehmbare Pause da
3. Meditation erneut öffnen und sofort den Bildschirm sperren
4. Erwartung: Nach Ablauf der Vorbereitungszeit beginnt die Meditation; der Sperrbildschirm zeigt Titel, Lehrer und das Cover

---

## Hinweise

- Gemessen im Simulator (iPhone 17, Meditation von 45 Minuten), Zeit zwischen Kulisse und voll sichtbarem Ring: rund 950 ms beim ersten Öffnen nach App-Start, rund 530 ms bei jedem weiteren. Am Gerät nicht gemessen.
- Woraus die Zeit besteht (erstes Öffnen / weitere): Audiodatei laden 187 ms / 15–58 ms; Cover aus dem Raumbild schneiden 55 ms / 3 ms; Ton für die Vorbereitung bereitstellen, damit sie bei gesperrtem Bildschirm weiterläuft, 313 ms / 110–120 ms; Einblenden des Rings konstant 400 ms.
- Ob die MP3-Datei ihre Länge im Kopf trägt und ob der Anfang gekürzt ist, machte in der Messung keinen Unterschied.
- Dass der Inhalt des Players erst erscheint, wenn feststeht, welche Phase gilt, ist gewollt (kein Aufblitzen des Play-Knopfs). Nicht gewollt ist nur, dass davor die Vorbereitung des Tons abgewartet wird.
- Risiko: Der Ton für die Vorbereitung ist das, was die App bei gesperrtem Bildschirm am Leben hält. Läuft er noch nicht, wenn der Bildschirm gesperrt wird, kann iOS die App anhalten — die Vorbereitungszeit bleibt dann stehen und die Meditation beginnt nicht. Je später er nach dem sichtbaren Beginn startet, desto größer dieses Fenster. Der Simulator zeigt das nicht; ob eine Lösung hält, belegt nur der manuelle Test am Gerät (sofort sperren).
- Android: nicht untersucht. Dort gibt es keine Kulisse; ob eine vergleichbare Pause besteht, ist offen.
- Stand der Umsetzung: Das Verhalten ist durch Unit-Tests des Player-ViewModels (`PlayerViewModelStartOrderTests`), des Modells `PlaybackStart` und des Dienstes (`AudioPlayerServiceLoadingTests`) belegt; dass die Vorbereitung bei lange ladender Datei sofort zählt, belegen die Tests mit angehaltenem Laden.
- Im Simulator geprüft (Bildschirmaufnahme, Bild für Bild; iPhone 17 mit iOS 26.5 und iPhone 15 mit iOS 17.5; jeweils erstes Öffnen nach App-Start und zwei weitere): Mit Vorbereitungszeit steht der Ring mit „15“ in voller Größe im ersten Bild, in dem die Kulisse zu sehen ist; mit Start-Gong allein der leere Ring; ohne beides Titel, Fortschrittslinie, Restzeit und Pause-Knopf. Kein Bild mit Kulisse ohne Inhalt, kein Einblenden, kein Play-Knopf.
- Wellenform ohne Vorbereitungszeit und Start-Gong: Eine vorhandene Wellenform (sie entsteht beim Import, spätestens beim ersten Öffnen) steht im ersten Bild zusammen mit Titel und Pause-Knopf; das Lesen aus dem Zwischenspeicher kostet rund 0,7 ms (Simulator). Vorher kam sie auch dann 3–6 Bilder (rund 50–100 ms) zu spät, weil sie erst nach dem ersten Bild angefragt wurde. Fehlt sie noch, steht die Grundlinie, und die Wellenform blendet in 0,4 s ein, statt wie bisher zu springen (Erzeugen im Simulator: 2,5–3,2 s bei 19–26 Minuten). Geprüft Bild für Bild auf iOS 26.5 und 17.5, jeweils mit und ohne vorhandene Wellenform.
- Pause-Knopf und Tab-Leiste: Bis iOS 18 zählt die Tab-Leiste zum sicheren Bereich und verschwindet erst nach dem Öffnen. Weil der Inhalt jetzt sofort steht, sprang der Knopf auf iOS 17.5 rund eine halbe Sekunde nach dem Öffnen um die Höhe der Tab-Leiste nach unten (auf `main` nicht sichtbar, dort blendete der Inhalt erst danach ein). Der Knopf steht jetzt vom ersten Bild an an seinem endgültigen Platz (`PlayerStageLayout`); geprüft auf iOS 17.5 und 26.5 sowie auf einem iPhone mit Home-Knopf (iPhone SE, iOS 17.5). Den unteren Bildschirmrand misst `RootContainerView` einmal um die Tabs herum, ohne Tastatur: Mit offener Tastatur (Suche in der Bibliothek) zählte sie sonst mit (260 pt statt 0 auf dem iPhone SE).
- „Bewegung reduzieren“: im Simulator per Einstellung gesetzt, der Übergang in den Player lief aber unverändert als Schieben — ob die Einstellung dort griff, ist nicht belegt. Der Inhalt stand auch in dieser Aufnahme im ersten Bild.
- Verbleibende Zeit vor dem ersten Bild (der Ton für die Vorbereitung startet, bevor der Player erscheint; Simulator, Debug-Build): mit Vorbereitungszeit 245–321 ms beim ersten Öffnen nach App-Start, 45–52 ms bei jedem weiteren; mit Start-Gong allein 322–348 ms / 86–102 ms; ohne beides unter 1 ms. Diese Zeit liegt zwischen Antippen und Beginn des Übergangs, nicht mehr zwischen Kulisse und Ring. Am Gerät nicht gemessen.
- Gerätetest ausstehend: Vorbereitung bei sofort gesperrtem Bildschirm (mit Vorbereitungszeit und mit Start-Gong allein) und das Cover auf dem Sperrbildschirm ab Beginn der Wiedergabe.
