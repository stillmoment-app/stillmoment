---
id: android-103
title: "Himmelsbild im laufenden Timer"
status: todo
phase: 4-Polish
priority: niedrig
depends_on: [ios-073, android-101]
---

# Ticket android-103: Himmelsbild im laufenden Timer

## Was

Waehrend einer stillen Meditation liegt hinter Restzeit und Mond ein Bild: ein Sitzkissen auf einer
Matte und eine Kerze auf einem Holzboden unter freiem Himmel. Es gibt eine dunkle Fassung
(Nachthimmel, Kerze brennt) und eine helle (Morgenhimmel, Kerze aus). Das Bild erscheint mit dem
Start der Sitzung, also schon waehrend der Vorbereitung, und bleibt bis zu ihrem Ende. Restzeit und
Mond stehen im Himmel ueber Kissen und Kerze.

Das Bild samt allem, was an ihm haengt, heisst **Kulisse** (Glossar); die des Timers zeigt das
**Himmelsbild**.

iOS hat das mit ios-073 umgesetzt. Android soll sich gleich verhalten und gleich aussehen.

## Warum

Die App soll insgesamt stimmungsvoller und weniger technisch wirken und dabei einheitlich bleiben.
Der Player einer gefuehrten Meditation bekommt mit android-101 eine Kulisse; der laufende Timer
stuende daneben auf dem reinen Farbverlauf. Beide Plattformen sollen denselben Timer zeigen.

---

## Akzeptanzkriterien

- [ ] Startet der Nutzer den Timer, liegt hinter der Anzeige das Himmelsbild bildschirmfuellend,
      auch hinter Statusleiste und Navigationsleiste des Systems — in der Vorbereitung und in der
      laufenden Meditation dasselbe, ohne Wechsel dazwischen.
- [ ] In der dunklen Darstellung zeigt der Timer die dunkle Fassung, in der hellen die helle.
      Wechselt die Darstellung (Einstellung "Darstellung" oder Geraet), wechselt das Bild mit.
- [ ] Der Bildschirm zum Einstellen (Dauer, Einstellzeilen, Start-Knopf) steht weiterhin auf dem
      Farbverlauf.
- [ ] Die Abschlussansicht steht weiterhin auf dem Farbverlauf.
- [ ] Im Hochformat sind Kissen, Matte, Kerze und Teller in voller Breite zu sehen, auf 360 × 640
      (16:9) ebenso wie auf 360 × 800 (20:9); faellt Bild weg, dann oben am Himmel.
- [ ] Restzeit, Mond und der Countdown der Vorbereitung ueberdecken im Hochformat auf keinem dieser
      Formate Kissen, Kerze oder Flamme. Ueber dem hoechsten Punkt von Kissen und Flamme bleibt
      sichtbar Himmel frei.
- [ ] Mond und Countdown-Ring der Vorbereitung enden auf derselben Hoehe: Beim Uebergang von der
      Vorbereitung zur Meditation springt nichts.
- [ ] Der Mond behaelt seine heutigen Groessen.
- [ ] "Verbleibend", die Restzeit, "von … Minuten", die Zeilen der Vorbereitung und der
      Schliessen-Knopf sind in beiden Fassungen gut lesbar (Kontrast mindestens 4,5 : 1 fuer die
      kleine Schrift).
- [ ] Bei groesster Schriftgroesse ueberlappen Text und Mond einander nicht.
- [ ] Bekommt die Kulisse kein Bild, zeigt der laufende Timer den Farbverlauf; Text und Mond stehen
      an derselben Stelle wie mit Bild.
- [ ] Der Tausch des Bildpaars gelingt an einer Stelle; ein fehlendes Bild oder ein anderes
      Seitenverhaeltnis faellt in den Tests auf — wie bei der Kulisse des Players.
- [ ] Die Kulisse des Players (Bild, Ausschnitt, Schleier) ist unveraendert.
- [ ] Gongs, Intervall-Gongs und Hintergrundklang spielen weiterhin bei gesperrtem Bildschirm.
- [ ] Drehen des Geraets oder ein Wechsel der Darstellung waehrend der Sitzung unterbricht sie
      nicht.
- [ ] TalkBack sagt im laufenden Timer dasselbe an wie bisher. Das Bild selbst wird nicht angesagt.

---

## Manueller Test

Ob Bild, Schrift und Mond zusammen ruhig wirken, laesst sich nicht automatisch pruefen.

1. Timer mit Vorbereitung starten, in dunkler und in heller Darstellung, auf einem schmalen Telefon
   (20:9 oder 21:9) und einem mit 16:9; zusaetzlich einmal im Querformat oder auf einem Tablet.
2. Erwartung: Das Bild steht ab der Vorbereitung, im Hochformat ueberdeckt nichts Kissen oder
   Kerze, alle Texte sind muehelos lesbar, beim Uebergang von der Vorbereitung zur Meditation
   springt nichts.

---

## Nicht Teil dieses Tickets

- Das Bild hinter dem Bildschirm zum Einstellen: Start-Knopf, Einstellzeilen und Tab-Leiste laegen
  dort auf Kissen und Boden.
- Eine Auswahl der Kulisse durch den Nutzer.
- Ein neues Bild fuer den Player.
- Das Bild in der Benachrichtigung und auf dem Sperrbildschirm.

---

## Hinweise

**Referenz.** ios-073 ist die Referenz-Umsetzung: gleiche Bilder, gleiche Masse, gleiche Regel fuer
Ausschnitt und Anordnung, gleiche Farbrollen. Die Regeln stehen in `dev-docs/tickets/plans/ios-073.md`,
die Kulisse im Glossar, die Farbrollen in `dev-docs/reference/color-system.md`. Massgeblich fuer
Masse, Schleier und Farben ist der iOS-Code (`TimerBackdrop`, `TimerSkyArrangement`, `ThemeColors`).

**Reihenfolge.** android-101 bringt die Kulisse des Players nach Android. Was beide Kulissen teilen
(Bild mit Fassungen, wesentlicher Bereich, Ausschnitt, Schleier), soll es auch auf Android nur
einmal geben.

**Bilder.** Hochformat, 1320 × 2868, dieselbe Szene hell und dunkel, KI-generiert — wir duerfen
sie anpassen und ersetzen. Android verwendet dieselben beiden Bilder wie iOS.

**Kleine Schrift.** In der hellen Fassung traegt die kleine Schrift die dunklere Akzentfarbe, die
der Player vor seiner hellen Wand nutzt; das normale Braun ist vor dem hellen Himmel zu schwach.

**Anders als auf iOS:** Android-Geraete haben viele Seitenverhaeltnisse, und die App laeuft auch im
Querformat, auf Tablets und in geteilten Fenstern. Der Ausschnitt muss dort ebenfalls ein sauberes
Bild liefern. Das Bild ist ein Hochformat: In breiten Formaten faellt viel Himmel weg, und fuer
Text und Mond bleibt ueber Kissen und Kerze wenig Platz. Die Anordnung "Text und Mond im Himmel"
gilt fuer das Hochformat; wie breite Formate aussehen, entscheidet die Planung.

**Schliessen-Knopf.** Auf iOS 26 liegt hinter dem X die Glasscheibe des Systems. Android hat dazu
kein Gegenstueck; der Knopf steht dort ohne Scheibe vor dem Himmel.

**Folgen ausserhalb der App.** Der Store-Screenshot des laufenden Timers aendert sich mit dem
naechsten Release.

---

<!--
Das Ticket beschreibt das Problem, der Umsetzer waehlt die Loesung.
Fachbegriffe aus dev-docs/reference/glossary.md.
Dateien, Code und Vorgehen findet /plan-ticket kurz vor der Umsetzung.
-->
