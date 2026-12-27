---
id: android-102
title: "Verdacht: Geführte Meditation stoppt, wenn das Gerät zwischen hell und dunkel wechselt"
status: todo
phase: 1-Quick Fix
priority: hoch
depends_on: []
---

# Ticket android-102: Verdacht: Geführte Meditation stoppt, wenn das Gerät zwischen hell und dunkel wechselt

**UNGEPRUEFTER VERDACHT.** Er stammt nur aus dem Lesen des Codes (bei ios-070). Niemand hat den Fehler
bisher gesehen, weder am Emulator noch am Geraet. Erster Schritt ist das Nachstellen (siehe
Reproduktion). Laesst er sich nicht nachstellen, wird das Ticket mit dem Befund auf `wontfix` gesetzt.

## Was

**Beobachtet:** Noch nichts. Vermutet: Wechselt das Geraet zwischen hell und dunkel, endet eine laufende
gefuehrte Meditation oder beginnt von vorn.

**Erwartet:** Die Meditation laeuft an derselben Stelle weiter, die App zeigt die neue Darstellung.

**Umstaende:** Vermutlich bei jeder Einstellung der Darstellung ("System", "Hell", "Dunkel"), weil
Android die Oberflaeche beim Wechsel des Geraets neu aufbaut, auch wenn die App ihre Farben behaelt, und
der Player die Meditation stoppt, sobald er verschwindet. Ob es auch bei ausgeschaltetem Bildschirm
sofort passiert oder erst bei der Rueckkehr in die App, ist offen. Ob der Timer betroffen ist, ist
ebenfalls offen.

## Warum

Der Standard-Anwendungsfall ist: Meditation starten, Telefon weglegen. Viele Geraete wechseln abends von
selbst auf dunkel. Trifft der Verdacht zu, sitzt jemand mitten in der Uebung ploetzlich in Stille oder
verliert seine Stelle.

---

## Akzeptanzkriterien

- [ ] Am Emulator ist festgehalten, ob der Fehler auftritt: gefuehrte Meditation und Timer, jeweils App
      sichtbar, im Hintergrund und bei ausgeschaltetem Bildschirm, mit "System" und mit "Dunkel".
- [ ] Gefuehrte Meditation bei 0:15, das Geraet wechselt von hell auf dunkel: Fuenf Sekunden spaeter steht
      sie bei rund 0:20 und lief ohne Unterbrechung.
- [ ] Dasselbe gilt pausiert (Position bleibt, Meditation bleibt pausiert) und waehrend der
      Vorbereitungszeit (sie zaehlt weiter statt neu zu beginnen).
- [ ] Eine laufende stille Meditation (Timer) zaehlt in denselben Faellen weiter.
- [ ] Mit Darstellung "System" zeigt die App nach dem Wechsel die neue Darstellung vollstaendig.
- [ ] Verlaesst man den Player ueber Schliessen oder Zurueck, stoppt die Meditation weiterhin.

---

## Reproduktion

1. Geraet auf hell stellen, gefuehrte Meditation starten, 15 Sekunden laufen lassen.
2. Geraet auf dunkel stellen (Schnelleinstellungen).
3. Position und Ton pruefen. Danach dasselbe mit der App im Hintergrund, mit ausgeschaltetem Bildschirm
   und mit dem Timer.
4. Erwartung: Position bei rund 0:20, der Ton lief durch.

---

## Manueller Test

Der zeitgesteuerte Wechsel bei gesperrtem Geraet verhaelt sich nur am Geraet verlaesslich.

1. Dunkles Design des Geraets so planen, dass es in wenigen Minuten beginnt.
2. Gefuehrte Meditation starten, Geraet sperren, den Wechsel abwarten, entsperren.
3. Erwartung: Die Meditation lief durch.

---

## Hinweise

- iOS-Gegenstueck: ios-070. Dort war der Fehler echt, die Ursache aber eine andere und nur bei "System"
  wirksam. Die Loesung laesst sich nicht uebertragen, das gewuenschte Verhalten schon.
- Auch andere Aenderungen am Geraet bauen die Oberflaeche neu auf, etwa die Schriftgroesse. Zeigt sich
  der Fehler, gilt er dort vermutlich genauso.
