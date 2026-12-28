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
- Entscheidung: Der Ton für die Vorbereitung startet, bevor der Player erscheint. So gibt es kein Fenster, in dem die Vorbereitung sichtbar läuft, die App aber bei gesperrtem Bildschirm angehalten werden könnte. Der Preis ist eine kurze Zeit zwischen Antippen und Erscheinen des Players (Simulator, erstes Öffnen nach App-Start / weitere): mit Vorbereitungszeit 245–321 ms / 45–52 ms, mit Start-Gong allein 322–348 ms / 86–102 ms, ohne beides unter 1 ms. Am Gerät nicht gemessen.
- Im Simulator Bild für Bild geprüft auf iOS 26.5 und iOS 17.5, dazu der Pause-Knopf auf einem iPhone mit Home-Knopf (iPhone SE, iOS 17.5). Nicht nachgestellt: ein echter Ladefehler, das Wiedererscheinen eines geschlossenen Players nach einem Tab-Wechsel, „Bewegung reduzieren“ und das Öffnen aus der Suche mit offener Tastatur — diese Fälle belegen nur die Unit-Tests.
- Gerätetest ausstehend: Vorbereitung bei sofort gesperrtem Bildschirm (mit Vorbereitungszeit und mit Start-Gong allein) und das Cover auf dem Sperrbildschirm ab Beginn der Wiedergabe.
