---
id: shared-151
title: "Mitgelieferte Meditation in der Bibliothek"
status:
  ios: in-progress
  android: todo
phase: 3-Feature
priority: mittel
depends_on: []
---

# Ticket shared-151: Mitgelieferte Meditation in der Bibliothek

**Plan (iOS)**: `dev-docs/tickets/plans/shared-151-ios.md`

## Was

Die App bringt eine Atem-Meditation von UCLA Mindful mit. Sie liegt beim ersten Start in der Bibliothek und verhält sich wie jede andere Meditation.

## Warum

Neue Nutzer sehen heute eine leere Bibliothek und schließen daraus: „Hier geht nichts, ich habe keine eigenen Meditationen." Eine Aufnahme, die sofort spielt, widerlegt das in der ersten Sekunde.

---

## Akzeptanzkriterien

- [ ] Nach einer Neuinstallation liegt genau eine Meditation in der Bibliothek, mit dem Lehrer „UCLA Mindful".
- [ ] Bei deutscher Gerätesprache ist es die deutsche Aufnahme mit dem Titel „Atem-Meditation", sonst die englische mit dem Titel „Breathing Meditation".
- [ ] Sie spielt ohne Internetverbindung.
- [ ] Sie trägt kein Etikett und keine andere Kennzeichnung in der Liste.
- [ ] Sie lässt sich bearbeiten und löschen wie jede andere Meditation.
- [ ] Einmal gelöscht, kommt sie nicht wieder: nicht nach einem Neustart und nicht nach einem Update.
- [ ] Wer die App aktualisiert und noch keine Meditation in der Bibliothek hat, bekommt sie einmalig.
- [ ] Wer die App aktualisiert und schon Meditationen hat, findet keine neue in seiner Liste.
- [ ] Ein späterer Wechsel der Gerätesprache tauscht die Aufnahme nicht aus.
- [ ] Die Einstellungen nennen sie bei den Nachweisen für die Klänge: Titel, „UCLA Mindful", „© The Regents of the University of California", die Lizenz „CC BY-NC-ND 4.0" und ein Link zum Lizenztext.
- [ ] Gongs, Vorbereitungszeit und Sperrbildschirm-Anzeige gelten für sie wie für jede andere Meditation.

---

## Manueller Test

Wiedergabe bei gesperrtem Bildschirm zeigt nur das Gerät.

1. App frisch installieren, bei der mitgelieferten Meditation im Bearbeiten-Blatt beide Gongs einschalten, sie starten, Gerät sperren.
2. Erwartung: Start-Gong, Aufnahme und End-Gong spielen; der Sperrbildschirm zeigt Titel und „UCLA Mindful".

---

## Nicht Teil dieses Tickets

- Einleitungstext und Wege zum Hinzufügen in der Bibliothek (shared-152)
- Weitere mitgelieferte Aufnahmen

---

## Hinweise

- Fremde Aufnahmen dürfen nur mit freier Lizenz in der App liegen. Alle anderen Quellen bleiben Verweise auf die Seiten der Lehrenden.
- Lizenz der Aufnahmen: CC BY-NC-ND 4.0. Daraus folgt: Namensnennung mit Lizenzlink, und die Datei bleibt unverändert (kein Schnitt, kein Umkodieren).
- Das Repository steht unter Apache 2.0. Die Aufnahmen brauchen deshalb einen eigenen Lizenzhinweis neben den Dateien.
- Deutsche Aufnahme: „Breathing Meditation" auf https://www.uclahealth.org/uclamindful/guided-meditations, Datei https://d1cy5zxxhbcbkk.cloudfront.net/guided-meditations/German-Breath.mp3. Übersetzung laut Seite: Cindy Hurley Leister.
- Englische Aufnahme: die „Breathing Meditation" auf https://www.uclahealth.org/uclamindful/free-guided-meditations.
- Die Dauer der deutschen Aufnahme nennt UCLA nicht; sie ergibt sich aus der Datei.
- Entscheidung gegen ein Etikett „Beispiel": Es wirkte mehrdeutig (Demo? löschbar?) und in einer gefüllten Bibliothek wie ein Fremdkörper.
- Entwürfe: https://claude.ai/artifact/K5AAm1ZvPtyATDhWBzTPMe (dritte Reihe, „1 · Bibliothek zum Loslegen").
