# Still Moment Architecture

Zentrale Architektur-Dokumentation fuer das Still Moment Projekt.

## Monorepo Structure

```
stillmoment/
├── ios/                        # iOS App (Swift/SwiftUI)
│   ├── StillMoment/            # Production Source
│   ├── StillMoment-Screenshots/# Screenshot Test-Fixtures
│   ├── StillMomentTests/       # Unit Tests
│   ├── StillMomentUITests/     # UI Tests
│   └── Makefile                # Build Commands
├── android/                    # Android App (Kotlin/Compose)
│   └── app/
├── docs/                       # GitHub Pages Website (HTML only!)
└── dev-docs/                   # Developer Documentation (Markdown)
```

---

## iOS Project Structure

### Xcode Targets

| Target | Typ | Bundle-ID | Zweck |
|--------|-----|-----------|-------|
| `StillMoment` | App | `com.stillmoment.StillMoment` | Production App |
| `StillMoment-Screenshots` | App | `com.stillmoment.StillMoment.screenshots` | App + 5 Test-Meditationen fuer Screenshots |
| `StillMomentShareExtension` | App-Erweiterung | `com.stillmoment.StillMoment.StillMomentShareExtension` | Teilen an Still Moment (Import in die Bibliothek) |
| `StillMomentTimerActivity` | App-Erweiterung (ab iOS 18) | `com.stillmoment.StillMoment.StillMomentTimerActivity` | Sperrbildschirm-Karte der stillen Meditation |
| `StillMomentTests` | Test | - | Unit Tests |
| `StillMomentUITests` | Test | - | UI Tests (funktional + Screenshots) |

### Xcode Schemes

| Scheme | Baut Target | Testet | Use Case |
|--------|-------------|--------|----------|
| `StillMoment` | StillMoment | - | Run/Debug in Xcode |
| `StillMoment-UnitTests` | StillMoment | StillMomentTests | `make test-unit` |
| `StillMoment-UITests` | StillMoment | StillMomentUITests | Funktionale UI-Tests |
| `StillMoment-Screenshots` | StillMoment-Screenshots | StillMomentUITests | `make screenshots` |

### Warum zwei App-Targets?

**StillMoment-Screenshots** ist eine Kopie der Production-App mit:
- `SCREENSHOTS_BUILD` Compiler-Flag
- 5 Test-Meditationen im Bundle (~4.7 MB MP3s)
- `TestFixtureSeeder.swift` der die Library beim Start befuellt

**Vorteil:** Production-App hat keinen Test-Code und keine Test-Daten.

Bei `SCREENSHOTS_BUILD` befuellt `TestFixtureSeeder` die Library beim Start, siehe `StillMomentApp.init()`.

### Source Code Layers (Clean Architecture)

```
StillMoment/
├── StillMomentApp.swift   # App-Einstieg
├── AppDependencies.swift  # Composition Root: erzeugt alle Dienste
├── Domain/           # Reine Business-Logik (keine Abhaengigkeiten)
│   ├── Models/       # Entities, Value Objects, Actions, Effects
│   └── Services/     # Service-Protokolle + pure Domain Services (z.B. Reducer)
├── Application/      # ViewModels, App-Ablaeufe
├── Presentation/     # UI Layer (SwiftUI), keine Business-Logik
│   ├── Theme/        # Farben, Typografie
│   └── Views/
├── Infrastructure/   # Protokoll-Implementierungen (Audio, Persistenz, Logging)
└── Resources/        # Sounds, Fonts, Lokalisierung
```

**Dependency Rules:**
```
Presentation → Application → Domain ← Infrastructure
                    ↓
              Infrastructure implementiert Domain-Protocols
```

**Composition Root (ios-055):** Alle Dienste entstehen an genau einer Stelle, in `AppDependencies.live()`, und
werden von `StillMomentApp` per Initializer nach unten gereicht. Kein ViewModel, keine View und kein Dienst
erzeugt Dienste selbst, so laufen zustandsbehaftete Dienste nie unbemerkt doppelt. Regeln:
`.claude/rules/ios-dependency-injection.md`, durchgesetzt von `make check`.

**Navigation der Bibliothek:** Den Stapel hält `GuidedMeditationsListViewModel` (`path`), der `NavigationStack`
in `StillMomentApp` bindet daran. Player, Bearbeiten-Maske und Hilfe-Seiten sind alle Fälle von `LibraryRoute`.
Jeder Übergang ist genau eine Zuweisung an `path`: Zwei Änderungen kurz nacheinander lassen den Stapel
in einem kaputten Zustand zurück.

---

## Android Project Structure

### Source Code Layers

```
app/src/main/kotlin/com/stillmoment/
├── StillMomentApp.kt # Application (Hilt-Einstieg)
├── MainActivity.kt   # Entry Point
├── domain/           # Business-Logik
│   ├── models/       # Entities, Value Objects, Actions, Effects
│   ├── repositories/ # Repository-Interfaces
│   └── services/     # Service-Interfaces + pure Domain Services (z.B. Reducer)
├── data/             # Repository-Implementierungen, lokale Speicherung, Migrationen
├── infrastructure/   # Externe Abhaengigkeiten
│   ├── audio/        # MediaPlayer, Media3-Session, Foreground-Services
│   └── di/           # Hilt-Module (Composition Root: AppModule.kt)
└── presentation/     # UI Layer (Jetpack Compose)
    ├── navigation/
    ├── ui/           # Screens, Components, Theme
    └── viewmodel/    # ViewModels
```

### Build Commands

```bash
cd android
./gradlew build           # Build
./gradlew test            # Unit Tests
./gradlew lint            # Lint
./gradlew assembleDebug   # Debug APK
```

---

## Cross-Platform Patterns

### Feature Parity

Beide Plattformen implementieren dieselben Features:
- Meditations-Timer mit Picker
- Guided Meditations Library
- Background Audio
- Interval Gongs
- DE/EN Lokalisierung

### Shared Architecture Decisions

| Aspekt | iOS | Android |
|--------|-----|---------|
| UI Framework | SwiftUI | Jetpack Compose |
| Architecture | MVVM + Clean Architecture | MVVM + Clean Architecture |
| DI | Constructor Injection | Hilt |
| Async | Combine | Coroutines/Flow |
| Audio | AVFoundation | MediaPlayer (+ Media3-Session fuer den Sperrbildschirm) |

### Naming Conventions

| Konzept | iOS | Android |
|---------|-----|---------|
| ViewModel | `TimerViewModel` | `TimerViewModel` |
| View/Screen | `TimerView` | `TimerScreen` |
| Protocol/Interface | `TimerServiceProtocol` | `TimerService` (interface) |
| Model | `GuidedMeditation` | `GuidedMeditation` |

---

## Test Architecture

### iOS Test Targets

| Target | Inhalt | Laeuft gegen |
|--------|--------|--------------|
| `StillMomentTests` | Unit Tests, ViewModel Tests | StillMoment.app |
| `StillMomentUITests` | UI Flow Tests, Screenshot Tests | Beide App-Targets |

### Test Files Structure

iOS: `StillMomentTests/` ist gemischt organisiert. Viele Tests liegen direkt im Wurzelordner oder in
Feature-Ordnern (z.B. `TimerViewModel/`, `PraxisSettings/`), nur ein Teil in Schicht-Ordnern
(`Domain/`, `Application/`, `Infrastructure/`, `Presentation/`). Gemeinsame Test-Doubles liegen in
`Mocks/`, Hilfen in `Helpers/`. `StillMomentUITests/` enthaelt die Flow-Tests
(`TimerFlowUITests`, `LibraryFlowUITests`) und die App-Store-Screenshots (`ScreenshotTests`, mit
Fastlanes `SnapshotHelper.swift`).

Android: Unit-Tests unter `app/src/test/` spiegeln die Paketstruktur (`domain/`, `data/`,
`infrastructure/`, `presentation/`); UI- und Screenshot-Tests laufen als `androidTest` auf dem Emulator.

### Coverage Targets

| Layer | Ziel |
|-------|------|
| Domain | 85%+ |
| Infrastructure | 70%+ |
| Presentation | 50%+ |
| **Gesamt** | **≥80%** |

---

## Key Components

### Timer Data Flow (Event-based)

`MeditationTimer.tick()` gibt neben dem neuen Timer-State auch Domain Events zurueck, die ausdruecken was waehrend des Ticks passiert ist. Das ViewModel verarbeitet Events direkt statt Transitions durch `previousState`-Vergleich zu erkennen.

```
  TimerService
    | systemTimer (1s Takt)
    | ruft tick(intervalSettings:) auf
    v
  MeditationTimer.tick(intervalSettings:)
    -> (MeditationTimer, [TimerEvent])
    |
    | TimerEvent: .preparationCompleted | .meditationCompleted | .intervalGongDue
    v
  TimerService publiziert (Timer, [TimerEvent]) via Combine
    |
    v
  TimerViewModel
    | verarbeitet Events direkt (kein previousState-Vergleich)
    | dispatcht Actions an Reducer basierend auf Events
    v
  TimerReducer
    -> [TimerEffect]
    -> ViewModel fuehrt Effects aus (Audio, Persistence)
```

**Domain Events (`TimerEvent`):**
- `.preparationCompleted` — Vorbereitung abgeschlossen, StartGong-Phase beginnt
- `.meditationCompleted` — Timer bei 0, Meditation abgeschlossen
- `.intervalGongDue` — Intervall-Gong ist faellig

**Intervall-Gong-Erkennung** (repeating, afterStart, beforeEnd, 5-Sekunden-Schutz) liegt im Domain-Modell (`MeditationTimer`), nicht im ViewModel.

Siehe: `timer-incremental-refactoring.md` (Schritt 1), `../reference/glossary.md` (TimerEvent, IntervalSettings)

### AudioSessionCoordinator (iOS)

Regelt, welche Audio-Quelle (Timer, Guided Meditation, Vorschau) gerade die Audio-Session besitzt. Fordert eine Quelle die Session an, wird die bisherige über ihren Konflikt-Handler gestoppt. Es gibt genau eine Instanz pro App, weil es auch nur eine `AVAudioSession` gibt; die Composition Root reicht sie an die Audio-Dienste durch.

Siehe: `audio-system.md`, ADR-001

### Design System

Semantische Farben statt direkter Farbwerte:

```swift
// Richtig: Theme-Farbe aus dem Environment (reaktiv bei Theme-/Dark-Mode-Wechsel)
@Environment(\.themeColors)
private var theme

Image(systemName: "play.circle")
    .foregroundColor(self.theme.interactive)

// Falsch: direkter Farbwert. Statische `Color`-Properties wie `Color.textPrimary`
// gibt es nicht mehr (entfernt, weil nicht reaktiv).
.foregroundColor(.warmBlack)
```

Siehe: `../reference/color-system.md`

---

## Versioning & Git Tags

### Version Format

Beide Plattformen nutzen Semantic Versioning: `MAJOR.MINOR.PATCH`

### Git Tag Schema

| Plattform | Format | Beispiel |
|-----------|--------|----------|
| iOS | `ios/X.Y.Z` | `ios/1.5.0` |
| Android | `android/X.Y.Z` | `android/1.4.1` |

**Historisch:** iOS-Releases vor Android-Einfuehrung nutzen `vX.Y.Z` (z.B. `v1.4.0`).

### Release-Workflow

1. Version in Build-Config erhoehen
2. Commit: `chore(platform): bump version to X.Y.Z`
3. Tag: `git tag -a ios/X.Y.Z -m "iOS version X.Y.Z"`

---

## Documentation Map

Vollstaendige Uebersicht: [`dev-docs/README.md`](../README.md)

| Thema | Dokument |
|-------|----------|
| Quick Reference | `CLAUDE.md` |
| **Architektur (dieses Dokument)** | `architecture/overview.md` |
| Architecture Decision Records | `architecture/decisions/` |
| Domain-Driven Design | `architecture/ddd.md` |
| Audio-System | `architecture/audio-system.md` |
| Domain Glossar | `reference/glossary.md` |
| Farb-System | `reference/color-system.md` |
| Testing & TDD | `guides/tdd.md` |
| SwiftLint | `guides/swiftlint.md` |
| Screenshots | `guides/screenshots-ios.md`, `guides/screenshots-android.md` |
| Release | `release/` |
