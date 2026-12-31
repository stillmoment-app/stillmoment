---
id: shared-149
title: "Heller Modus: ruhiger Grund, klare Kanten, lesbare Abschnittsüberschriften"
status:
  ios: in-progress
  android: in-progress
phase: 4-Polish
priority: niedrig
depends_on: []
---

# Ticket shared-149: Heller Modus: ruhiger Grund, klare Kanten, lesbare Abschnittsüberschriften

**Plan**: `dev-docs/tickets/plans/shared-149.md`

## Was

Die helle Darstellung bekommt eine neue Palette „Ruhiges Papier": ein heller Sandgrund mit warmem Schein am unteren Rand, fast weiße Karten, dunkle Tinte und ein sattes Terrakotta als Akzent. Scrollende Listen enden mit klarer Kante unter dem Kopfbereich und über der Tab-Leiste. Abschnittsüberschriften sind im hellen Modus dunkler und kräftiger gesetzt.

Die dunkle Darstellung bleibt, wie sie ist.

## Warum

Im hellen Modus wirkten die Farben blass und verwaschen: Grund, Akzent und Text lagen im selben Pfirsichton, der Akzent ging darin unter. Abgeschaltete Zeilen der Timer-Einstellungen und die Abschnittsüberschriften waren schwer zu lesen. Über der Tab-Leiste verschwamm der Inhalt (Bibliothek) oder lag unter einem weißen Schleier (Einstellungen), und beide Screens verhielten sich dabei unterschiedlich.

iOS ist auf dem Branch `experiment/heller-modus-ruhiges-papier` als Experiment umgesetzt und vom Nutzer im Simulator für gut befunden. Dieses Ticket macht daraus einen übernahmefähigen Stand auf beiden Plattformen.

---

## Akzeptanzkriterien

- [ ] Hell: Der Bildschirmgrund ist ein heller Sandton, der nach unten wärmer wird; Karten sind fast weiß und heben sich sichtbar ab.
- [ ] Hell: Akzent (Abspielknopf, Lehrername, Ringbogen, Werte der Timer-Einstellungen) ist ein sattes Terrakotta und auf jeder Stelle des Grunds lesbar; Haupt- und Nebentext erfüllen dort 4,5:1 – auch am unteren, dunkelsten Ende des Verlaufs.
- [ ] Hell: Abgeschaltete Zeilen der Timer-Einstellungen („Intervall – Aus") sind lesbar und trotzdem erkennbar schwächer als eingeschaltete.
- [ ] Hell: Abschnittsüberschriften (Einstellungen, Klang- und Schrift-Nachweise, weitere Stellen mit derselben Überschriftenart) stehen in der Farbe des Haupttexts und in normaler statt dünner Schriftstärke.
- [ ] Hell, „Fetter Text" in den Bedienungshilfen eingeschaltet: Abschnittsüberschriften sind kräftiger als ohne diese Einstellung.
- [ ] Bibliothek (Liste, Suchergebnisse, Suchverlauf), das Bearbeiten einer Meditation, Einstellungen samt Unterseiten und die Unterseiten der Timer-Einstellungen (Gong, Hintergrund, Vorbereitung, Intervall): Scrollender Inhalt endet mit klarer Kante unter dem Kopfbereich und über der Tab-Leiste – kein Verschwimmen, kein Schleier, kein Text hinter Titel oder Tab-Leiste. Alle diese Screens verhalten sich gleich.
- [ ] Am Ende einer Liste steht die letzte Zeile vollständig sichtbar über der Tab-Leiste, auf allen genannten Screens mit gleichem Abstand.
- [ ] Hell: Der Mond im Timer passt zum neuen Grund (kein gelblich-pfirsichfarbener Fleck auf Sand).
- [ ] Erhalt: Die dunkle Darstellung sieht aus wie vorher – Farben, Schriftstärken und die Abschwächung abgeschalteter Timer-Zeilen.
- [ ] Erhalt: Player und laufender Timer vor der Kulisse bleiben lesbar (kleine Schrift 4,5:1, Grafik 3:1 gegen das Bild).
- [ ] Erhalt: Ein Wechsel zwischen hell und dunkel beendet keine laufende Meditation.
- [ ] Die Typografie-Übersicht im Debug-Bereich zeigt für Abschnittsüberschriften den Schnitt, der tatsächlich gerendert wird.

---

## Manueller Test

Farbwirkung und Kanten lassen sich nicht automatisch beurteilen.

1. Darstellung „Hell" wählen, Bibliothek mit mehr Einträgen als auf den Bildschirm passen durchscrollen.
2. Einstellungen und Klang-Nachweise durchscrollen.
3. Timer öffnen, eine Einstellung ausschalten, eine Unterseite öffnen und scrollen.
4. Erwartung: klare Kanten an Kopfbereich und Tab-Leiste, lesbare Überschriften und abgeschaltete Zeilen, kein Schleier.
5. Darstellung „Dunkel": dieselben Screens, Erwartung: Farben und Schrift wie vor der Änderung.

---

## UX-Konsistenz

| Verhalten | iOS | Android |
|-----------|-----|---------|
| Tab-Leiste | Ab iOS 26 schwebende Glas-Leiste des Systems, davor durchgehend | Durchgehende Leiste |
| Rand über der Tab-Leiste | Klare Kante | Klare Kante; das bisherige weiche Ausblenden entfällt auch hier |

---

## Hinweise

- Die Farbwerte der hellen Palette stehen auf dem Branch `experiment/heller-modus-ruhiges-papier` und gelten als abgenommen. Android übernimmt dieselben Werte.
- Die Farben vor der Kulisse (Akzent und kleine Schrift vor dem Bild, Lichtpunkt der Wellenform) bleiben unverändert: Sie sind am Bild ausgemessen, nicht am Verlauf.
- Das weiche Ausblenden über der Tab-Leiste kommt nicht zurück: Mit fast weißen Karten auf Sand wird daraus ein Schmier.
- Gesperrte Filter-Pillen der Bibliothek bleiben so blass wie bisher; iOS schwächt gesperrte Knöpfe zusätzlich selbst ab, und eine nicht wählbare Pille darf zurücktreten.
- iOS 16 und 17 lassen sich nur eingeschränkt prüfen (siehe `ios/CLAUDE.md`); dort gibt es die schwebende Leiste nicht.
