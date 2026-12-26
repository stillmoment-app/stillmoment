---
id: android-101
title: "Player mit Raumbild und beruhigter Oberflaeche"
status: todo
phase: 4-Polish
priority: mittel
depends_on: [ios-068]
---

# Ticket android-101: Player mit Raumbild und beruhigter Oberflaeche

## Was

Der Player einer gefuehrten Meditation zeigt statt des Farbverlaufs ein Raumbild: ein stiller
Raum mit Sitzkissen, Matte und Kerzen vor einer schlichten Wand, hell in der hellen und dunkel
in der dunklen Darstellung. Die Oberflaeche darueber wird ruhiger:

- Die Uebersicht ueber die ganze Meditation weicht einer feinen Fortschrittslinie mit Perle.
- Die Restzeit steht in Worten da ("noch 12 Minuten") statt als "NOCH 12:34".
- Die Wellenform bleibt, verliert aber ihr technisches Beiwerk: statt senkrechter Jetzt-Linie mit
  Dreieck und pulsierendem Punkt markiert nur noch ein ruhiger Lichtpunkt die Gegenwart.
- Der Pause/Play-Knopf wird ein zurueckgenommener Glas-Knopf auf dem Holzboden.

Das Bild samt allem, was an ihm haengt, heisst **Kulisse** (Glossar). Sie ist so gefasst, dass wir
das Bild an einer Stelle tauschen koennen.

iOS hat das mit ios-068 umgesetzt. Android soll sich gleich verhalten und gleich aussehen.

## Warum

Der Player wirkt technisch: Messlinie, Dreieck, pulsierender Punkt, zwei Wellenformen und eine
Zeit in Ziffern erinnern an ein Schnittprogramm, nicht an eine Pause. Wer eine Meditation startet,
soll in einem Raum ankommen. Beide Plattformen sollen denselben Player zeigen.

Die Wellenform bleibt bewusst: Sie ersetzt die sprechende Person. Sie zeigt, wann gesprochen wird
und wann Stille ist.

---

## Akzeptanzkriterien

### Kulisse

- [ ] Der Player zeigt waehrend Vorbereitung, Start-Gong, Atempause und Wiedergabe (auch pausiert)
      das Raumbild bildschirmfuellend, auch hinter Statusleiste und Navigationsleiste des Systems.
      In der hellen Darstellung das helle Bild, in der dunklen das dunkle. Wechselt die Darstellung
      (Einstellung "Darstellung" oder Geraet), wechselt das Bild mit.
- [ ] Ueber dem Bild liegt ein Schleier in der Hintergrundfarbe der Darstellung, oben am
      staerksten. Lehrer, Titel und Restzeit sind in beiden Darstellungen vor der Wand lesbar.
- [ ] Bildausschnitt: Kerzengruppe links, Kissen und Matte sind vollstaendig sichtbar, solange das
      Format dafuer breit genug ist. Die einzelne Kerze rechts ist entweder ganz zu sehen oder ganz
      ausserhalb, nie angeschnitten. Beispiele (Breite × Hoehe):
      - 360 × 780 (19,5:9): Gruppe vollstaendig sichtbar, Ausschnitt nach links verschoben,
        rechte Kerze ausserhalb.
      - 360 × 640 (16:9): Gruppe vollstaendig sichtbar, rechte Kerze ausserhalb.
      - 360 × 800 (20:9): Die Gruppe ist einen Hauch breiter als der Ausschnitt; sie steht
        mittig, rechte Kerze ausserhalb.
      - Format, in dem das Bild in voller Breite passt (Tablet, Querformat): Bild mittig, alles
        in der Breite sichtbar; in der Hoehe bleiben Kerzen, Kissen und Matte sichtbar.
      - Format, das schmaler ist als die Gruppe (sehr schmales Fenster): die Gruppe steht mittig.
- [ ] Bekommt die Kulisse ein anderes Bild mit dessen Angaben (wesentlicher Bereich, Bodenkante,
      Schleier), zeigt der Player dieses mit passendem Ausschnitt; Anordnung und Bedienung bleiben
      gleich. Eine Kulisse ohne Bild zeigt den bisherigen Farbverlauf.

### Wiedergabe

- [ ] Von oben nach unten: Schliessen, Lehrer, Titel, Wellenform, Fortschrittslinie mit Perle,
      Restzeit, Pause/Play-Knopf. Die Wellenform steht senkrecht genau in der Mitte zwischen der
      Grundlinie der letzten Titelzeile und der sichtbaren Fortschrittslinie, bei ein- und
      zweizeiligem Titel. Die
      Uebersicht ueber die ganze Meditation gibt es nicht mehr.
- [ ] Die Perle steht am gespielten Anteil des Wiedergabe-Bereichs: am Anfang ganz links, nach der
      Haelfte in der Mitte, am Ende ganz rechts. Links von ihr ist die Linie in Akzentfarbe.
- [ ] Aufsetzen auf der Fortschrittslinie allein springt nicht. Ein Tipp springt beim Abheben an
      diese Stelle des Wiedergabe-Bereichs. Beispiel: Meditation 20:00 mit Wiedergabe-Bereich
      2:00–12:00, Tipp in die Mitte → Position 7:00. Tipps links oder rechts neben der Linie landen
      am Anfang bzw. Ende des Bereichs. Hebt der Finger ausserhalb der Tippflaeche ab, passiert
      nichts.
- [ ] Ziehen auf der Fortschrittslinie folgt dem Finger wie das Ziehen der Wellenform: Die
      Wiedergabe haelt an, die Perle wandert mit, darunter steht die genaue Position; erst beim
      Loslassen springt die Meditation dorthin und laeuft weiter, falls sie vorher lief.
- [ ] Nimmt das System die Beruehrung mitten im Ziehen weg (z.B. Geraet gesperrt), bleibt die Position
      wie vor dem Ziehen, an der Wellenform wie an der Fortschrittslinie. Lief die Meditation, laeuft
      sie dort weiter, und Wellenform, Perle und Restzeit laufen mit.
- [ ] Wer bei laufender Wiedergabe ans Ende des Wiedergabe-Bereichs zieht, tippt oder vorspringt (auch
      aus der Benachrichtigung und vom Sperrbildschirm), erlebt dasselbe wie am natuerlichen Ende: End-Gong, falls eingestellt, und
      Abschlussansicht. Pausiert bleibt es dort pausiert; Play schliesst die Meditation dann ab. Der
      abgeschnittene Rest hinter dem Wiedergabe-Bereich ist nie zu hoeren. Beispiel: Meditation 20:00
      mit Bereich 2:00–12:00, Tipp ganz rechts → Abschlussansicht, nicht die Aufnahme ab 12:00.
- [ ] Hat ein Anruf den Vorlauf (Vorbereitung, Start-Gong, Atempause) abgebrochen und der Player wartet
      pausiert am Anfang, verstellen Tippen und Ziehen nichts. Play beginnt mit dem Vorlauf, danach
      startet die Meditation an ihrem Anfang.
- [ ] Die Restzeit steht in Worten, gezaehlt bis zum Ende des Wiedergabe-Bereichs. Pausiert bleibt sie
      stehen (12:34 → weiter "noch 12 Minuten"); dass pausiert ist, zeigt der Knopf:

      | Rest | Deutsch | Englisch |
      |------|---------|----------|
      | 12:34 | noch 12 Minuten | 12 minutes left |
      | 75:10 | noch 75 Minuten | 75 minutes left |
      | 1:59 bis 1:00 | noch 1 Minute | 1 minute left |
      | 0:59 | noch 59 Sekunden | 59 seconds left |
      | 0:01 und weniger | noch 1 Sekunde | 1 second left |
      | zu Ende, auch pausiert am Ende | beendet | finished |

- [ ] Waehrend man Wellenform oder Fortschrittslinie zieht, steht an Stelle der Restzeit die genaue Position
      "mm:ss / mm:ss" (Position im Wiedergabe-Bereich / dessen Laenge), danach wieder die Restzeit.
- [ ] Die Wellenform zeigt weiterhin Balken und laesst sich ziehen wie bisher (nie ueber den
      Wiedergabe-Bereich hinaus). Gespielte Balken links der Mitte in Akzentfarbe, kommende rechts
      gut sichtbar vor dem Bild, Stille als Reihe kleiner Punkte.
- [ ] In der Mitte der Wellenform steht nur ein Lichtpunkt: keine senkrechte Linie, kein Dreieck,
      kein pulsierender Punkt. Dunkle Darstellung: heller warmer Punkt mit weichem Schein. Helle
      Darstellung: dunkles Kupferrot. Der Punkt bewegt sich nicht.
- [ ] Wellenform, Fortschrittslinie und Restzeit liegen vor der Wand, oberhalb der Bodenkante des
      Bildes, der Pause/Play-Knopf auf dem Boden unterhalb der Matte — im Hochformat auf 360 × 800
      und 360 × 640, mit ein- und zweizeiligem Titel.
- [ ] Der Pause/Play-Knopf ist in beiden Darstellungen dunkles, durchscheinendes Glas mit feinem
      hellem Rand und hellem Symbol. Tippen pausiert und setzt fort wie bisher.
- [ ] Kann die Wellenform einer Meditation nicht berechnet werden, zeigt der Player an ihrer Stelle
      weiterhin eine schlichte Linie mit dem Lichtpunkt; Fortschrittslinie, Restzeit und Knopf
      funktionieren.

### Vorbereitung

- [ ] Waehrend der Vorbereitungszeit stehen Lehrer, Titel, Ring, Countdown-Zahl und "Vorbereitung"
      vor dem Raumbild. Der Ring ist in beiden Darstellungen vor der Wand erkennbar. Waehrend
      Start-Gong und Atempause bleibt der Ring leer wie bisher.

### Uebergang und Erhalt

- [ ] Endet die Meditation, erscheint die Abschlussansicht unveraendert auf dem Farbverlauf. Das
      Raumbild blendet dabei weich aus, ohne harten Schnitt.
- [ ] TalkBack, in dieser Reihenfolge: Lehrer, Titel (als Ueberschrift), Abspielposition (einstellbar
      wie bisher), Gesamtfortschritt (Wert "mm:ss von mm:ss"), Restzeit (nur der sichtbare Satz:
      "noch 15 Minuten", auch pausiert) und Pause/Play sind ansagbar. Ein Doppeltipp auf den
      Gesamtfortschritt verstellt nichts. Das Raumbild selbst wird nicht angesagt.
- [ ] Bei groesster Schriftgroesse ueberlappen Titel, Fortschrittslinie, Restzeit, Wellenform und
      Knopf einander nicht.
- [ ] Sind Animationen im System ausgeschaltet, rueckt die Wellenform schrittweise weiter wie
      bisher; es gibt keine neue Dauerbewegung.
- [ ] Auto-Start beim Oeffnen, Pausieren und Fortsetzen (auch aus der Benachrichtigung und vom
      Sperrbildschirm), Schliessen sowie das Verhalten bei gesperrtem Bildschirm sind unveraendert,
      bis auf das Ende des Wiedergabe-Bereichs (siehe oben).
- [ ] Drehen des Geraets oder ein Wechsel der Darstellung waehrend der Wiedergabe unterbricht sie
      nicht.

---

## Manueller Test

Ob Ausschnitt, Schleier und Farben vor dem Bild stimmig aussehen, laesst sich nicht automatisch
belegen — die Rechenregel des Ausschnitts schon, der Eindruck nicht.

1. Player auf einem schmalen Telefon (20:9 oder 21:9) und einem mit 16:9 oeffnen, jeweils in heller und
   dunkler Darstellung, mit Vorbereitungszeit; zusaetzlich einmal im Querformat oder auf einem
   Tablet.
2. Erwartung: Kerzengruppe, Kissen und Matte ganz sichtbar, rechte Kerze nicht angeschnitten;
   Text, Ring, Fortschrittslinie und kommende Balken vor der Wand gut lesbar; im Hochformat
   Wellenform ueber dem Kissen, Knopf auf dem Boden.
3. Meditation zu Ende laufen lassen. Erwartung: weiches Ueberblenden zur Abschlussansicht.
4. Mit TalkBack durch den Player wischen. Erwartung: Ansagen wie im Kriterium oben.

---

## Nicht Teil dieses Tickets

- Eine Einstellung, mit der Nutzer die Kulisse waehlen (spaeter: Auswahl aus mitgelieferten
  Kulissen, einschliesslich "kein Bild"). Kein eigenes Bild der Nutzer.
- Abschlussansicht: bleibt auf dem Farbverlauf.
- Timer-Tab.
- Bewegung im Bild (flackernde Kerzen, Rauch).
- Das Bild in der Medien-Benachrichtigung und auf dem Sperrbildschirm.

---

## Hinweise

**Referenz.** ios-068 ist die Referenz-Umsetzung: gleiche Bilder, gleiche Masse, gleiche Regel fuer
den Ausschnitt, gleiche Texte, gleiche Farbrollen. Die Regel fuer den Ausschnitt steht in
`dev-docs/tickets/plans/ios-068.md`, die Kulisse im Glossar.

**Schleier und Farben.** Massgeblich ist der iOS-Code: `PlayerBackdrop.room` fuer den Schleier,
`ThemeColors` fuer die Farbrollen. Die Entwurfswerte im Plan sind ueberholt; mit ihnen reicht der
Kontrast vor der Wand nicht.

**Bilder.** Quadratisch, 2048 × 2048, dieselbe Szene hell und dunkel, KI-generiert — wir duerfen
sie anpassen und ersetzen. Android verwendet dieselben beiden Bilder wie iOS.

**Masse des Bildes** (Anteil der Bildbreite bzw. -hoehe, an beiden Bildern gleich):

| Was | Bereich |
|-----|---------|
| Wesentliche Gruppe: linke Kerzenschale bis rechter Mattenrand | 20,4 % – 65,5 % der Breite |
| Einzelne Kerze rechts | 69,9 % – 77,1 % der Breite |
| Bodenkante (Wand trifft Holzboden) | ca. 64,5 % der Hoehe |
| Kerzenflamme oben bis Unterkante der Matte | ca. 66 % – 82 % der Hoehe |

Massgeblich sind die Werte, die iOS am Ende verwendet.

**Anders als auf iOS:** Android-Geraete haben viele Seitenverhaeltnisse, und die App laeuft auch im
Querformat, auf Tablets und in geteilten Fenstern. Die Regel fuer den Ausschnitt muss dort
ebenfalls ein sauberes Bild liefern; die Anordnung "Wellenform vor der Wand, Knopf auf dem Boden"
gilt fuer das Hochformat.

**Schmale Geraete.** Die Gruppe braucht 45,1 % der Bildbreite. Ein Geraet mit 19,5:9 zeigt 46,2 %,
eines mit 20:9 nur 45,0 %, eines mit 21:9 nur 42,9 %. Bei 20:9 fehlen links und rechts Bruchteile
eines Punkts, bei 21:9 je gut 1 % der Bildbreite (Rand der Kerzenschale, Rand der Matte). Stoert
das, ist die Loesung ein neu komponiertes Bild mit engerer Gruppe, nicht eine andere Regel.

**Entscheidungen aus der Abstimmung des Entwurfs:**

- Die Wellenform bleibt als Balken. Eine weiche Kurve wurde verworfen: Sie zeigt Stille schlechter.
- Der Ausschnitt wird gerechnet, nicht das Bild neu komponiert.
- Der Glas-Knopf ist in beiden Darstellungen dunkel: Der Boden ist in beiden Bildern dunkles Holz.
- Der Lichtpunkt ist in der hellen Darstellung dunkel, weil ein heller Punkt vor heller Wand
  verschwindet.
- Unter einer Minute zaehlt die Restzeit in Sekunden, darueber in ganzen, abgerundeten Minuten.

**Schleier laut Entwurf** (von oben nach unten, Deckkraft der Hintergrundfarbe):
dunkel 72 % → 45 % bei 30 % der Hoehe → 30 % bei 52 % → 0 % von 64 % bis 84 % → 50 % am unteren
Rand; hell 60 % → 40 % bei 30 % → 0 % ab 60 %.

**Folgen ausserhalb der App.** Der Store-Screenshot des Players aendert sich mit dem naechsten
Release.

---

<!--
Das Ticket beschreibt das Problem, der Umsetzer waehlt die Loesung.
Fachbegriffe aus dev-docs/reference/glossary.md.
Dateien, Code und Vorgehen findet /plan-ticket kurz vor der Umsetzung.
-->
