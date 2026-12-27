---
name: simulator-appearance-restart
description: Darstellungswechsel und Hintergrund-Neustart im Simulator pruefen - erst 12+ s laufen lassen, simctl ui appearance erreicht die laufende App nicht
metadata:
  type: feedback
---

Ob ein Darstellungswechsel eine laufende Meditation neu startet, nur mit mindestens 12 s Vorlauf und
Vergleich der Position pruefen; dazu im Log nach mehrfachem "Loading audio" suchen.

**Why:** Mit 3 s Vorlauf sah der Neustart (ios-070, nur Darstellung "System", ausgeloest durch Home)
wie normales Weiterlaufen aus. `simctl ui <sim> appearance dark` kam in der laufenden App gar nicht
an (auch nicht in der Bibliothek), ein "laeuft weiter" beweist dort also nichts.

**How to apply:** App mit `-appearanceMode system` starten, Home druecken, zurueckkehren, Position
vergleichen; Gegenprobe mit `-appearanceMode dark`. Siehe [[simulator-verification-setup]].
