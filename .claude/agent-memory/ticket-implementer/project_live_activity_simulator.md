---
name: live-activity-simulator
description: Live Activity (Sperrbildschirm-Karte) im Simulator prüfen — was dort belegbar ist, Untergrenze von 2 Minuten für staleDate, Geräte-Sprache umstellen
metadata:
  type: project
---

Der Simulator (gesehen auf iOS 18.4 und 27.2) zeigt Live-Aktivitäten auf Sperrbildschirm und in der
Dynamic Island, zählt Minuten und schaltet zum `staleDate` um, auch bei beendeter App.

- **`staleDate` unter Start + 120 s greift erst bei Start + 120 s** (Log von `liveactivitiesd`:
  "Marking activities stale"). Tests mit beendeter App deshalb mit mindestens 2-3 Minuten Dauer, sonst
  sieht "0 Minuten" wie ein Fehler der Karte aus.
- Die Dynamic Island blendet nach `home` langsam ein: vor dem Screenshot rund 7 s warten, sonst ist sie leer
  oder fehlt. Zu breite kompakte Ansichten verdrängen Statussymbole (WLAN zuerst).
- Die Karte folgt der Gerätesprache, nicht `-AppleLanguages`: `simctl spawn <udid> defaults write -g
  AppleLanguages -array en-US`, dann Neustart des Simulators.
- Sperren und wieder aufwecken: zweimal `button.sh lock` mit 2 s Abstand.

**Why:** ios-074 — der Fall „App arbeitet zur Endzeit nicht mehr“ wirkte mit einer 1-Minuten-Sitzung kaputt.
**How to apply:** Hintergrund-Audio, Always-On und das Verhalten unter Sperre bleiben Gerätetest.
Wegwerf-Simulator siehe [[dedicated-simulator-parallel-agents]].
