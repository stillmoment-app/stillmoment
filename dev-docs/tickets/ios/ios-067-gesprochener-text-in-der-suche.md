---
id: ios-067
title: "Gesprochener Text in der Bibliothekssuche"
status: in-progress
phase: 3-Feature
priority: mittel
depends_on: []
---

# Ticket ios-067: Gesprochener Text in der Bibliothekssuche

## Was

Die Suche in der Bibliothek findet eine Meditation auch ueber das, was in ihr gesprochen wird
("die mit dem Felsen am Meer"), nicht nur ueber Titel und Lehrer. Die App erkennt den
gesprochenen Text dazu einmal pro Meditation auf dem Geraet und merkt ihn sich.

Das ist eine Verbesserung nur dort, wo das Geraet sie kann (iOS 26+, unterstuetzte Hardware).
Ueberall sonst verhaelt sich die Suche exakt wie bisher.

## Warum

Die Bibliothek ist das Kernfeature. Mit wachsender Sammlung reichen Titel und Lehrer nicht mehr,
um eine Meditation wiederzufinden, an deren Inhalt man sich erinnert. Ein Versuch auf dem Geraet
hat gezeigt: 39 Minuten Audio sind in 47 Sekunden erkannt, die tragenden Woerter stimmen.

**Leitsatz:** Die Suche wird besser, wo das Geraet es kann, und ist nirgends schlechter als heute.
Kein Schalter, kein Fortschritt, kein Hinweis auf fehlende Unterstuetzung.

---

## Akzeptanzkriterien

### Suche

- [ ] Ein Suchbegriff, der nur im gesprochenen Text einer Meditation vorkommt, findet diese Meditation
- [ ] Treffer im gesprochenen Text stehen immer unter allen Treffern in Titel und Lehrer; innerhalb des gesprochenen Texts steht ein Treffer am Wortanfang vor einem Treffer mitten im Wort
- [ ] Bei mehreren Suchbegriffen muessen weiterhin alle zutreffen; jeder darf in Titel, Lehrer oder gesprochenem Text stehen
- [ ] Braucht ein Treffer den gesprochenen Text, zeigt die Zeile darunter wenige Woerter um die erste Fundstelle, mit hervorgehobenem Suchbegriff
- [ ] Trifft die Suche schon ueber Titel oder Lehrer zu, erscheint kein Textausschnitt
- [ ] Gross-/Kleinschreibung und Diakritika spielen auch im gesprochenen Text keine Rolle
- [ ] VoiceOver liest den Ausschnitt mit einem erklaerenden Vorsatz vor (DE + EN)
- [ ] Die Suche bleibt bei 300 Meditationen mit je 50 KB Text fluessig

### Erkennung

- [ ] Nach dem Import wird die neue Meditation ohne Zutun erkannt und ist danach ueber ihren gesprochenen Text auffindbar
- [ ] Meditationen, die schon vor dem Update in der Bibliothek waren, werden nach und nach nachgeholt, immer nur eine zur Zeit
- [ ] Das Nachholen beginnt auch, wenn die App im Timer oder in den Einstellungen startet und die Bibliothek nie geoeffnet wird
- [ ] Die Sprache wird ohne Zutun gewaehlt: Deutsch und Englisch werden angetestet, die sicherer erkannte Sprache gewinnt; kann das Geraet nur eine der beiden, wird diese genommen
- [ ] Erkannt wird im Vordergrund, egal ob etwas spielt, und waehrend eines Timers oder einer gefuehrten Meditation auch bei gesperrtem Bildschirm; geht die App ohne laufende Meditation in den Hintergrund, bricht die laufende Erkennung ab und wird spaeter neu begonnen. Kontrollzentrum oder ein Hinweis des Systems brechen nichts ab
- [ ] Im Stromsparmodus und bei warmem Geraet wird nicht erkannt
- [ ] Ein Abbruch oder ein fehlendes Sprachmodell zaehlt nicht als Fehlversuch
- [ ] Nach drei Fehlversuchen gibt die App fuer diese Meditation still auf
- [ ] Eine Meditation ohne auffindbare Audiodatei wird uebersprungen

### Rueckfall und Bestand

- [ ] Auf Geraeten oder iOS-Versionen ohne Unterstuetzung ist die Suche unveraendert, nichts weist auf das Feature hin
- [ ] Ein einmal erkannter Text bleibt nach einem Neustart der App durchsuchbar
- [ ] Ein einmal erkannter Text bleibt durchsuchbar, auch wenn die Erkennung spaeter nicht mehr verfuegbar ist
- [ ] Wird eine Meditation geloescht, ist auch ihr gespeicherter Text weg
- [ ] Eine leere oder nicht ladbare Bibliothek loescht keine gespeicherten Texte

---

## Manueller Test

Die echte Spracherkennung laeuft nicht im Simulator und nicht in CI. Geprueft wird am Geraet
(iOS 26+) ueber den Debug-Bildschirm **Einstellungen → Debug → Transkripte**.

1. Deutsche Meditation importieren, App offen lassen. Erwartung: nach etwa einer Minute pro Stunde Audio steht sie im Debug-Bildschirm als fertig, Sprache Deutsch, Text plausibel.
2. Englische Meditation importieren. Erwartung: Sprache Englisch.
3. Meditation mit Hintergrundmusik importieren. Erwartung: Text plausibel, richtige Sprache.
4. In der Bibliothek nach einem Wort suchen, das nur gesprochen vorkommt. Erwartung: Treffer mit Ausschnitt.
5. Mehrere unerkannte Meditationen in der Bibliothek, eine lange gefuehrte Meditation starten und den Bildschirm sperren. Erwartung: Ton ohne hoerbare Aussetzer; danach stehen im Debug-Bildschirm weitere Meditationen als fertig.
6. Mehrere unerkannte Meditationen in der Bibliothek, eine stille Timer-Meditation mit Intervall-Gongs starten und den Bildschirm sperren. Erwartung: Start-, Intervall- und End-Gong klingen puenktlich; danach stehen im Debug-Bildschirm weitere Meditationen als fertig.
7. Waehrend eine lange Erkennung laeuft, die App ohne laufende Meditation verlassen. Erwartung: Erkennung bricht ab und laeuft nach der Rueckkehr in die App neu an.
8. Waehrend eine lange Erkennung laeuft, Kontrollzentrum oeffnen und wieder schliessen. Erwartung: die Erkennung laeuft weiter und beginnt nicht von vorn.
9. Waehrend eine lange Erkennung laeuft, eine gefuehrte Meditation pausieren, den Bildschirm sperren, einige Minuten warten und zurueckkehren. Erwartung: der Debug-Bildschirm zeigt fuer die Meditation, die gerade erkannt wurde, keinen neuen Fehlversuch. Zeigt er einen, ist das ein Fehler, der gemeldet wird.
10. Stromsparmodus einschalten, Meditation importieren. Erwartung: bleibt offen, bis der Modus aus ist.
11. App mit grosser bestehender Bibliothek einige Minuten in der Bibliothek offen lassen. Erwartung: Meditationen werden nacheinander fertig, Geraet wird nicht auffaellig warm.
12. VoiceOver einschalten, nach einem nur gesprochenen Wort suchen und den Treffer ansteuern. Erwartung: VoiceOver liest den Ausschnitt mit seinem erklaerenden Vorsatz vor (DE und EN pruefen).
13. Meditation importieren, in der erst nach mehr als drei Minuten Musik gesprochen wird (am besten in der Sprache, die nicht die Sprache der App ist). Erwartung: richtige Sprache, Text plausibel.
14. Mit unerkannten Meditationen in der Bibliothek in den Timer-Tab wechseln, die App beenden und neu starten (sie startet im Timer), die Bibliothek nicht oeffnen. Eine Timer-Meditation starten und den Bildschirm sperren. Erwartung: danach stehen im Debug-Bildschirm weitere Meditationen als fertig; im Log steht beim Start „Transcription read the library" mit der Zahl der Meditationen, nicht „library=0".

Der Schutz bei warmem Geraet laesst sich nicht von Hand ausloesen; er ist nur ueber die Tests zu `DeviceConditions` belegt.

Bekannte Grenze: Wartet eine alte Bibliothek noch auf ihre Umstellung auf lokale Dateien, beginnt das Nachholen erst, nachdem die Bibliothek einmal geoeffnet wurde — die Umstellung zeigt der Bibliothek-Tab an (siehe ADR-005).

---

## Nicht Teil dieses Tickets

- Sprung zur Fundstelle in der Wiedergabe
- Ansicht zum Lesen des ganzen Texts
- Android
- Einstellungen fuer das Feature

---

## Hinweise

- Bewusste Abweichung von "beide Plattformen identisch": als ADR festhalten.
- Plan mit Modulzuschnitt und Reihenfolge: `dev-docs/tickets/plans/ios-067.md`.
- Der erkannte Text ist abgeleitet, aber auf aelteren Geraeten nicht neu erzeugbar: deshalb im Backup, getrennt von den Bibliotheksdaten.
- Die Erkennung laedt das Sprachmodell bei Bedarf still ueber das System von Apple; Audio verlaesst das Geraet nie.
