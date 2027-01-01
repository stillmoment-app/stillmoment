---
id: shared-152
title: "Einstieg in die Bibliothek für neue Nutzer"
status:
  ios: in-progress
  android: todo
phase: 3-Feature
priority: mittel
depends_on: [shared-150, shared-151]
---

# Ticket shared-152: Einstieg in die Bibliothek für neue Nutzer

**Plan (iOS)**: `dev-docs/tickets/plans/shared-152-ios.md`

## Was

Die Bibliothek zeigt neuen Nutzern in einem Satz, was die App ist, und zwei Wege, wie die Sammlung wächst: „Ich suche Meditationen" und „Ich habe schon Aufnahmen". Die Hilfe „Wo finde ich Meditationen?" geht in diesen Wegen auf.

## Warum

Heute zeigt die leere Bibliothek viel Text und einen Hilfe-Link, den man leicht übersieht. Der Eindruck ist: „Hier ist nichts zu tun." Wer keine eigenen Aufnahmen hat, zieht weiter, ohne zu erfahren, dass es gute frei verfügbare Meditationen gibt und wie sie in die App kommen.

---

## Akzeptanzkriterien

### Drei Zustände der Bibliothek

- [ ] Enthält die Bibliothek nur die mitgelieferte Meditation, steht über ihr: „Deine private Sammlung mit Meditationen von Lehrenden, die dir gefallen. Ohne Abo, ohne Konto. Eine erste ist schon da."
- [ ] In diesem Zustand steht unter der Meditation der Abschnitt „So wächst deine Sammlung" mit drei Zeilen:
  - „Ich suche Meditationen" · „Empfehlungen für den Anfang"
  - „Ich habe schon Aufnahmen" · „Auf dem Gerät, von einer Webseite, aus einem Podcast"
  - „Still meditieren" · „Timer mit Gong, ganz ohne Aufnahme" (wechselt zum Timer)
- [ ] Ist die Bibliothek leer, zeigt sie „So wächst deine Sammlung" mit den ersten beiden Zeilen.
- [ ] In jedem anderen Zustand zeigt die Bibliothek die gewohnte Liste ohne Einleitungssatz und ohne die Zeilen.
- [ ] Der Zustand richtet sich allein nach dem Inhalt der Bibliothek: Wer alles bis auf die mitgelieferte Meditation löscht, sieht Satz und Zeilen wieder.

### Ich suche Meditationen

- [ ] Die Zeile öffnet „Empfehlungen" mit der Einleitung: „Gute Meditationen gibt es frei verfügbar auf Webseiten und in Podcasts. Ein paar Empfehlungen findest du unten. Tippe auf eine, dann zeigen wir dir kurz, wie es geht."
- [ ] Die deutschen Empfehlungen stehen in dieser Reihenfolge: Melissa Gein, Kirsten Tofahrn, Christine Brähler, Jörg Mangold, UCLA Mindful. Melissa Gein trägt das Etikett „Guter Anfang".
- [ ] UCLA Mindful steht neu auch in der deutschen Liste: Angebot „UCLA Health", Beschreibung „Atem, Body-Scan, liebevolle Güte. Englische Seite — die deutschen Aufnahmen stehen unter „German".", Adresse https://www.uclahealth.org/uclamindful/guided-meditations. In der englischen Liste bleibt der bestehende Eintrag.
- [ ] „Auch auf Englisch" bleibt wie heute zugeklappt erreichbar.
- [ ] Ein Tipp auf eine Empfehlung zeigt die passende Anleitung (Webseite oder Podcast), darunter einen Knopf „Webseite öffnen" bzw. „Podcast öffnen" und die Adresse der Quelle. Der Knopf öffnet die Quelle außerhalb der App.

### Ich habe schon Aufnahmen

- [ ] Die Zeile öffnet „Aufnahmen hinzufügen" mit der Frage „Wo liegt deine Aufnahme?" und drei Zeilen:
  - „Aus deinen Dateien" · „Aufnahmen, die schon auf dem Gerät liegen"
  - „Von einer Webseite" · „Zum Beispiel von der Seite deines Kurses"
  - „Aus einem Podcast" · „Eine einzelne Folge hinzufügen"
- [ ] „Von einer Webseite" und „Aus einem Podcast" zeigen dieselbe Anleitung wie bei den Empfehlungen, ohne Knopf und ohne Adresse.
- [ ] Die Podcast-Anleitung nennt in beiden Fällen den Hinweis: „Du kannst nur einzelne Folgen hinzufügen, keine ganzen Podcasts."
- [ ] „Aus deinen Dateien" zeigt die Anleitung für Dateien mit dem Knopf „Dateien öffnen", der die Dateiauswahl öffnet:
  - Einleitung: „Die Aufnahme liegt schon auf deinem iPhone? Dann wählst du sie direkt aus."
  - Schritt 1 „Dateien öffnen": „Tippe unten auf „Dateien öffnen"."
  - Schritt 2 „Aufnahme wählen": „Suche die Aufnahme, zum Beispiel im Ordner „Downloads", und tippe sie an."
  - Schritt 3 „Fertig": „Die Meditation wird hinzugefügt. Titel und Namen kannst du anpassen, wenn du willst."
- [ ] Der „+"-Knopf der Bibliothek öffnet in jedem Zustand „Aufnahmen hinzufügen".

### Hilfe in der gefüllten Bibliothek

- [ ] Neben dem „+" steht ein Hilfe-Knopf. Er öffnet die Seite „Hilfe".
- [ ] „Hilfe" zeigt „So wächst deine Sammlung" mit den Zeilen „Ich suche Meditationen" und „Ich habe schon Aufnahmen", die dasselbe öffnen wie in der leeren Bibliothek.
- [ ] Darunter steht der Abschnitt „In deiner Sammlung" mit zwei Hinweisen:
  - „So bearbeitest du eine Meditation" · „Nach links wischen, dann „Bearbeiten""
  - „So löschst du eine Meditation" · „Nach links wischen, dann „Löschen""

### Ankunft einer neuen Meditation

- [ ] Eine neu hinzugefügte Meditation ist in der Liste kurz hervorgehoben, egal auf welchem Weg sie kam.

### Erhalt

- [ ] Teilen aus dem Browser und aus Apple Podcasts an Still Moment fügt weiterhin eine Meditation hinzu.
- [ ] Suche, Suchverlauf und Filter der Bibliothek verhalten sich unverändert.
- [ ] Alle neuen Zeilen und Knöpfe werden mit ihrem sichtbaren Text vorgelesen.

---

## Nicht Teil dieses Tickets

- Ein Begrüßungsbildschirm vor der Bibliothek
- Aufnahmen aus einer Mail oder Nachricht als eigener Weg
- Abspielen oder Laden von Aufnahmen der empfohlenen Quellen innerhalb der App
- Android

---

## Hinweise

- Die Abmachung mit den Lehrenden: Die App schickt Leute auf deren Seiten, dort holen sie sich die Aufnahme. Deshalb führt jede Empfehlung nach außen.
- Kein gespeichertes „schon gesehen": Der Zustand der Bibliothek entscheidet, was sie zeigt. Ein Begrüßungsbildschirm wurde verworfen, weil er vor dem ersten Ton eine Hürde aufbaut.
- Ein Text je Anleitung: Die Fassungen mit und ohne Knopf unterscheiden sich nur durch Knopf und Adresse. Die Texte kommen aus shared-150.
- Die Anleitung für Dateien beginnt heute mit dem Knopf „Meditation hinzufügen" oder dem „+". Das stimmt nicht mehr, sobald das „+" die drei Wege öffnet; daher der neue Schritt 1.
- „Still meditieren" fehlt in der leeren Bibliothek bewusst: Wer dort landet, hat die mitgelieferte Meditation selbst gelöscht und kennt den Timer.
- Eine Quelle kann in der deutschen und in der englischen Liste stehen (UCLA Mindful). Beide Einträge müssen für sich unterscheidbar bleiben, auch für Vorlese- und Testkennungen.
- Welche Anleitung zu einer Quelle gehört (Webseite oder Podcast), muss je Quelle feststehen.
- In Texten für Nutzer heißt die Bibliothek „Sammlung". Der Fachbegriff im Glossar bleibt Bibliothek.
- Wie lange die Hervorhebung sichtbar bleibt, entscheidet die Umsetzung; sie soll ruhig wirken.
- Für englische Geräte gibt es noch kein Etikett „Guter Anfang"; die englischen Texte dieses Tickets folgen den deutschen sinngemäß.
- Entwürfe aller Bildschirme: https://claude.ai/artifact/K5AAm1ZvPtyATDhWBzTPMe (dritte Reihe „Überarbeitung: Einstieg ohne Hürde").
