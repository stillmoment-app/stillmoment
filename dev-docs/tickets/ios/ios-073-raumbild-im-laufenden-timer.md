---
id: ios-073
title: "Raumbild im laufenden Timer"
status: todo
phase: 4-Polish
priority: niedrig
depends_on: []
---

# Ticket ios-073: Raumbild im laufenden Timer

**Plan**: `dev-docs/tickets/plans/ios-073.md`

## Was

Während einer stillen Meditation liegt hinter Restzeit und Mond ein Bild: ein Sitzkissen auf einer
Matte und eine Kerze auf einem Holzboden unter freiem Himmel. Es gibt eine dunkle Fassung
(Nachthimmel, Kerze brennt) und eine helle (Morgenhimmel, Kerze aus). Das Bild erscheint mit dem
Start der Sitzung, also schon während der Vorbereitung, und bleibt bis zu ihrem Ende. Restzeit und
Mond stehen im Himmel über Kissen und Kerze.

## Warum

Die App soll insgesamt stimmungsvoller und weniger technisch wirken und dabei einheitlich bleiben.
Der Player einer geführten Meditation hat seit ios-068 eine Kulisse; der laufende Timer steht
daneben noch auf dem reinen Farbverlauf.

---

## Akzeptanzkriterien

- [ ] Startet der Nutzer den Timer, liegt hinter der Anzeige das Bild — in der Vorbereitung und in
      der laufenden Meditation dasselbe, ohne Wechsel dazwischen.
- [ ] In der dunklen Darstellung zeigt der Timer die dunkle Fassung, in der hellen die helle.
- [ ] Der Bildschirm zum Einstellen (Dauer, Einstellzeilen, Start-Knopf) steht weiterhin auf dem
      Farbverlauf.
- [ ] Die Abschlussansicht steht weiterhin auf dem Farbverlauf.
- [ ] Auf jedem iPhone-Format ab iOS 16 (375 × 667 bis 440 × 956) sind Kissen, Matte, Kerze und
      Teller in voller Breite zu sehen; fällt Bild weg, dann oben am Himmel.
- [ ] Restzeit, Mond und der Countdown der Vorbereitung überdecken auf keinem dieser Formate
      Kissen, Kerze oder Flamme. Über dem höchsten Punkt von Kissen und Flamme bleibt sichtbar
      Himmel frei (Entwurf: rund 95 Punkte auf 390 × 844, rund 70 auf 375 × 667).
- [ ] Restzeit und Mond stehen höher als heute: auf 390 × 844 beginnt der Textblock etwa
      30 Punkte unter dem Schließen-Knopf, die Mondmitte liegt bei etwa 52 % der Höhe (heute 62 %).
- [ ] Der Mond behält seine heutigen Größen (220 Punkte, 180 auf kleinen Geräten).
- [ ] „Verbleibend“, die Restzeit, „von … Minuten“ und der Schließen-Knopf sind in beiden
      Fassungen gut lesbar (Kontrast mindestens 4,5 : 1 für die kleine Schrift).
- [ ] Fehlt das Bild, zeigt der laufende Timer den Farbverlauf wie heute.
- [ ] Der Tausch des Bildpaars gelingt an einer Stelle; ein fehlendes Bild oder ein anderes
      Seitenverhältnis fällt in den Tests auf — wie bei der Kulisse des Players.
- [ ] Die Kulisse des Players (Bild, Ausschnitt, Schleier, Cover auf dem Sperrbildschirm) ist
      unverändert.
- [ ] Gongs, Intervall-Gongs und Hintergrundklang spielen weiterhin bei gesperrtem Bildschirm.

---

## Manueller Test

Ob Bild, Schrift und Mond zusammen ruhig wirken, lässt sich nicht automatisch prüfen.

1. Timer mit Vorbereitung starten, in dunkler und in heller Darstellung.
2. Dasselbe auf dem kleinsten prüfbaren Format (iPhone SE im Simulator).
3. Erwartung: Das Bild steht ab der Vorbereitung, nichts überdeckt Kissen oder Kerze, alle Texte
   sind mühelos lesbar, beim Übergang von der Vorbereitung zur Meditation springt nichts.

---

## Nicht Teil dieses Tickets

- Das Bild hinter dem Bildschirm zum Einstellen: Start-Knopf, Einstellzeilen und Tab-Leiste lägen
  dort auf Kissen und Boden.
- Android.
- Eine Auswahl der Kulisse durch den Nutzer.
- Ein neues Bild für den Player. Sein quadratisches Bild bleibt.

---

## Hinweise

- **Bilder:** dunkel `Gemini_Generated_Image_298bd03a.jpeg`, hell
  `Gemini_Generated_Image_89713bd2.jpeg`, beide 1320 × 2868 (iPhone-Hochformat), unversioniert im
  Repo-Root. Die drei anderen `Gemini_Generated_Image_*`-Dateien dort sind verworfene Vorstufen.
- **Entwurf:** https://claude.ai/artifact/4snVuDJzttQ4meXcpHNrAK (nur für den Besitzer sichtbar) —
  laufender Timer dunkel, hell und auf 375 × 667. Die Vorbereitung ist dort nicht gezeichnet.
- **Am Bild nachmessen:** Die Lage von Kissen, Matte, Kerze, Flamme und Bodenkante ist im Entwurf
  nur geschätzt (Bodenkante bei etwa 79 % der Bildhöhe, Flammenspitze bei etwa 76 %, Matte und
  Teller reichen von etwa 7 % bis 92 % der Breite). Verbindlich sind die gemessenen Werte.
- **Vorbild:** die Kulisse des Players (ios-068) mit wesentlichem Bereich, Bodenkante, Ausschnitt
  und Schleier. Der Timer soll denselben Regeln folgen, damit beide Bildschirme einheitlich
  bleiben.
- **Schleier:** Im Entwurf liegt oben ein leichter Schleier in der Hintergrundfarbe, der bis etwa
  60 % der Höhe ausläuft. In der hellen Fassung trägt die kleine Schrift die dunklere
  Akzentfarbe, die der Player vor seiner hellen Wand nutzt; das normale Braun ist dort zu schwach.
- **Kleine iPhones:** Das Bild hat das Format aktueller iPhones und wird dort nicht beschnitten.
  Auf 375 × 667 fallen etwa 18 % der Bildhöhe weg.
- **iOS 16** lässt sich nicht testen (kein Gerät, kein Simulator); kleinstes prüfbares System ist
  iOS 17.5.
