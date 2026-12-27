# iOS-Specific Patterns

Extends the root `CLAUDE.md`. Read that first.

---

## Swift Conventions

### @MainActor ViewModels

All ViewModels are `@MainActor final class`, dependencies come in as protocols through the initializer
(real example: `Application/ViewModels/TimerViewModel.swift`):

```swift
@MainActor
final class TimerViewModel: ObservableObject {
    @Published var timer: MeditationTimer?
    // …

    init(
        timerService: TimerServiceProtocol,
        audioService: AudioServiceProtocol
        // further dependencies …
    ) { ... }
}
```

### Protocol-Based Architecture

Every service is a protocol in Domain, implemented in Infrastructure:

```swift
// Domain/
protocol AudioServiceProtocol {
    func activateTimerSession() throws
    func deactivateTimerSession()
    func playStartGong(soundId: String, volume: Float) throws
}

// Infrastructure/
final class AudioService: AudioServiceProtocol { ... }
```

Constructor injection everywhere — no service locators, no singletons (except `AudioSessionCoordinator.shared`:
one `AVAudioSession` per process, so one coordinator; read only in `AppDependencies.live()`, tests create their own).

### Composition Root (ios-055)

Services are created only in `AppDependencies.live()` and handed down through initializers. The full rules
live in `.claude/rules/ios-dependency-injection.md` (loads automatically for app and unit-test Swift files).

### Combine Bindings

Always `receive(on:)` before UI updates, always `[weak self]`:

```swift
private func setupBindings() {
    timerService.timerPublisher
        .receive(on: DispatchQueue.main)
        .sink { [weak self] timer, events in
            self?.handleTimerUpdate(timer, events: events)
        }
        .store(in: &cancellables)
}
```

### Forbidden Type Patterns

Never use implicitly unwrapped optionals — use proper optionals instead:

```swift
var property: String!    // FORBIDDEN: implicitly unwrapped
var property: String?    // OK: proper optional
```

### Error Handling

Domain errors conform to `LocalizedError`:

```swift
enum MeditationTimerError: Error, LocalizedError {
    case invalidDuration(Int)

    var errorDescription: String? {
        switch self {
        case let .invalidDuration(minutes):
            "Invalid duration: \(minutes) minutes. Duration must be between 1 and 60 minutes."
        }
    }
}
```

Handle errors explicitly — never `try!`:

```swift
do {
    try audioService.configureAudioSession()
} catch {
    Logger.viewModel.error("Failed to configure audio session", error: error)
}
```

Prefer `guard let` for optionals:

```swift
guard let value = optional else {
    return
}
```

---

## DDD in Swift

### Immutable Value Objects

Domain models never mutate — return new instances:

```swift
struct PreparationCountdown: Equatable {
    let totalSeconds: Int
    let remainingSeconds: Int

    func tick() -> PreparationCountdown {
        PreparationCountdown(
            totalSeconds: totalSeconds,
            remainingSeconds: max(0, remainingSeconds - 1)
        )
    }
}
```

Builder pattern for state transitions:

```swift
func withLocalFilePath(_ path: String) -> GuidedMeditation {
    GuidedMeditation(id: id, localFilePath: path, fileName: fileName, ...)
}
```

### Reducer Pattern

Pure effect mapper — takes an action plus the current state and returns effects
(exact signature: `TimerReducer.reduce` in `Domain/Services/TimerReducer.swift`):

```swift
enum TimerReducer {
    static func reduce(
        action: TimerAction,
        timerState: TimerState,
        selectedMinutes: Int,
        settings: MeditationSettings
    ) -> [TimerEffect] { ... }
}
```

No intermediate display state — the ViewModel holds `MeditationTimer?` directly and forwards computed properties (`timerState`, `remainingSeconds`, `progress`, etc.).

### Explicit Effects

Side effects are data, not hidden calls (excerpt; full list in `Domain/Models/TimerEffect.swift`):

```swift
enum TimerEffect: Equatable {
    case activateTimerSession
    case deactivateTimerSession
    case playStartGong
    case startTimer(durationMinutes: Int)
    // …
}
```

ViewModel executes effects after reducing:

```swift
func dispatch(_ action: TimerAction) {
    let effects = TimerReducer.reduce(
        action: action,
        timerState: self.timer?.state ?? .idle,
        selectedMinutes: self.selectedMinutes,
        settings: self.settings
    )
    self.executeEffects(effects)
}
```

---

## Logging

Use structured loggers with metadata — never `print()`:

```swift
Logger.timer.info("Started", metadata: ["duration": 10])
Logger.audio.info("Audio session activated for \(source.rawValue)")
Logger.viewModel.error("Failed to configure", error: error)
Logger.performance.measure(operation: "Loading audio") { try loadAudioFile() }
```

Loggers are categories like `.timer` or `.viewModel`; the available ones are defined in
`Infrastructure/Logging/Logger+StillMoment.swift`.

---

## AudioSessionCoordinator

Thread-safe singleton managing exclusive audio access between Timer and Guided Meditations. Services get it
injected (`AppDependencies.live()` passes `.shared` to the timer's `AudioService` and to every player) and use it:

```swift
_ = try self.coordinator.requestAudioSession(for: .timer)
```

Uses a private serial `DispatchQueue` — always go through the coordinator, never configure `AVAudioSession` directly.
Never read `.shared` outside `AppDependencies.live()`. Unit tests create their own `AudioSessionCoordinator()` and pass
the same instance to every audio source they let interact (ios-058).

---

## Lock Screen / Background Behaviour

**The standard use case is: start meditation, put phone down, lock screen activates.**

This means any feature that triggers during a meditation (gong, vibration, haptic) MUST work with the screen locked, not only in the foreground.

### Haptic feedback on lock screen

- **`UIImpactFeedbackGenerator` / `UINotificationFeedbackGenerator` / `CHHapticEngine`** — foreground only. Do NOT use these for timer-triggered events.
- **`AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)`** — works with locked screen when the app has an active `AVAudioSession` (keepAlive silence.mp3 is running). This is the correct API for vibration during a meditation.

```swift
// CORRECT — works on lock screen (active audio session)
AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)

// WRONG — silently fails on lock screen
UIImpactFeedbackGenerator(style: .medium).impactOccurred()
```

---

## Older iOS Versions

The deployment target is iOS 16 and the app has users there, but iOS 16 cannot be tested: no device, and its
simulator does not run on the development Mac. **The oldest version we can check is iOS 17.5**
(simulator). So code must not depend on behaviour that is merely observed on newer versions:

- Only rely on what the documentation promises, above all for the order of callbacks.
- Keep `else` branches of `#available` simple; nobody sees them fail.
- Check changes to gestures, custom `Layout`s and navigation **by hand** on the 17.5 simulator — the unit
  tests do not cover them. For audio and logic, run the unit tests there too:
  `TEST_DEVICE="<simulator name>" make test-unit-agent`.

```swift
// WRONG — assumes that onEnded comes before the @GestureState reset; that order is not documented
.onChange(of: isTouching) { if !$0, awaitsEnd { cancel() } }

// RIGHT — the reset only means "over"; decide later, whichever came first (see DragEnd, InterruptibleDrag)
.onChange(of: isTouching) { if !$0, end.reset() { DispatchQueue.main.async { if end.settle() { cancel() } } } }
```

Even the right version makes an assumption: that `onEnded` arrives within one pass of the main loop after the
reset. There is no documented way to tell an interrupted gesture from a finished one. So the fallback must be
harmless: a later `onEnded` is ignored, and the position from before the drag stays.

---

## Xcode Project Structure

### File System Synchronized Groups

The project uses `PBXFileSystemSynchronizedRootGroup` — Xcode automatically detects new files placed in the correct directory. **No manual pbxproj manipulation needed.** Just create the file in the right folder and Xcode picks it up.

### Simulator Selection for MCP/CLI

When using `XcodeBuildMCP` or `xcodebuild` CLI, set a **specific `simulatorId`** instead of `simulatorName`. Using `simulatorName: "iPhone 16"` with `useLatestOS` can fail if the runtime isn't installed. Find available simulators:

```bash
xcrun simctl list devices available
```

Then set the ID:
```
session_set_defaults { simulatorId: "29FD6D91-..." }
```

---

## Testing

### Mock Services via Protocols

ViewModel tests build the ViewModel with one `Mock…` per protocol dependency of its initializer. Mocks live in
`StillMomentTests/Mocks/`. Reference: `setUp()` in `StillMomentTests/TimerViewModel/TimerViewModelBasicTests.swift`.
If a new dependency has no mock yet, create the mock first.
ViewModel test classes are `@MainActor` like the ViewModels they test (`@MainActor final class …Tests: XCTestCase`).

### Test Storage

Tests never touch the app's real data (ios-056): unit tests pass their own storage (`TestStorage` helper), the unit-test host and UI tests launched with `TestLaunchArguments.useTestStorage` (`-UseTestStorage`) run on an emptied storage of their own (`StorageLocation.freshTestStorage`, Debug builds only).

### Fachlich, Not Technical

```swift
// Wrong: tests implementation detail
XCTAssertTrue(SupportedAudioFormats.types.contains(.mpeg4Audio))

// Right: tests user requirement
XCTAssertTrue(canImportFile(withExtension: "mp4"))
```

### Given-When-Then

```swift
func testSecondSourceReplacesFirstSource() {
    // Given
    _ = try? sut.requestAudioSession(for: .timer)

    // When
    _ = try? sut.requestAudioSession(for: .guidedMeditation)

    // Then
    XCTAssertEqual(sut.activeSource.value, .guidedMeditation)
}
```
