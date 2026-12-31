# iOS Gerätetest

**Typ**: Kurzer manueller Test auf echtem iPhone, ca. 5 Minuten
**Wann**: Vor `make release`, **nur wenn** seit dem letzten Release Code für Audio, Sperrbildschirm,
Timer-Ablauf oder Hintergrund-Verhalten geändert wurde (siehe `RELEASE_GUIDE.md` → „Gerätetest“)
**Gegenstück**: `TEST_PLAN_ANDROID.md`

Alles andere decken die automatischen Tests ab (Unit- und UI-Tests in `make test`). Geprüft wird hier nur,
was im Simulator nicht geht: hörbares Audio und Vibration bei gesperrtem Bildschirm.
Begriffe nach `dev-docs/reference/glossary.md`.

## Voraussetzungen

- Echtes iPhone, Stummschalter aus, Lautstärke mittel
- Neue Version installiert (aus Xcode aufs Gerät oder als TestFlight-Build)
- Eine Meditation in der Bibliothek

## 1. Timer bei gesperrtem Bildschirm

Dauer 2 Min, Vorbereitung 10 s, Intervall-Gongs jede Minute, ein Hintergrundklang.
Start drücken, **sofort** sperren, Telefon weglegen.

- [ ] Nach 10 s Start-Gong, danach Hintergrundklang
- [ ] Nach 1 Min Intervall-Gong
- [ ] Nach 2 Min End-Gong, klingt vollständig aus; Hintergrundklang verstummt
- [ ] „Start & Ende“ auf „Vibration“, 1 Min, starten und sperren: Vibration am Anfang und am Ende spürbar

### Karte auf dem Sperrbildschirm (ab iOS 18)

Voraussetzung: Einstellungen → Face ID & Code → „Im Sperrzustand Zugriff erlauben“ → „Live-Aktivitäten“ ist
eingeschaltet. Sonst zeigt iOS statt des Textes Balken, bis Face ID den Nutzer erkannt hat.

App vom Home-Bildschirm starten, nicht aus Xcode. Dauer 3 Min, starten und **sofort** sperren.

- [ ] Karte zeigt „Stille Meditation“ und die Restzeit in Minuten, zählt herunter, in der letzten Minute
      „1 Minute“; keine Sekunden, keine Uhrzeit
- [ ] Mit dem End-Gong steht dort „Beendet“; App öffnen und wieder sperren: Karte ist weg
- [ ] Neue Meditation starten, sperren, entsperren, abbrechen: Karte ist weg
- [ ] Geführte Meditation: keine Karte, nur die Wiedergabe
- [ ] Live-Aktivitäten für die App ausgeschaltet: Meditation läuft ohne Karte und ohne Hinweis

## 2. Geführte Meditation bei gesperrtem Bildschirm

Meditation mit Wiedergabe-Bereich und eingeschalteten Gongs abspielen, **sofort** sperren.

- [ ] Start-Gong, danach Audio ab Beginn des Wiedergabe-Bereichs
- [ ] Sperrbildschirm zeigt Titel und Lehrer; Pause und Wiedergabe funktionieren
- [ ] Cover daneben zeigt Kissen und Kerzen, in heller Darstellung hell, in dunkler dunkel; es bleibt nach
      Pause und Fortsetzen, ist angetippt im Vollbild scharf und steht genauso im Kontrollzentrum
- [ ] Mit Vorbereitungszeit starten und **sofort** sperren (in der ersten Sekunde): festhalten, was der
      Sperrbildschirm während der Vorbereitung zeigt; nach Ablauf beginnt die Meditation, und das Cover mit
      Kissen und Kerzen erscheint
- [ ] Nur Start-Gong, ohne Vorbereitungszeit, starten und **sofort** sperren: Gong klingt, danach beginnt
      die Meditation
- [ ] App neu starten, Meditation mit Vorbereitungszeit öffnen: Ring mit der vollen Sekundenzahl erscheint
      zusammen mit dem Raum, ohne Einblenden; das Antippen fühlt sich nicht träge an
- [ ] Cover im Vollbild: am rechten Bildrand kein angeschnittener Schein der einzelnen Kerze. Beim Öffnen des
      Players auf einem älteren Gerät kein Ruckeln
- [ ] Am Ende des Wiedergabe-Bereichs End-Gong, klingt vollständig aus
