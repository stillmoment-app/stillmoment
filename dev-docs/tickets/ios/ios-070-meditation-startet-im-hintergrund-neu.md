---
id: ios-070
title: "Geführte Meditation bricht bei Darstellung System ab, wenn man die App verlässt"
status: todo
phase: 1-Quick Fix
priority: hoch
depends_on: []
---

# Ticket ios-070: Geführte Meditation bricht bei Darstellung System ab, wenn man die App verlässt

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

- [ ] Darstellung "System", Meditation bei 0:15: App in den Hintergrund, nach 5 Sekunden zurueck.
      Die Meditation lief ohne Unterbrechung weiter und steht bei rund 0:20.
- [ ] Dasselbe gilt pausiert (Position bleibt, Meditation bleibt pausiert) und waehrend der
      Vorbereitungszeit (sie zaehlt weiter statt neu zu beginnen).
- [ ] Wechselt das Geraet waehrend einer laufenden Meditation zwischen hell und dunkel (App sichtbar,
      im Hintergrund oder gesperrt), laeuft sie an derselben Stelle weiter.
- [ ] Eine laufende stille Meditation (Timer) laeuft in denselben Faellen ebenso weiter.
- [ ] Mit Darstellung "System" zeigt die App nach einem Wechsel des Geraets die neue Darstellung
      vollstaendig, einschliesslich Tab-Leiste.
- [ ] Umstellen der Darstellung in den Einstellungen wirkt weiterhin sofort in der ganzen App,
      einschliesslich Tab-Leiste.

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
  Darstellung ist aelter (ios-038, Commit `ac459763`) und haengt nicht am Player.
- Vermutung zur Ursache: iOS nimmt beim Verlassen der App Vorschaubilder in beiden Darstellungen auf.
  Fuer die App ist das ein Wechsel der Darstellung.
- Im Simulator uebernahm die App einen Wechsel des Geraets waehrend sie lief gar nicht, auch nicht in
  der Bibliothek. Ob das am Simulator liegt, ist offen.
