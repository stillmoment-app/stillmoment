---
id: ios-074
title: "Sperrbildschirm zeigt die Restzeit der stillen Meditation"
status: in-progress
phase: 3-Feature
priority: mittel
depends_on: []
---

# Ticket ios-074: Sperrbildschirm zeigt die Restzeit der stillen Meditation

**Plan**: `dev-docs/tickets/plans/ios-074.md`

## Was

Während einer stillen Meditation zeigt der Sperrbildschirm eine Karte mit „Stille Meditation“ und der
Restzeit in ganzen Minuten. Ist die Meditation zu Ende, zeigt die Karte „Beendet“.

Die Karte ist eine Live-Aktivität: eine Anzeige, die iOS für die Dauer eines Vorgangs unten auf dem
Sperrbildschirm einblendet, ohne Ton und ohne Mitteilung (wie beim Timer der Uhr-App).

## Warum

Der Standard-Anwendungsfall ist: Timer starten, Telefon weglegen, Bildschirm sperrt. Der Sperrbildschirm
zeigt dann nichts. Wer zwischendurch unsicher wird, ob der Timer noch läuft oder der End-Gong schon war,
muss entsperren und die App ansehen. Ein Blick auf den Sperrbildschirm soll diese Frage beantworten.

---

## Akzeptanzkriterien

- [ ] Nach dem Start einer stillen Meditation zeigt der Sperrbildschirm eine Karte mit dem Text
      „Stille Meditation“ und der Restzeit bis zum Ende der Meditation, Vorbereitungszeit eingeschlossen
- [ ] Die Restzeit steht in ganzen Minuten und ist aufgerundet: bei 9:40 Rest „10 Minuten“, bei 0:56 Rest
      „1 Minute“. Solange die Meditation läuft, steht nie „0“ da
- [ ] Die Restzeit zählt bei gesperrtem Telefon über die ganze Meditation von selbst herunter
- [ ] Die Karte zeigt weder Sekunden noch eine Uhrzeit
- [ ] Mit dem End-Gong zeigt die Karte „Beendet“ statt der Restzeit
- [ ] „Beendet“ erscheint zur Endzeit auch dann, wenn die App in diesem Moment nicht mehr arbeitet
- [ ] „Beendet“ bleibt stehen, bis der Nutzer die App wieder öffnet, längstens 30 Minuten
- [ ] Bricht der Nutzer die Meditation ab, verschwindet die Karte sofort
- [ ] Startet der Nutzer eine neue stille Meditation, zeigt der Sperrbildschirm genau eine Karte, die der
      neuen Meditation
- [ ] Karte auf Deutsch und Englisch, passend zur Sprache des Geräts („1 Minute“ / „12 Minuten“,
      „1 minute“ / „12 minutes“)
- [ ] Hat der Nutzer Live-Aktivitäten für die App ausgeschaltet, läuft die Meditation wie bisher, ohne
      Karte und ohne Hinweis oder Nachfrage
- [ ] Unter iOS 18 erscheint keine Karte; die App verhält sich dort wie bisher
- [ ] Start-, Intervall- und End-Gong spielen weiterhin bei gesperrtem Bildschirm
- [ ] Der Sperrbildschirm bei geführten Meditationen bleibt unverändert

---

## Manueller Test

Der Sperrbildschirm lässt sich nur am echten Gerät prüfen: Im Simulator verhält sich der
Hintergrundbetrieb anders. Die App nach der Installation vom Home-Bildschirm starten, nicht aus Xcode.

Voraussetzung: Einstellungen → Face ID & Code → „Im Sperrzustand Zugriff erlauben“ → „Live-Aktivitäten“ ist
eingeschaltet.

1. Stille Meditation mit 3 Minuten und hörbarem Gong starten, Telefon sofort sperren
2. Sperrbildschirm zwischendurch antippen, ohne zu entsperren
3. Erwartung: Die Karte zeigt „Stille Meditation“ und die Restzeit, in der letzten Minute „1 Minute“
4. End-Gong abwarten
5. Erwartung: Die Karte zeigt „Beendet“
6. Telefon entsperren, App öffnen, wieder sperren
7. Erwartung: Die Karte ist weg
8. Neue Meditation starten, sperren, entsperren und abbrechen
9. Erwartung: Die Karte ist weg

Zusätzlich einmal eine Meditation von 30 Minuten oder länger bei gesperrtem Telefon durchlaufen lassen.

---

## Nicht Teil dieses Tickets

- Sekunden-Countdown, auch nicht in der letzten Minute
- Endzeit auf der Karte („endet um …“, „Beendet um …“)
- Eine Karte für iOS-Versionen unter 18
- Geführte Meditationen: Dort zeigt der Sperrbildschirm bereits die Wiedergabe
- Mitteilung am Ende der Meditation
- Android

---

## Hinweise

**Entscheidungen**

- Nur iOS, vom Nutzer so entschieden.
- Minuten statt Sekunden: Die Karte soll beruhigen, nicht zum Uhrenschauen einladen.
- Erst ab iOS 18: Eine Minutenanzeige, die das System selbst weiterzählt, gibt es vorher nicht. Ein Ersatz
  wäre eine zweite Variante, die sich auf den alten Versionen nicht testen lässt.
- Die Karte zeigt den Soll-Zustand. Sie beweist nicht, dass die App noch arbeitet; das ist bekannt und
  akzeptiert.
- Arbeitet die App zur Endzeit nicht mehr, schaltet die Karte auf „Beendet“, kann aber länger als
  30 Minuten stehen bleiben, bis zum nächsten Öffnen der App oder bis das System sie entfernt;
  hingenommener Randfall.
- Nur die ausgeklappte Dynamic Island zeigt Titel und Restzeit wie die Karte. Die kompakte zeigt ein Symbol
  und die Restzeit, die minimale nur das Symbol.
- Die App umgeht die Einstellung „Im Sperrzustand Zugriff erlauben“ → „Live-Aktivitäten“ nicht: Wer sie
  ausschaltet, will gesperrt nichts sehen.

**Was der Gerätetest ergeben hat** (gesperrtes iPhone, iOS 27.3.1, App nur über Hintergrund-Audio aktiv)

- Die App kann die Karte während der Meditation nicht ändern: Änderungen kamen erst mit dem Beenden an.
  Alles, was sich während der Meditation ändert, muss das System von selbst weiterzählen.
- Die Minutenanzeige des Systems zählt ohne Zutun der App herunter. Sie rundet ab; aufgerundet wird, indem
  das Ende um eine Minute verschoben mitgegeben wird.
- Die App kann die Karte beim End-Gong beenden und dabei den Inhalt ändern.
- Das System schaltet die Karte zu einem beim Start festgelegten Zeitpunkt selbst um, im Test höchstens
  vier Sekunden verspätet.
- Die Karte übernimmt die Sprache nicht von der App: Ohne eigene Übersetzungen blieb sie englisch.
- Ist „Live-Aktivitäten“ unter „Im Sperrzustand Zugriff erlauben“ ausgeschaltet, zeigt iOS statt des Textes
  Balken, bis Face ID den Nutzer erkannt hat. Eingeschaltet ist der Text auch bei liegendem, gesperrtem
  Telefon lesbar (iPhone 13 mini).

**Ungeprüft**

- Ob sich eine bereits beendete Karte beim Öffnen der App nachträglich entfernen lässt. Geht das nicht,
  Rückfrage an den Nutzer statt einer Ersatzlösung.
- Always-On-Display, Dynamic Island, StandBy und Apple Watch. iOS verlangt für die Dynamic Island eigene
  Ansichten; was sie zeigen, steht unter „Entscheidungen“.
- Meditationen über 5 Minuten sowie iOS 18 und 26.

**Rahmenbedingungen**

- Die Karte braucht die erste Erweiterung dieser Art in der App. Release-Ablauf (Signierung, Upload) und
  Screenshot-Erzeugung müssen danach weiter durchlaufen.
- Der Spike auf dem Branch `spike/timer-live-activity` ist Wegwerf-Code und dient nur als Beleg.
- Recherche zu Lösungen anderer Meditations-Apps: Kleine Timer-Apps (Center, Lotus Bud, Zenitizer) nutzen
  dieselbe Art Karte; ein dort gemeldeter Fehler war eine Karte, die nach dem Ende weiter „läuft“ zeigte.
- Nebenfund zum Mitbeheben: Die App erklärt in ihren Einstellungen eine Berechtigung für Mitteilungen
  („notify you when your meditation session is complete“), ohne je Mitteilungen zu senden.
