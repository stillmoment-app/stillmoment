---
id: shared-150
title: "Hilfe-Texte in einfacher Sprache"
status:
  ios: todo
  android: todo
phase: 4-Polish
priority: mittel
depends_on: []
---

# Ticket shared-150: Hilfe-Texte in einfacher Sprache

## Was

Die Anleitungen zum Hinzufügen einer Meditation und die Beschreibungen der empfohlenen Quellen in „Wo finde ich Meditationen?" sprechen Laien an: ohne Fachkürzel, ohne „importieren", ohne „Browser".

## Warum

Die Anleitung ist der Moment, in dem neue Nutzer am ehesten aufgeben: Sie wollen eine Meditation hören und lesen „So importierst du aus dem Browser". Die Quellenbeschreibungen nennen Kürzel wie „MSC" oder „MCP", die Einsteigern nichts sagen. Die Zielgruppe ist nicht technisch.

---

## Akzeptanzkriterien

- [ ] Die Anleitung für Webseiten lautet auf Deutsch:
  - Titel: „So holst du eine Meditation von einer Webseite"
  - Einleitung: „Du musst nichts herunterladen. Du schickst die Aufnahme direkt von der Webseite an Still Moment."
  - Schritt 1 „Aufnahme gedrückt halten": „Halte den Finger auf dem Link zur Aufnahme, bis ein Menü erscheint. Tippe auf „Teilen…"."
  - Schritt 2 „Still Moment wählen": „Tippe auf Still Moment und dann auf „Fertig"."
  - Schritt 3 „Zurück zu Still Moment": „Öffne Still Moment. Die Meditation wird hinzugefügt. Titel und Namen kannst du anpassen, wenn du willst."
- [ ] Die Anleitung für Podcasts lautet auf Deutsch:
  - Titel: „So holst du eine Meditation aus einem Podcast"
  - Einleitung: „Viele Lehrende veröffentlichen ihre Meditationen als Podcast. Eine einzelne Folge kannst du in deine Sammlung holen."
  - Schritt 1 „Folge suchen": „Öffne die App „Podcasts" und suche die Folge, die du hören möchtest."
  - Schritt 2 „Folge teilen": „Öffne die Folge und tippe auf das Teilen-Symbol. Tippe auf Still Moment und dann auf „Fertig"."
  - Schritt 3 „Zurück zu Still Moment": „Öffne Still Moment. Die Folge wird hinzugefügt. Titel und Namen kannst du anpassen, wenn du willst."
- [ ] Die Anleitung für Dateien heißt „So holst du eine Meditation aus deinen Dateien" und endet mit „Die Meditation wird hinzugefügt. Titel und Namen kannst du anpassen, wenn du willst."
- [ ] Die deutschen Quellenbeschreibungen lauten:
  - Kirsten Tofahrn: „Kurze Übungen für den Einstieg und für den Alltag. Auch aus dem MBSR-Kurs."
  - Christine Brähler: „Meditationen für mehr Freundlichkeit mit dir selbst."
  - Jörg Mangold: „Achtsamkeit und Selbstmitgefühl, von kurz bis lang. Auch aus dem MBSR-Kurs."
  - Melissa Gein: „Großes Archiv mit kurzen und langen Übungen, auch zur Entspannung."
- [ ] In keinem sichtbaren Text und keinem Vorlese-Text der Bibliothek und ihrer Hilfe steht noch „importieren" oder „Import"; es heißt „hinzufügen". Beispiel: Der „+"-Knopf wird als „Meditation hinzufügen" vorgelesen.
- [ ] Die englischen Fassungen der drei Anleitungen folgen demselben Muster: kein „import", kein „browser", dieselben drei Schritte.
- [ ] Schritt 3 jeder Anleitung beschreibt, was nach dem Teilen in Still Moment tatsächlich erscheint.
- [ ] Teilen aus dem Browser, Teilen aus Apple Podcasts und das Hinzufügen aus Dateien funktionieren unverändert.

---

## Manueller Test

Ob die Schritte zu den echten Seiten passen, zeigt nur das Gerät.

1. Auf dem iPhone „Wo finde ich Meditationen?" öffnen und Melissa Gein wählen.
2. Den drei Schritten der Podcast-Anleitung wörtlich folgen.
3. Dasselbe mit Kirsten Tofahrn und der Anleitung für Webseiten.
4. Erwartung: Jeder Schritt lässt sich so ausführen, wie er dasteht, und die Meditation liegt am Ende in der Bibliothek.

---

## Nicht Teil dieses Tickets

- Neuer Aufbau des Einstiegs in die Bibliothek (shared-152)
- Die englischen Quellenbeschreibungen

---

## Hinweise

- In Texten für Nutzer heißt die Bibliothek „Sammlung". Der Fachbegriff im Glossar bleibt Bibliothek.
- „MBSR" bleibt an zwei Stellen stehen: Kursteilnehmende erkennen das Wort wieder. Alle anderen Kürzel entfallen.
- Die Beschreibungen sind Aussagen über die Angebote Dritter und mit dem Produktverantwortlichen abgestimmt.
- Entwürfe: https://claude.ai/artifact/K5AAm1ZvPtyATDhWBzTPMe (dritte Reihe, „Empfehlungen" und „Vor dem Absprung").
- Android folgt später; dort gibt es die App „Podcasts" nicht.
