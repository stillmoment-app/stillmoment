---
id: ios-070
title: "Geführte Meditation bricht bei Darstellung System ab, wenn man die App verlässt"
status: done
phase: 1-Quick Fix
priority: hoch
depends_on: []
---

# Ticket ios-070: Geführte Meditation bricht bei Darstellung System ab, wenn man die App verlässt

**Plan**: `dev-docs/tickets/plans/ios-070.md`

## Was

**Beobachtet:** Eine gefuehrte Meditation laeuft. Verlaesst man die App (Home), beginnt die
Meditation von vorn und laeuft im Hintergrund vom Anfang weiter. Zurueck in der App steht die
Position wieder kurz nach 0:00.

**Am echten Geraet** (Beobachtung des Nutzers) stoppt die Wiedergabe, sobald man die App minimiert.
Der Fehler ist damit am Geraet bestaetigt; dort zeigt er sich als Stopp statt als Neustart.

**Erwartet:** Die Meditation laeuft an derselben Stelle weiter, egal ob die App sichtbar ist und ob
die Darstellung zwischendurch wechselt.

**Umstaende:** Nur wenn in den Einstellungen die Darstellung "System" gewaehlt ist. Mit "Hell" oder
"Dunkel" (Standard ist "Dunkel") laeuft die Meditation weiter. Im Simulator auf iOS 18.4 und
iOS 26.5 nachgestellt (Neustart von vorn), am Geraet bestaetigt (Stopp). Beim Sperren im Simulator
trat der Fehler nicht auf; am Geraet ist das Sperren noch ungeprueft.

## Warum

Der Standard-Anwendungsfall ist: Meditation starten, Telefon weglegen. Wer "System" gewaehlt hat und
kurz die App wechselt, sitzt mitten in der Uebung ploetzlich in Stille oder hoert wieder die
Begruessung. Das reisst aus der Meditation, und die Stelle ist verloren.

---

## Akzeptanzkriterien

- [x] Darstellung "System", Meditation bei 0:15: App in den Hintergrund, nach 5 Sekunden zurueck.
      Die Meditation lief ohne Unterbrechung weiter und steht bei rund 0:20.
- [x] Dasselbe gilt pausiert (Position bleibt, Meditation bleibt pausiert) und waehrend der
      Vorbereitungszeit (sie zaehlt weiter statt neu zu beginnen).
- [x] Wechselt das Geraet waehrend einer laufenden Meditation zwischen hell und dunkel (App sichtbar,
      im Hintergrund oder gesperrt), laeuft sie an derselben Stelle weiter.
- [ ] Eine laufende stille Meditation (Timer) laeuft in denselben Faellen ebenso weiter.
- [ ] Mit Darstellung "System" zeigt die App nach einem Wechsel des Geraets die neue Darstellung
      vollstaendig, einschliesslich Tab-Leiste.
- [x] Umstellen der Darstellung in den Einstellungen wirkt weiterhin sofort in der ganzen App,
      einschliesslich Tab-Leiste.

Offene Punkte: im Simulator (iOS 17.5, 18.4 und 26.5) mit einem nachgestellten Wechsel des Geraets erfuellt,
sichtbar und im Hintergrund. Ein Wechsel bei gesperrtem Geraet und alles am echten Geraet ist noch zu
bestaetigen (siehe Manueller Test). iOS 16 ist nirgends pruefbar.

---

## Reproduktion

1. Einstellungen → Darstellung → "System".
2. Gefuehrte Meditation starten, 15 Sekunden laufen lassen.
3. App in den Hintergrund schicken, 5 Sekunden warten, App wieder oeffnen.
4. Erwartung: Position bei rund 0:20. Beobachtet: Position bei rund 0:05
   (Simulator) bzw. Wiedergabe gestoppt (Geraet).

---

## Manueller Test

Sperrbildschirm und automatischer Wechsel der Darstellung verhalten sich nur am Geraet verlaesslich.

1. Darstellung "System", Meditation starten, App minimieren, 10 Sekunden warten. Erwartung: Der Ton
   laeuft durch.
2. Meditation starten, Geraet sperren, eine Minute warten, entsperren.
3. Erwartung: Die Meditation lief durch.
4. Meditation starten, im Kontrollzentrum zwischen hell und dunkel wechseln.
5. Erwartung: Die Meditation laeuft weiter, der Player zeigt die neue Darstellung.

---

## Hinweise

- Gefunden bei ios-068, aber nicht dadurch verursacht: Der Neuaufbau der Oberflaeche beim Wechsel der
  Darstellung war aelter (ios-038, Commit `ac459763`) und hing nicht am Player.
- **Ursache (belegt):** iOS nimmt beim Verlassen der App Vorschaubilder in hell und in dunkel auf. Bei
  Darstellung "System" wechseln dabei die Farben zweimal, und `.id(resolvedColors)` in
  `ThemeRootView` baute bei jedem Wechsel alle Screens neu auf. Im Log folgt auf den Wechsel im
  Hintergrund innerhalb von rund 30 ms das Ende der Audio-Sitzung des alten Players, danach laedt der
  neue Player die Meditation von vorn. Bei fester Darstellung gibt es keinen Farbwechsel.
- Pausiert oder in der Vorbereitungszeit trat derselbe Fehler auf; eine pausierte Meditation
  spielte danach sogar von selbst los.
- Der Timer lief auch vorher weiter: Sein Zustand haengt an der App, nicht am Screen.
- **Loesung:** Kein Neuaufbau mehr. Farben wandern nur noch ueber das Environment; die Tab-Leiste
  traegt beide Fassungen ihrer Farben in sich (`TabBarTheme`).
- Den Wechsel des Geraets (`simctl ui appearance`, Schalter in den Simulator-Einstellungen) uebernimmt
  auf dem Entwicklungsrechner auch Apples Einstellungen-App nicht. Es liegt also am Simulator, nicht
  an der App.
- Geraetetest am 2026-12-27 (Darstellung "System", gefuehrte Meditation: App minimieren, sperren,
  im Kontrollzentrum hell/dunkel umschalten): in Ordnung. Der Timer und die Farben der Tab-Leiste nach
  einem Geraetewechsel sind am Geraet nicht eigens bestaetigt, iOS 16 ist nirgends pruefbar.
