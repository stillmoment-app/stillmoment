# Timer State Machine

Zustandsmaschine des `MeditationTimer`-Domain-Modells.
Implementiert in `ios/StillMoment/Domain/Models/MeditationTimer.swift` und
`android/app/src/main/kotlin/com/stillmoment/domain/models/MeditationTimer.kt`.

---

## Zustandsdiagramm

```mermaid
stateDiagram-v2
    [*] --> idle

    idle --> preparation  : startPressed (preparationTime > 0)\n/ activateTimerSession
    idle --> startGong    : startPressed (preparationTime = 0)\n/ activateTimerSession · playStartGong

    preparation --> startGong : preparationCompleted\n/ playStartGong

    startGong --> running : startGongFinished\n/ beginRunningPhase · startBackgroundAudio

    running --> running : intervalGongDue\n/ playIntervalGong
    running --> endGong : meditationCompleted\n/ playCompletionSound · stopBackgroundAudio

    endGong --> completed : endGongFinished\n/ transitionToCompleted · deactivateTimerSession

    completed --> [*]

    preparation  --> idle : resetPressed\n/ stopBackgroundAudio · resetTimer · clearTimer · deactivateTimerSession
    startGong    --> idle : resetPressed\n/ stopBackgroundAudio · resetTimer · clearTimer · deactivateTimerSession
    running      --> idle : resetPressed\n/ stopBackgroundAudio · resetTimer · clearTimer · deactivateTimerSession
    endGong      --> idle : resetPressed\n/ stopBackgroundAudio · resetTimer · clearTimer · deactivateTimerSession
    completed    --> idle : resetPressed\n/ stopBackgroundAudio · resetTimer · clearTimer · deactivateTimerSession
```

---

## Zustände

| Zustand | Bedeutung | Timer läuft? |
|---------|-----------|:---:|
| `idle` | Kein aktiver Timer (`self.timer == nil` im ViewModel) | — |
| `preparation` | Vorbereitungs-Countdown (z.B. 15 Sek) | — |
| `startGong` | Start-Gong spielt, Timer zählt bereits ab | ✓ |
| `running` | Stille Meditation, Timer zählt ab | ✓ |
| `endGong` | End-Gong spielt (Timer steht bei 00:00) | — |
| `completed` | Gong fertig, Abschluss-UI sichtbar | — |

---

## Transitionen

| Von | Nach | Auslöser | Effekte |
|-----|------|----------|---------|
| `idle` | `preparation` | `startPressed` (preparationTime > 0) | `activateTimerSession`, `startTimer`, `showLockScreenCard`¹ |
| `idle` | `startGong` | `startPressed` (preparationTime = 0) | `activateTimerSession`, `startTimer`, `showLockScreenCard`¹, `playStartGong` |
| `preparation` | `startGong` | `preparationCompleted` (Domain-Event) | `playStartGong` |
| `startGong` | `running` | `startGongFinished` (Audio-Callback) | `beginRunningPhase`, `startBackgroundAudio` |
| `running` | `running` | `intervalGongDue` (Domain-Event) | `playIntervalGong` |
| `running` | `endGong` | `meditationCompleted` (Domain-Event) | `playCompletionSound`, `stopBackgroundAudio`, `finishLockScreenCard`¹ |
| `endGong` | `completed` | `endGongFinished` (Audio-Callback) | `transitionToCompleted`, `deactivateTimerSession` |
| beliebig | `idle` | `resetPressed` | `stopBackgroundAudio`, `resetTimer`, `clearTimer`, `deactivateTimerSession`, `removeLockScreenCard`¹ |
| `endGong`, `completed` | unverändert | `appBecameActive`¹ | `removeLockScreenCard`¹ |

¹ nur iOS, siehe „Sperrbildschirm-Karte“ unten

---

## Hinweise

**`idle` = kein Timer-Objekt.** `TimerState.idle` existiert im Domain-Modell, wird aber vom ViewModel gefiltert (`handleTimerUpdate` ignoriert Idle-Timer). Im ViewModel gilt: `idle` ⟺ `self.timer == nil`.

**Timer-Countdown während `startGong`.** Der Countdown läuft bereits während der Gong spielt. Das Display zeigt die echte verbleibende Meditationszeit — nicht die Audio-Länge.

**Intervall-Gong-Baseline.** `shouldPlayIntervalGong` berechnet Intervalle ab `totalSeconds` (Beginn der Meditation).

**Keep-Alive läuft durch.** `activateTimerSession` startet ein lautloses Audio-Keepalive das bis `deactivateTimerSession` durchläuft — auch während `endGong`. Dadurch kann der End-Gong bei gesperrtem Bildschirm abspielen.

**Audio-Callbacks als Transitionen.** `startGongFinished` und `endGongFinished` kommen von `AudioService.gongCompletionPublisher`. Die State Machine wartet auf den Callback — nicht auf einen Timeout. Der Callback kommt auch, wenn der Gong unterbrochen wird (Anruf, Siri) oder nicht starten kann, genau einmal pro Gong (`AudioService` auf beiden Plattformen, shared-147). Die State Machine hängt deshalb nie in `startGong` oder `endGong`.

**Restzeit nach der Uhr (iOS).** `TimerService` zählt bei jedem Tick die seit dem letzten Tick vergangenen Sekunden (gerundet, normal genau eine). Gemessen wird mit einer monotonen Uhr (`ClockProtocol.monotonicNow()`, `ContinuousClock`): Sie zählt auch im Gerätschlaf weiter, und eine geänderte Uhrzeit des Geräts verschiebt die Restzeit nicht. Hat iOS die App z. B. während eines Anrufs suspendiert, holt der nächste Tick die ausgefallenen Sekunden nach — über Phasengrenzen hinweg, spätestens bis `endGong`. Intervall-Gongs, die in die Lücke fallen, entfallen. Endet die Meditation innerhalb der Lücke, entfällt auch `preparationCompleted`, damit kein Start-Gong mehr den End-Gong stört (shared-147).

**Sperrbildschirm-Karte (iOS).** Die Karte (`LockScreenCard`) zeigt den Soll-Zustand, nicht den Zustand der App. Solange das Telefon gesperrt ist und die App nur über Hintergrund-Audio läuft, kommen Änderungen der App an der Karte nicht an, nur das Beenden wirkt sofort. Deshalb bekommt sie beim Start alles mit, was sie bis zum Ende braucht: Das System zählt die Minuten selbst und schaltet zum Soll-Ende selbst auf „Beendet“. Die App beendet die Karte beim Eintritt in `endGong` und entfernt sie bei Abbruch und beim Öffnen nach dem Ende. Karten eines früheren App-Laufs entfernt allein der App-Start (`AppDependencies.startLaunchWork()`); im Zustand `idle` bewirkt `appBecameActive` deshalb nichts. Läuft die App zur Endzeit nicht mehr, bleibt „Beendet“ stehen, bis das System die Karte beendet oder die App wieder startet.
