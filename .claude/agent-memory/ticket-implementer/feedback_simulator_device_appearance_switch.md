---
name: simulator-device-appearance-switch
description: Geraetewechsel hell/dunkel im Simulator nachstellen, wenn simctl/XCUIDevice nichts bewirken; dazu XCUITest-Treiber und Player-Tap
metadata:
  type: feedback
---

Auf dem Entwicklungsrechner (macOS 27.2, Xcode 27.3) uebernimmt im Simulator keine App den Wechsel des
Geraets, auch Apples Einstellungen-App nicht: `simctl ui appearance`, `XCUIDevice.shared.appearance` und
der Schalter in den Entwickler-Einstellungen melden "dark", das Bild bleibt hell (ios-070, 2026-12-26).

**Why:** Ein "laeuft nach dem Wechsel weiter" beweist dann nichts. Erst das Foto zeigt, dass gar nichts wechselte.

**How to apply:**
- Wechsel nachstellen: temporaer im App-Start auf eine Darwin-Notification hoeren und
  `UIWindowScene.traitOverrides.userInterfaceStyle` umschalten, ausloesen mit
  `simctl spawn <udid> notifyutil -p <name>`. Wirkt sichtbar, im Hintergrund und auf Sheets. Danach entfernen.
- Unit-Ebene: `UIWindow.overrideUserInterfaceStyle` um einen `UIHostingController` (`ThemeRootViewTests`).
- Player oeffnen: nur der runde Play-Knopf, nicht die Zeile. `axe tap` geht dort oft ins Leere,
  `axe touch --down --up --delay 0.1` traf.
- Home/Sperren/Zurueck in Serie: temporaerer XCUITest gegen `XCUIApplication(bundleIdentifier:)` der
  Screenshots-App, gebaut mit `build-for-testing`; so laeuft derselbe Treiber gegen alten und neuen Build.
