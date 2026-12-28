---
id: ios-072
title: "Cover der Kulisse vorab erzeugen statt bei jedem Öffnen schneiden"
status: todo
phase: 2-Architektur
priority: niedrig
depends_on: []
---

# Ticket ios-072: Cover der Kulisse vorab erzeugen statt bei jedem Öffnen schneiden

## Was

Für Nutzer ändert sich nichts Sichtbares. Das Cover, das der Sperrbildschirm während einer geführten Meditation zeigt, wird heute bei jedem Öffnen des Players neu aus dem Raumbild der Kulisse geschnitten. Künftig liegt es fertig in der App: Es entsteht einmal, wenn ein Raumbild in die App aufgenommen wird, und der Player nimmt beim Öffnen nur noch das fertige Bild der passenden Darstellung (hell oder dunkel).

## Warum

Der Ausschnitt hängt von nichts ab, was erst beim Öffnen bekannt wäre: Er ergibt sich allein aus dem Raumbild, seinem Seitenverhältnis sowie dem wesentlichen Bereich und dem Beiwerk der Kulisse — nicht aus Gerät oder Bildschirm. Trotzdem rechnet und zeichnet die App ihn bei jeder geführten Meditation neu, und sie braucht dafür einen eigenen Fehlerfall („Raumbild fehlt“). Arbeit, deren Ergebnis feststeht, gehört nicht in den Start einer Meditation. Aufgefallen ist das bei der Messung zu ios-071; mit jeder weiteren Kulisse wächst der Nutzen.

---

## Akzeptanzkriterien

- [ ] Beim Öffnen einer geführten Meditation wird kein Bild mehr zugeschnitten oder gezeichnet; die App nimmt ein fertiges Cover
- [ ] Das Cover auf dem Sperrbildschirm ist für das helle und das dunkle Raumbild Bildpunkt für Bildpunkt dasselbe wie vor der Änderung
- [ ] Hell und dunkel: Das Cover entspricht weiterhin der Darstellung, in der die App beim Start der Meditation erscheint — für die Einstellung „Darstellung“ ebenso wie für die Vorgabe des Geräts
- [ ] Wird das Raumbild einer Kulisse getauscht oder ihr wesentlicher Bereich bzw. ihr Beiwerk geändert, ohne dass das Cover neu entsteht, schlagen Build oder Tests fehl — ein veraltetes Cover kann nicht ausgeliefert werden
- [ ] Bekommt die App eine weitere Kulisse mit Bild, entsteht deren Cover auf demselben Weg, ohne Handarbeit an einem zweiten Bild
- [ ] Eine Kulisse ohne Bild zeigt weiterhin das Cover der App
- [ ] Im Vollbild (Cover auf dem Sperrbildschirm angetippt) ist das Bild weiterhin scharf, nicht sichtbar verpixelt
- [ ] Der Sperrbildschirm zeigt das Cover weiterhin ab Beginn der Wiedergabe, während Vorbereitungszeit, Start-Gong und Atempause keines

---

## Manueller Test

Wie das Cover auf dem Sperrbildschirm tatsächlich aussieht, zeigt nur ein Gerät.

1. Am iPhone in heller Darstellung eine geführte Meditation starten, Bildschirm sperren
2. Erwartung: Das Cover zeigt Sitzkissen und Kerzengruppe vollständig, wie bisher; angetippt im Vollbild scharf
3. Dasselbe in dunkler Darstellung
4. Erwartung: Das dunkle Raumbild als Cover

---

## Hinweise

- ios-069 hat entschieden: Das Cover hängt an der Kulisse, nicht an einem zweiten, getrennt gepflegten Bild — wird das Raumbild getauscht, darf der Sperrbildschirm nicht das alte zeigen. Diese Entscheidung bleibt. Dieses Ticket ändert nur den Zeitpunkt, zu dem das Cover entsteht; ein von Hand gepflegtes zweites Bild kommt nicht in Frage.
- Die Regel, welcher Ausschnitt es wird (quadratisch, wesentlicher Bereich und Beiwerk ganz im Bild), bleibt dieselbe wie in ios-069.
- Ein Bild im Katalog mit heller und dunkler Fassung, das iOS selbst wählt, reicht nicht: Es folgt dem Gerät, nicht der Einstellung „Darstellung“ der App (in ios-069 deshalb verworfen).
- Zeitlich ist wenig zu gewinnen: Gemessen im Simulator (ios-071) kostet das Schneiden rund 3 ms je Öffnen, beim ersten Öffnen nach App-Start rund 55 ms, die überwiegend auf das Laden des Raumbilds entfallen dürften — das braucht die Kulisse ohnehin. Der Gewinn liegt in weniger Arbeit und einem Fehlerfall weniger beim Start.
- Android hat weder Kulisse noch Cover; nicht betroffen.
