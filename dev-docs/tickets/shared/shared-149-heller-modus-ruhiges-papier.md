---
id: shared-149
title: "Heller Modus: ruhiger Grund, ruhige Ränder beim Scrollen, lesbare Abschnittsüberschriften"
status:
  ios: in-progress
  android: todo
phase: 4-Polish
priority: niedrig
depends_on: []
---

# Ticket shared-149: Heller Modus: ruhiger Grund, ruhige Ränder beim Scrollen, lesbare Abschnittsüberschriften

**Plan**: `dev-docs/tickets/plans/shared-149.md`

## Was

Die helle Darstellung bekommt eine neue Palette „Ruhiges Papier": ein heller Sandgrund mit warmem Schein am unteren Rand, fast weiße Karten, dunkle Tinte und ein sattes Terrakotta als Akzent. Scrollende Listen enden mit klarer Kante unter dem Kopfbereich; unter der schwebenden Tab-Leiste von iOS 26 laufen sie weich durch, über einer deckenden Tab-Leiste enden sie. Abschnittsüberschriften sind im hellen Modus dunkler und kräftiger gesetzt.

Die dunkle Darstellung bleibt, wie sie ist.

## Warum

Im hellen Modus wirkten die Farben blass und verwaschen: Grund, Akzent und Text lagen im selben Pfirsichton, der Akzent ging darin unter. Abgeschaltete Zeilen der Timer-Einstellungen und die Abschnittsüberschriften waren schwer zu lesen. Über der Tab-Leiste verschwamm der Inhalt (Bibliothek) oder lag unter einem weißen Schleier (Einstellungen), und beide Screens verhielten sich dabei unterschiedlich.

---

## Akzeptanzkriterien

- [ ] Hell: Der Bildschirmgrund ist ein heller Sandton, der nach unten wärmer wird; Karten sind fast weiß und heben sich sichtbar ab.
- [ ] Hell: Akzent (Abspielknopf, Lehrername, Ringbogen, Werte der Timer-Einstellungen) ist ein sattes Terrakotta und auf jeder Stelle des Grunds lesbar; Haupt- und Nebentext erfüllen dort 4,5:1 – auch am unteren, dunkelsten Ende des Verlaufs.
- [ ] Hell: Abgeschaltete Zeilen der Timer-Einstellungen („Intervall – Aus") sind lesbar und trotzdem erkennbar schwächer als eingeschaltete.
- [ ] Hell: Abschnittsüberschriften (Einstellungen, Klang- und Schrift-Nachweise, weitere Stellen mit derselben Überschriftenart) stehen in der Farbe des Haupttexts und in normaler statt dünner Schriftstärke.
- [ ] Hell, „Fetter Text" in den Bedienungshilfen eingeschaltet: Abschnittsüberschriften sind kräftiger als ohne diese Einstellung.
- [ ] Bibliothek (Liste, Suchergebnisse, Suchverlauf), das Bearbeiten einer Meditation, Einstellungen samt Unterseiten und die Unterseiten der Timer-Einstellungen (Gong, Hintergrund, Vorbereitung, Intervall): Scrollender Inhalt endet mit klarer Kante unter dem Kopfbereich, kein Text steht hinter dem Titel. Unten läuft er auf iOS 26 unter der schwebenden Tab-Leiste durch, mit dem weichen Übergang des Systems; auf Android und vor iOS 26 endet er über der deckenden Tab-Leiste. Alle diese Screens verhalten sich gleich.
- [ ] Am Ende einer Liste steht die letzte Zeile vollständig sichtbar über der Tab-Leiste, auf allen genannten Screens mit gleichem Abstand.
- [ ] Hell (nur Android, auf iOS steht der Mond vor dem Himmelsbild): Der Mond im Timer passt zum neuen Grund (kein gelblich-pfirsichfarbener Fleck auf Sand).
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
4. Erwartung: klare Kante unter dem Kopfbereich, lesbare Überschriften und abgeschaltete Zeilen. An der Tab-Leiste: auf iOS 26 läuft der Inhalt weich darunter durch, sonst endet er über ihr. Ganz ans Ende gescrollt steht die letzte Zeile frei darüber.
5. Darstellung „Dunkel": dieselben Screens, Erwartung: Farben und Schrift wie vor der Änderung.

---

## UX-Konsistenz

| Verhalten | iOS | Android |
|-----------|-----|---------|
| Tab-Leiste | Ab iOS 26 schwebende Glas-Leiste des Systems, davor durchgehend | Durchgehende Leiste |
| Rand an der Tab-Leiste | Ab iOS 26 läuft der Inhalt unter der Glas-Leiste durch, mit weichem Übergang; davor endet er über der deckenden Leiste | Offen: Inhalt endet über der deckenden Leiste, hell mit feiner Linie |

---

## Hinweise

- Die Android-Umsetzung liegt auf dem Branch `shared-149-android` (am Gerät ungeprüft, ohne `make check`) und wird dort weitergeführt. Vor dem Weiterarbeiten dort `main` hereinholen und die Rücknahme des Android-Teils (`git log --grep "revert(android): #shared-149"`) mit `git revert` aufheben; ein einfacher Merge bringt die Android-Änderungen sonst nicht zurück.
- Die Farbwerte der hellen Palette stehen in `ios/StillMoment/Presentation/Theme/ThemeColors+Palettes.swift` und gelten als abgenommen. Android übernimmt dieselben Werte.
- Die Farben vor der Kulisse (Akzent und kleine Schrift vor dem Bild, Lichtpunkt der Wellenform) bleiben unverändert: Sie sind am Bild ausgemessen, nicht am Verlauf.
- Den weichen Übergang an der Tab-Leiste zeichnet allein das System. Ein eigenes Ausblenden gibt es nicht: Mit fast weißen Karten auf Sand wird daraus ein Schmier.
- Auf iOS 26 scheint Text verzerrt durch die Glas-Leiste. Das gehört zum Glas-Effekt und ist so gewählt.
- Gesperrte Filter-Pillen der Bibliothek bleiben so blass wie bisher; iOS schwächt gesperrte Knöpfe zusätzlich selbst ab, und eine nicht wählbare Pille darf zurücktreten.
- iOS 16 und 17 lassen sich nur eingeschränkt prüfen (siehe `ios/CLAUDE.md`); dort gibt es die schwebende Leiste nicht.
