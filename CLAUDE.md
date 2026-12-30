# Still Moment Constitution

## Product Philosophy

This is a meditation app for guided meditations (from user's own MP3s) and silent meditation with a customizable timer. Every decision should serve stillness.

**Core Values:**
- Privacy is non-negotiable (no tracking, no analytics, no servers)
- No monetization pressure (no ads, no subscription, no in-app purchases)
- Simplicity over features (no gamification, no streaks, no social)
- The app should feel like a pause, not another notification
- Audience is non-technical — use non-technical language when addressing users

**Feature priority:** The Library (building a personal collection from your own MP3s) is the core feature; the Silent Meditation timer is an add-on. This shapes tab order (Library first), the default tab on first launch, screenshot and marketing emphasis, and feature prioritization in conflicts.

**Standard use case:** User starts a meditation (timer or guided), puts the phone down — the lock screen activates. Nothing else happens during the meditation: switching tabs ends the active session. Features that only work in the foreground are **not sufficient** for the core use case.

The user does not use the phone for anything else during a meditation — no other apps, no calls, no Siri. Such mid-session interruptions are edge cases: the app must survive them, but they are not a reason for a feature and not an argument when weighing solutions.

**When in doubt:** Would a monk approve? Less is more.

---

## Monorepo Structure

```
ios/       → iOS app (Swift/SwiftUI)
android/   → Android app (Kotlin/Compose)
docs/      → GitHub Pages (HTML only, NO .md files)
dev-docs/  → All documentation lives here
```

**Before platform work:** Read `ios/CLAUDE.md` or `android/CLAUDE.md` first. They contain the platform-specific patterns, code examples, and conventions you must follow.

---

## Mental Model

Before touching code, understand:

1. **Read the glossary first** → `dev-docs/reference/glossary.md`
   iOS and Android use identical terms. Misnamed concepts create bugs.

2. **Understand the architecture** → `dev-docs/architecture/overview.md`
   Clean Architecture + MVVM. Know which layer you're in.

3. **Check existing patterns** → Search before inventing
   If something similar exists, follow that pattern.

4. **Research external APIs** → When using SwiftUI, AVFoundation, Jetpack Compose, or other framework APIs: verify current signatures and availability against official docs (WebFetch/WebSearch). Training data may be outdated.

---

## Architecture Principles

**Layer Rules** (violating these creates tech debt):
```
Domain/        → Pure models. NO dependencies. NO platform imports.
Application/   → ViewModels. Only imports Domain.
Presentation/  → Views. NO business logic. Just binds to ViewModels.
Infrastructure/→ Implementations. Conforms to Domain protocols.
```

**DDD Rules:**
- Domain models are immutable (return new instances, don't mutate)
- Business logic lives in models, not ViewModels
- Side effects are explicit (enums, not hidden calls)
- State changes via pure reducer functions

**Full DDD guide:** `dev-docs/architecture/ddd.md`

---

## Cross-Platform Consistency

Both platforms must behave identically. Same features, same UX, same edge cases.

| Concern | iOS | Android |
|---------|-----|---------|
| UI Framework | SwiftUI | Jetpack Compose |
| Architecture | Clean + MVVM | Clean + MVVM |
| DI Pattern | Constructor injection | Constructor injection |
| Audio Handling | AudioSessionCoordinator | AudioFocusManager |

When implementing a feature: check how the other platform does it first.

---

## Commands

Both platforms use `make help` to show all available commands.

**Daily workflow (both platforms):**
```bash
# From ios/ or android/ directory
make check              # Format + lint (+ localization on iOS)
make test-unit          # Fast TDD loop
make test               # Full suite (with coverage on iOS)
make test-ui            # UI tests (iOS: simulator; Android: running emulator) — same as the CI "UI Tests" checks
```

**Testing rules (Claude Code):**
- Always use `make test-unit-agent` / `make test-single-agent` — agent-optimized output
- `make test-unit` / `make test-single` are for humans (xcbeautify, verbose)
- Always run tests via Task subagent (Bash type) to keep main context clean
- Bash timeout: Always set `timeout: 300000` (5 Min) for test commands
- TDD-Loop: `make test-single-agent TEST=ClassName/testMethod` (schnellstes Feedback)
- Never retry the same failing command — investigate root cause first

**Code navigation rules (Claude Code):**
- LSP for symbol questions: bei "wo ist X definiert?", "wer ruft Y auf?", Refactorings, Typ-Unsicherheit → `LSP` Tool nutzen (`goToDefinition`, `findReferences`, `hover`, `documentSymbol`). Spart Reads, vermeidet Grep-Verwechslungen bei gleichnamigen Symbolen in unterschiedlichen Scopes.
- LSP-Grenzen: Externe Libs (Android Framework, Compose-internals, KSP-generierte Hilt-Klassen, SwiftUI-Modifier-Ketten an Bridge-Punkten) sind nicht zuverlässig indiziert. Bei `No hover information available` oder `No definition found` → auf Read/Grep ausweichen, kein Workaround nötig.

**Release** (from repo root, iOS + Android; single platform: `make -C ios|android …`):
```bash
/release-notes                                   # then commit notes + CHANGELOG.md in ONE commit
make release-prepare VERSION=x.y.z [DRY_RUN=1]   # checks, tests, release build, screenshots, bump, commit, tag
git push origin main --tags
make release VERSION=x.y.z                       # release guard + store upload (iOS: also submits for review)
```
On "Release x.y.z" Claude runs all of this itself. The **only approval is the release notes**: show them, wait,
then run through without further questions. Stop only for a due device test (audio/lock-screen code changed
since the last tag), red CI on `main`, or a failing step.
Full guide (Claude flow, device test, submitting, recovery): `dev-docs/release/RELEASE_GUIDE.md`

---

## Code Standards

**Design System** — use semantic colors, never direct values (`.warmBlack`). iOS: read them from the theme in the environment (`@Environment(\.themeColors)` → `theme.textPrimary`), never static `Color` properties (removed; they were not reactive).
Full guide: `dev-docs/reference/color-system.md`

**Logging** — use structured logging, never `print()`:
`Logger.timer` | `.audio` | `.viewModel` | `.error` | `.performance`

**Forbidden patterns** (both platforms):
- Force unwrapping / non-null assertions on optionals
- `print()` for debugging (use structured logging above)
- Ignoring errors with `try!` or empty catch blocks
- Direct color values (use semantic colors from design system)
- Hardcoded strings (everything must be localized)
- String interpolation in localized texts: `Text("key: \(value)")` is a bug — use `String(format: NSLocalizedString(...))`

**Required patterns:**
- Proper error handling with meaningful messages
- `[weak self]` / weak references in closures to prevent leaks
- UI updates on main thread
- Accessibility labels on interactive elements

**Common pitfalls:**
```swift
.sink { timer in self.update(timer) }              // BUG: retain cycle
.sink { [weak self] timer in self?.update(timer) } // OK: weak reference

service.publisher.sink { ... }                      // BUG: UI update off main thread
service.publisher.receive(on: DispatchQueue.main).sink { ... }  // OK

Text("greeting: \(name)")                           // BUG: not localizable
Text(String(format: NSLocalizedString("greeting", comment: ""), name)) // OK
```

**Documentation** (dev-docs, CLAUDE.md, ADRs) describes *what* a component does and *why*, then points to the type or file that holds the details. Code blocks show patterns (right vs. wrong, like the pitfalls above) — signatures of real classes go stale silently, so name the type instead. Change dates live in git history, not in the document.

---

## Testing Philosophy

**STOP before writing production code:** Is there a failing test that proves the problem?
If not → write the test first, run `make test-unit`, see it fail. Then implement.

RED → GREEN → REFACTOR. Full cycle: `dev-docs/guides/tdd.md`

Quick commands: `make test-unit`, `make test-single TEST=...`, `make test-failures`

Tests should be **fachlich** (domain-focused), not technical:

```
// Wrong: Tests implementation detail
assert(SupportedFormats.contains(.mp4))

// Right: Tests user requirement
assert(canImportFile("meditation.mp4"))
```

**Coverage targets:** Domain 85%+ | Infrastructure 70%+ | Presentation 50%+

---

## Quality Gates

- Coverage ≥80% (CI fails below)
- No force unwraps / non-null assertions
- All strings localized
- Accessibility labels on all interactive elements
- `make check` passes

---

## Navigation

| Need | Resource |
|------|----------|
| Architecture | `dev-docs/architecture/overview.md` |
| DDD Patterns | `dev-docs/architecture/ddd.md` |
| Glossary | `dev-docs/reference/glossary.md` |
| Testing Guide | `dev-docs/guides/tdd.md` |
| Audio System | `dev-docs/architecture/audio-system.md` |
| Timer State Machine | `dev-docs/architecture/timer-state-machine.md` |
| Design System | `dev-docs/reference/color-system.md` |
| Release Guide | `dev-docs/release/RELEASE_GUIDE.md` |
| Fastlane iOS | `dev-docs/guides/fastlane-ios.md` |
| Website | `dev-docs/guides/website.md` |
| Architecture Decisions | `dev-docs/architecture/decisions/` |

**Skills:** `/create-ticket`, `/plan-ticket`, `/implement-ticket`, `/close-ticket`, `/review-code`, `/review-view`, `/release-notes`

---

## Agent skills

Config for the installed engineering skills. Note the paths: this repo keeps them
under `dev-docs/agents/`, **not** the `docs/agents/` some skills default to —
`docs/` is the published website and holds no markdown.

### Issue tracker

Issues live as markdown under `dev-docs/tickets/` (`shared/`, `ios/`, `android/`,
closed ones in `archive/`; status in YAML frontmatter; INDEX.md generated by
`make tickets-index`), not in GitHub Issues. See `dev-docs/agents/issue-tracker.md`.

### Triage labels

Default role names; `wontfix` maps to the existing `status: wontfix` ticket status
rather than a second vocabulary. See `dev-docs/agents/triage-labels.md`.

### Domain docs

Single-context. `dev-docs/reference/glossary.md` serves the `CONTEXT.md` role; ADRs
live in `dev-docs/architecture/decisions/`. See `dev-docs/agents/domain.md`.
