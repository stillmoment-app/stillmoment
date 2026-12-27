---
id: ios-068
title: "Player mit Raumbild und beruhigter Oberflaeche"
status: done
phase: 4-Polish
priority: mittel
depends_on: []
---

# Ticket ios-068: Player mit Raumbild und beruhigter Oberflaeche

**Plan**: `dev-docs/tickets/plans/ios-068.md`

## Was

Der Player einer gefuehrten Meditation zeigt statt des Farbverlaufs ein Raumbild: ein stiller
Raum mit Sitzkissen, Matte und Kerzen vor einer schlichten Wand, hell in der hellen und dunkel
in der dunklen Darstellung. Die Oberflaeche darueber wird ruhiger:

- Die Mini-Uebersicht ueber die ganze Meditation weicht einer feinen Fortschrittslinie mit Perle.
- Die Restzeit steht in Worten da ("noch 12 Minuten") statt als "NOCH 12:34".
- Die Wellenform bleibt, verliert aber ihr technisches Beiwerk: statt senkrechter Jetzt-Linie mit
  Dreieck und pulsierendem Punkt markiert nur noch ein ruhiger Lichtpunkt die Gegenwart.
- Der Pause/Play-Knopf wird ein zurueckgenommener Glas-Knopf auf dem Holzboden.

Das Bild samt allem, was an ihm haengt, heisst **Kulisse** (neuer Glossar-Begriff). Sie ist so
gefasst, dass wir das Bild an einer Stelle tauschen koennen.

## Warum

Der Player wirkt technisch: Messlinie, Dreieck, pulsierender Punkt, zwei Wellenformen und eine
Zeit in Ziffern erinnern an ein Schnittprogramm, nicht an eine Pause. Wer eine Meditation startet,
soll in einem Raum ankommen.

Die Wellenform bleibt bewusst: Sie ersetzt die sprechende Person. Sie zeigt, wann gesprochen wird
und wann Stille ist — wer waehrend einer langen Stille aufs Telefon schaut, sieht, dass die
Meditation weiterlaeuft.

---

## Akzeptanzkriterien

### Kulisse

- [ ] Der Player zeigt waehrend Vorbereitung, Start-Gong, Atempause und Wiedergabe (auch pausiert)
      das Raumbild bildschirmfuellend, auch hinter Statusleiste und unterem Rand. In der hellen
      Darstellung das helle Bild, in der dunklen das dunkle. Nach einem Wechsel der
      Einstellung "Darstellung" zeigt der naechste Player das passende Bild. Der Wechsel waehrend
      einer laufenden Meditation gehoert zu ios-070.
- [ ] Ueber dem Bild liegt ein Schleier in der Hintergrundfarbe der Darstellung, oben am
      staerksten. Lehrer, Titel und Restzeit sind in beiden Darstellungen vor der Wand lesbar.
- [ ] Bildausschnitt im Hochformat: Kerzengruppe links, Kissen und Matte sind vollstaendig
      sichtbar. Die einzelne Kerze rechts ist entweder ganz zu sehen oder ganz ausserhalb, nie
      angeschnitten. Beispiele:
      - 390 × 844 (iPhone 12–15): Ausschnitt nach links verschoben wie im Entwurf, rechte Kerze
        ausserhalb.
      - 375 × 667 (iPhone SE): Gruppe vollstaendig sichtbar, rechte Kerze ausserhalb.
      - Format, in dem das Bild in voller Breite passt: Bild mittig, alles sichtbar.
      - Format, das schmaler ist als die Gruppe: die Gruppe steht mittig.
- [ ] Blendet die untere Tab-Leiste beim Start der Meditation aus, springt oder skaliert das Bild
      nicht.
- [ ] Bekommt die Kulisse ein anderes Bild mit dessen Angaben (wesentlicher Bereich, Bodenkante,
      Schleier), zeigt der Player dieses mit passendem Ausschnitt; Anordnung und Bedienung bleiben
      gleich. Eine Kulisse ohne Bild zeigt den bisherigen Farbverlauf.

### Wiedergabe

- [ ] Von oben nach unten: Schliessen, Lehrer, Titel, Wellenform, Fortschrittslinie mit Perle,
      Restzeit, Pause/Play-Knopf. Die Wellenform steht senkrecht genau in der Mitte zwischen der
      Grundlinie der letzten Titelzeile und der sichtbaren Fortschrittslinie, bei ein- und
      zweizeiligem Titel. Die
      Mini-Uebersicht gibt es nicht mehr.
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
      vom Sperrbildschirm), erlebt dasselbe wie am natuerlichen Ende: End-Gong, falls eingestellt, und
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
- [ ] Die Wellenform zeigt weiterhin Balken und laesst sich ziehen wie bisher (links = vor,
      rechts = zurueck, nie ueber den Wiedergabe-Bereich hinaus). Gespielte Balken links der Mitte
      in Akzentfarbe, kommende rechts gut sichtbar vor dem Bild, Stille als Reihe kleiner Punkte.
- [ ] In der Mitte der Wellenform steht nur ein Lichtpunkt: keine senkrechte Linie, kein Dreieck,
      kein pulsierender Punkt. Dunkle Darstellung: heller warmer Punkt mit weichem Schein. Helle
      Darstellung: dunkles Kupferrot. Der Punkt bewegt sich nicht.
- [ ] Wellenform, Fortschrittslinie und Restzeit liegen vor der Wand, oberhalb der Bodenkante des
      Bildes, der Pause/Play-Knopf auf dem Boden unterhalb der Matte — auf 390 × 844 und
      375 × 667, mit ein- und zweizeiligem Titel.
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
- [ ] VoiceOver: Lehrer, Titel (als Ueberschrift), "Abspielposition" (einstellbar: Wischen nach
      oben/unten springt vor/zurueck wie bisher), "Gesamtfortschritt" (Wert "mm:ss von mm:ss"),
      Restzeit (nur der sichtbare Satz: "noch 15 Minuten", auch pausiert) und Pause/Play sind
      ansagbar. Ein Doppeltipp auf "Gesamtfortschritt" verstellt nichts. Die Zurueck-Geste
      schliesst den Player wie das X. Das Raumbild selbst wird nicht angesagt.
- [ ] Bei groesster Schrift (Dynamic Type) ueberlappen Titel, Fortschrittslinie, Restzeit,
      Wellenform und Knopf einander nicht, auch auf dem kleinsten iPhone. Der Ring der
      Vorbereitung endet ueber der Bodenkante. Titel und Positionsanzeige werden kleiner statt
      abgeschnitten.
- [ ] Mit "Bewegung reduzieren" rueckt die Wellenform schrittweise weiter wie bisher; es gibt keine
      neue Dauerbewegung.
- [ ] Auto-Start beim Oeffnen, Pausieren und Fortsetzen (auch vom Sperrbildschirm), Schliessen
      sowie das Verhalten bei gesperrtem Bildschirm sind unveraendert, bis auf das Ende des
      Wiedergabe-Bereichs (siehe oben).

---

## Manueller Test

Ob Ausschnitt, Schleier und Farben vor dem Bild stimmig aussehen, laesst sich nicht automatisch
belegen — die Rechenregel des Ausschnitts schon, der Eindruck nicht.

1. Player auf einem iPhone mit 390 × 844 oder aehnlich und auf einem iPhone SE oeffnen, jeweils
   in heller und dunkler Darstellung, mit Vorbereitungszeit.
2. Erwartung: Kerzengruppe, Kissen und Matte ganz sichtbar, rechte Kerze nicht angeschnitten;
   Text, Ring, Fortschrittslinie und kommende Balken vor der Wand gut lesbar; Wellenform ueber
   dem Kissen, Knopf auf dem Boden.
3. Meditation zu Ende laufen lassen. Erwartung: weiches Ueberblenden zur Abschlussansicht.
4. Mit VoiceOver durch den Player wischen. Erwartung: Ansagen wie im Kriterium oben.
5. Auf der aeltesten pruefbaren Version (Simulator iOS 17.5, iPhone SE und ein grosses iPhone): Player
   oeffnen und schliessen, Wellenform und Perle ziehen, mitten im Ziehen sperren, gekuerzte Meditation
   bis ans Ende. Erwartung: wie auf der neuesten Version.

---

## Nicht Teil dieses Tickets

- Eine Einstellung, mit der Nutzer die Kulisse waehlen (spaeter: Auswahl aus mitgelieferten
  Kulissen, einschliesslich "kein Bild"). Kein eigenes Bild der Nutzer.
- Abschlussansicht: bleibt auf dem Farbverlauf.
- Timer-Tab und der Player der stillen Meditation.
- Android: eigenes Ticket android-101.
- Bewegung im Bild (flackernde Kerzen, Rauch).
- Das Bild auf dem Sperrbildschirm.
- Darstellung "System": Die Meditation bricht ab (im Simulator: beginnt neu), wenn die App in den Hintergrund geht. Der Fehler
  ist aelter als dieses Ticket, siehe ios-070.

---

## Hinweise

**Bilder.** Quadratisch, 2048 × 2048, dieselbe Szene hell und dunkel, KI-generiert — wir duerfen
sie anpassen und ersetzen. Sie liegen beim Anlegen des Tickets noch unversioniert im Repo-Stamm:
`Gemini_Generated_Image_afeb2b00.jpeg` (dunkel) und `Gemini_Generated_Image_ad8b372e.jpeg` (hell).
Die beiden anderen `Gemini_Generated_Image_*`-Dateien dort sind verworfene Vorstufen und gehoeren
nicht dazu.

**Masse des Bildes** (Anteil der Bildbreite bzw. -hoehe, an beiden Bildern gleich):

| Was | Bereich |
|-----|---------|
| Wesentliche Gruppe: linke Kerzenschale bis rechter Mattenrand | 20,4 % – 65,5 % der Breite |
| Einzelne Kerze rechts | 69,9 % – 77,1 % der Breite |
| Bodenkante (Wand trifft Holzboden) | ca. 64,5 % der Hoehe |
| Kerzenflamme oben bis Unterkante der Matte | ca. 66 % – 82 % der Hoehe |

Die waagerechten Werte sind am Bild gemessen, die senkrechten aus dem Entwurf geschaetzt und beim
Umsetzen nachzumessen.

**Entscheidungen aus der Abstimmung des Entwurfs:**

- Die Wellenform bleibt als Balken. Eine weiche Kurve wurde verworfen: Sie zeigt Stille schlechter.
- Der Ausschnitt wird gerechnet, nicht das Bild neu komponiert: Ein iPhone zeigt vom quadratischen
  Bild nur etwa 46 % der Breite, die Gruppe aus Kissen und Kerzen braucht 45 %. Mittig waeren die
  linken Kerzen abgeschnitten und die rechte halbiert.
- Der Glas-Knopf ist in beiden Darstellungen dunkel: Der Boden ist in beiden Bildern dunkles Holz.
  Die helle Scheibe aus dem hellen Entwurf wirkte zu schwer — bewusste Abweichung vom Entwurfsbild.
- Der Lichtpunkt ist in der hellen Darstellung dunkel, weil ein heller Punkt vor heller Wand
  verschwindet.
- Unter einer Minute zaehlt die Restzeit in Sekunden, darueber in ganzen, abgerundeten Minuten.
  So steht "noch 1 Minute" eine volle Minute lang da und nicht nur einen Augenblick.

**Anordnung nach Ansicht am Geraet.** Der Entwurf hatte Linie und Restzeit unter dem Titel. Sie
stehen jetzt knapp ueber der Bodenkante, die Wellenform genau mittig zwischen Titel und Linie
(Wunsch nach der ersten Ansicht am Geraet).

**Schleier und Farben.** Massgeblich sind die Werte im Code (`PlayerBackdrop.room`, `ThemeColors`).
Sie sind kraeftiger als im Entwurf, weil kleine Schrift und Linien vor der Wand sonst zu wenig
Kontrast haben.

**Entwurf.** Vier Bilder (Wiedergabe und Vorbereitung, je hell und dunkel) im Rahmen 390 × 844;
alle Masse und Farben daraus stehen im Plan.

**Folgen ausserhalb der App.** Der Store-Screenshot des Players und das Player-Bild der Website
aendern sich mit dem naechsten Release.

**Aeltere iOS-Versionen.** Die App hat Nutzer auf iOS 16, das wir nicht pruefen koennen. Die aelteste
pruefbare Version ist iOS 17.5 im Simulator.

- Von Hand geprueft auf iPhone SE (3. Gen.) und iPhone 15 Pro Max: Player oeffnen und schliessen (auch per
  Tipp in die Ecke des X), Tab-Leiste verschwindet und kommt wieder, Wellenform ziehen und wischen, Perle
  ziehen und weit daneben loslassen, Tipp auf die Linie, mitten im Ziehen sperren, pausieren und pausiert
  ziehen, Vorbereitung und Wiedergabe mit groesster Schrift.
- Nur auf dem iPhone SE: gekuerzte Meditation per Sprung und per Ziehen bis ans Ende, mit End-Gong laut Log.
- Alle Unit-Tests laufen auch dort.
- Nicht geprueft auf 17.5: langer Titel, Meditation ueber eine Stunde, Pause in der dunklen Darstellung,
  UI-Tests; dazu Ton, Sperrbildschirm-Bedienung und VoiceOver auf einem echten Geraet.

Losgelassen oder abgebrochen erkennt der Player deshalb unabhaengig von der
Reihenfolge, in der das System beides meldet.

**Stand des Codes.** Die Arbeit setzt auf `main` mit ios-067 auf; fachlich haengt sie nicht davon ab.

---

- Geraetetest am 2026-12-27 (aktuelles iPhone, zusammen mit ios-070): in Ordnung. iOS 16 bleibt
  ungeprueft, dort laesst sich weder am Geraet noch im Simulator testen.

<!--
Das Ticket beschreibt das Problem, der Umsetzer waehlt die Loesung.
Fachbegriffe aus dev-docs/reference/glossary.md.
Dateien, Code und Vorgehen findet /plan-ticket kurz vor der Umsetzung.
-->
