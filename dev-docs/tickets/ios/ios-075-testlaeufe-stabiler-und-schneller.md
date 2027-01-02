---
id: ios-075
title: "Testläufe stabiler und schneller"
status: todo
phase: 5-QA
priority: niedrig
depends_on: []
---

# Ticket ios-075: Testläufe stabiler und schneller

## Was

Testläufe auf dem Simulator starten zuverlässig, stören sich nicht gegenseitig und lassen den Simulator in Ruhe, mit dem von Hand gearbeitet wird. Die UI-Tests laufen spürbar kürzer, ohne unzuverlässiger zu werden.

## Warum

Für Nutzer der App ändert sich nichts. Betroffen sind alle, die Tests laufen lassen: der Entwickler und die Coding-Agenten.

Heute teilen sich alle Testläufe einen einzigen Simulator, denselben, der auch von Hand benutzt wird. Niemand weiß, in welchem Zustand er ist, und niemand darf ihn gefahrlos zurücksetzen: Das Zurücksetzen löscht alle Simulatoren des Rechners. Bei der Umsetzung von shared-152 kostete das Stunden:

- Läufe, in denen kein einziger Test startete („Timed out waiting for AX loaded notification"), auf iOS 26.5 und auf iOS 17.5, auch kurz nach einem Neustart des Simulators.
- Zwei Läufe zur selben Zeit auf demselben Simulator.
- Läufe bei schlafendem Mac, deren Audio-Tests dann scheitern und die nicht gewertet werden können.

Die UI-Tests sind außerdem langsamer als nötig. Gemessen an den 17 Tests der Bibliothek (iOS 26.5, zusammen 354 s):

| Anteil | Zeit |
|---|---|
| App starten und beenden (22 Starts für 17 Tests) | 145 s |
| Wartezeit, bevor ein schon vorhandenes Element geprüft wird (97-mal) | 102 s |
| Tippen, Wischen | 54 s |
| Prüfen und Übriges | 48 s |

Dazu kommen 14 feste Pausen in den UI-Tests.

---

## Akzeptanzkriterien

### Stabil

- [ ] Ein Testlauf verändert den von Hand benutzten Simulator nicht: Er läuft dort nicht, installiert dort nichts und setzt ihn nicht zurück.
- [ ] Das Zurücksetzen der Simulatoren für Tests lässt alle anderen Simulatoren des Rechners samt ihren Daten unberührt.
- [ ] Auf einem Rechner ohne vorbereitete Simulatoren führt ein einziger Befehl zu einem lauffähigen Testlauf; ihn erneut auszuführen ändert nichts.
- [ ] Startet ein Simulator nicht richtig, holt der Testlauf das selbst nach und läuft dann durch. Gelingt es auch beim zweiten Versuch nicht, endet er mit einer Meldung, die den Simulator als Ursache nennt, statt mit roten Tests.
- [ ] Zwei Testläufe, die zur selben Zeit gestartet werden, enden beide mit demselben Ergebnis wie einzeln gestartet.
- [ ] Ein Rechner, der bei geöffnetem Deckel sich selbst überlassen ist, schläft während eines Testlaufs nicht ein.
- [ ] Tests auf einer älteren iOS-Version (heute 17.5) lassen sich mit demselben Befehl starten wie auf der aktuellen.

### Schnell

- [ ] `make test-ui` dauert auf demselben Rechner mindestens 25 % kürzer als vor der Änderung. Beide Zeiten stehen im Ticket.
- [ ] Die Höchstwartezeiten der UI-Tests sind nicht kürzer als vorher.
- [ ] Zehn aufeinanderfolgende Läufe von `make test-ui` sind grün.

### Erhalt

- [ ] `make test-unit-agent`, `make test-single-agent`, `make test-ui` und die Screenshot-Läufe werden aufgerufen wie bisher und liefern dieselben Ergebnisse.
- [ ] Die Prüfungen in der CI laufen weiter.

---

## Nicht Teil dieses Tickets

- UI-Tests gleichzeitig auf mehreren Simulatoren
- Mehrere Tests in einem App-Start
- Android

---

## Hinweise

- Gleichzeitige UI-Tests und mehrere Tests je App-Start sind ausgeschlossen, weil sie die Läufe unzuverlässiger machen: Tests sollen sich keinen Zustand teilen.
- Ein zugeklappter Deckel lässt sich nicht abfangen; Läufe bei zugeklapptem Deckel werden weiterhin nicht gewertet.
- Der Startfehler trat auch auf einem frisch gestarteten Simulator auf. Ein lange laufender Simulator erklärt ihn also nicht allein; ob die Änderung ihn beseitigt, zeigt erst die Messung.
- Gemessen ist bisher nur, wo die Zeit bleibt, nicht die erreichbare Ersparnis. Die 25 % sind eine Schätzung aus der Tabelle oben.
- Der Anteil der Läufe, in denen kein Test startet, wird vor und nach der Änderung festgehalten.
