---
name: ui-test-preparation-and-crossfade
description: iOS-UI-Tests — -DisablePreparation wirkt mit -UseTestStorage nicht (10 s Vorbereitung läuft); ausblendende SwiftUI-Views stehen nicht im Accessibility-Baum
metadata:
  type: project
---

`-DisablePreparation` schreibt nur den alten Schlüssel `preparationTimeEnabled`. Mit leerem Testspeicher
migriert `UserDefaultsPraxisRepository` ihn nicht (`hasMeditationSettings()` prüft andere Schlüssel), die
Timer-UI-Tests laufen also mit 10 s Vorbereitung (gemessen 2026-12-28, iOS 26.5).

Während einer SwiftUI-Überblendung (`.transition(.opacity)`) ist nur die einblendende View abfragbar, auch
bei auf 4 s gestreckter Dauer: doppelte Identifier führen dort nicht zu „multiple matches".

**Why:** Beides sieht im Code anders aus und kostet sonst erneut eine Sonde.
**How to apply:** Vor Aussagen über UI-Test-Timing prüfen, ob das Argument inzwischen repariert ist. Sonde:
temporärer UI-Test, der `allElementsBoundByIndex` zyklisch ausgibt.
