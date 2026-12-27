---
id: ios-069
title: "Raumbild als Cover auf dem Sperrbildschirm"
status: in-progress
phase: 4-Polish
priority: niedrig
depends_on: [ios-068]
---

# Ticket ios-069: Raumbild als Cover auf dem Sperrbildschirm

**Plan**: `dev-docs/tickets/plans/ios-069.md`

## Was

Laeuft eine gefuehrte Meditation, zeigt der Sperrbildschirm neben Titel und Lehrer als Cover einen
Ausschnitt des Raumbilds aus dem Player statt des bisherigen festen App-Covers. Tippt man das
Cover an, fuellt es den Sperrbildschirm (das macht iOS von sich aus).

Das Cover ist nicht das ganze Raumbild, sondern ein engerer Ausschnitt daraus: Im Normalzustand
ist es nur daumennagelgross, und der ganze Raum waere darin nicht mehr zu erkennen.

## Warum

Der Standard-Anwendungsfall ist: Meditation starten, Telefon weglegen, der Bildschirm sperrt sich.
Wer das Telefon zwischendurch oder am Ende in die Hand nimmt, sieht den Sperrbildschirm, nicht den
Player. Mit ios-068 kommt man im Player in einem Raum an — auf dem Sperrbildschirm steht bisher
ein Bild, das mit diesem Raum nichts zu tun hat. Dort soll dieselbe Stimmung herrschen.

---

## Akzeptanzkriterien

- [ ] Waehrend einer gefuehrten Meditation zeigt der Sperrbildschirm als Cover einen Ausschnitt
      des Raumbilds der Kulisse — ab Beginn der Wiedergabe und pausiert dasselbe Bild.
- [ ] Der Ausschnitt ist quadratisch und zeigt Sitzkissen und Kerzengruppe vollstaendig; beides
      ist auch im kleinen Cover neben dem Titel als Kissen und Kerzen erkennbar. Im Bild steht
      kein Text und kein Logo.
- [ ] Hell und dunkel: Das Cover entspricht der Darstellung, in der die App beim Start der
      Meditation erscheint — helle Darstellung helles Raumbild, dunkle Darstellung dunkles
      Raumbild. Das gilt fuer die Einstellung "Darstellung" ebenso wie fuer die Vorgabe des
      Geraets.
- [ ] Im Vollbild (Cover auf dem Sperrbildschirm angetippt) ist das Bild scharf, nicht sichtbar
      verpixelt.
- [ ] Bekommt die Kulisse ein anderes Bild, zeigt der Sperrbildschirm einen Ausschnitt dieses
      Bildes um dessen wesentlichen Bereich. Eine Kulisse ohne Bild zeigt das bisherige Cover.
- [ ] Dasselbe Cover erscheint ueberall, wo iOS die laufende Wiedergabe zeigt (Kontrollzentrum,
      Dynamic Island, CarPlay).
- [ ] Titel, Lehrer, Dauer und Position auf dem Sperrbildschirm sowie Pause, Fortsetzen und
      Springen von dort funktionieren unveraendert.
- [ ] Der Sperrbildschirm waehrend einer stillen Meditation (Timer) ist unveraendert.

---

## Manueller Test

Der Sperrbildschirm laesst sich nicht automatisch pruefen: Welches Cover die App dem System
uebergibt, belegt ein Test, wie es dort aussieht nur das Geraet.

1. Gefuehrte Meditation in heller Darstellung starten, Geraet sperren, Bildschirm antippen.
2. Erwartung: kleines Cover mit erkennbarem Kissen und Kerzen in der hellen Fassung; Titel und
   Lehrer daneben.
3. Cover antippen. Erwartung: Bild fuellt den Sperrbildschirm, scharf, stimmig mit dem Player.
4. Vom Sperrbildschirm pausieren und fortsetzen. Erwartung: funktioniert, Cover bleibt.
5. Das Ganze in dunkler Darstellung wiederholen. Erwartung: dunkle Fassung.
6. Kontrollzentrum oeffnen. Erwartung: dasselbe Cover.
7. Mit Vorbereitungszeit starten und sofort sperren. Festhalten, was der Sperrbildschirm waehrend
   der Vorbereitung zeigt. Erwartung: Nach der Vorbereitung erscheint das Cover mit dem Raumbild.
8. Cover im Vollbild: auf den rechten Bildrand achten. Erwartung: kein angeschnittener Schein der
   einzelnen Kerze. Dazu den Player auf einem aelteren Geraet oeffnen. Erwartung: kein Ruckeln.

---

## Nicht Teil dieses Tickets

- Eine eigene gestaltete Anzeige auf dem Sperrbildschirm (Live Activity) — sie stuende doppelt
  neben der Wiedergabe-Anzeige des Systems.
- Ring, Wellenform, Fortschrittslinie oder Restzeit in Worten auf dem Sperrbildschirm: Das Layout
  dort bestimmt iOS, die App liefert nur Titel, Lehrer, Zeiten und Cover.
- Bewegtes Cover (ab iOS 26 moeglich).
- Ein eigenes Cover je Meditation oder ein Cover, das Nutzer waehlen.
- Android: Dort entspricht dem das Bild in der Medien-Benachrichtigung; eigenes Ticket, sobald
  android-101 (Player mit Raumbild) umgesetzt ist.

---

## Hinweise

**Bilder.** Das Raumbild liegt quadratisch in 2048 × 2048 vor, hell und dunkel (siehe ios-068).
Die wesentliche Gruppe (Kerzenschale links bis rechter Mattenrand) nimmt 20,4 % – 65,5 % der
Breite ein, senkrecht reicht sie von etwa 66 % bis 82 % der Hoehe. Das bisherige Cover ist 900 px
breit.

**Entscheidungen:**

- Ausschnitt statt ganzes Bild: Das Cover ist im Normalzustand daumennagelgross; der ganze Raum
  mit viel leerer Wand wird darin unkenntlich.
- Das Cover wechselt nicht von selbst zwischen hell und dunkel — iOS kennt fuer das Cover nur ein
  Bild. Deshalb zaehlt die Darstellung beim Start der Meditation. Wechselt die Darstellung
  waehrend einer laufenden Meditation, muss das Cover nicht folgen: Das Geraet liegt dann
  gesperrt da.
- Kein Cover waehrend Vorbereitungszeit, Start-Gong und Atempause: Dort zeigt die App keine
  Wiedergabe-Anzeige. Eine Anzeige braechte eine Play-Taste auf den Sperrbildschirm, die die
  Meditation vorzeitig starten koennte. Das Cover erscheint mit Beginn der Wiedergabe.
- Das Cover haengt an der Kulisse, nicht an einem zweiten, getrennt gepflegten Bild: Wird das
  Raumbild getauscht, soll der Sperrbildschirm nicht das alte zeigen.

**Rahmenbedingung.** Das Vollbild-Cover gibt es seit iOS 16; ob es erscheint, entscheidet der
Nutzer durch Antippen. Den farbigen Hintergrund um das Cover leitet iOS selbst aus dem Bild ab.

---

<!--
Das Ticket beschreibt das Problem, der Umsetzer waehlt die Loesung.
Fachbegriffe aus dev-docs/reference/glossary.md.
Dateien, Code und Vorgehen findet /plan-ticket kurz vor der Umsetzung.
-->
