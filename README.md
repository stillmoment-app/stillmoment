# Still Moment - Meditation Timer

[![CI](https://github.com/stillmoment-app/stillmoment/actions/workflows/ci.yml/badge.svg)](https://github.com/stillmoment-app/stillmoment/actions/workflows/ci.yml)
[![License](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](LICENSE)

A warmhearted meditation timer with Tibetan singing bowl gongs, guided meditation library, and warm earth tone design.

**Platforms**: iOS (SwiftUI) + Android (Jetpack Compose)
**Languages**: Deutsch, English
**Privacy**: No data collection, no tracking, meditating works without internet

## Quick Start

```bash
# iOS
git clone https://github.com/stillmoment-app/stillmoment.git
cd stillmoment/ios && make setup
open StillMoment.xcodeproj

# Android
cd stillmoment/android
./gradlew build
```

> Detailed setup: [CONTRIBUTING.md](CONTRIBUTING.md)

## Architecture

Clean Architecture Light + MVVM on both platforms.

> Details: [dev-docs/ARCHITECTURE.md](dev-docs/ARCHITECTURE.md)

## Documentation

| Topic | Resource |
|-------|----------|
| Getting Started | [CONTRIBUTING.md](CONTRIBUTING.md) |
| Architecture | [dev-docs/ARCHITECTURE.md](dev-docs/ARCHITECTURE.md) |
| AI Assistant Guide | [CLAUDE.md](CLAUDE.md) |
| Changelog | [CHANGELOG.md](CHANGELOG.md) |
| All Documentation | [dev-docs/](dev-docs/) |

## Privacy

No data collection, no tracking, no servers of our own. Meditating works without the internet; the app only goes online when you import a recording from a link. [Privacy Policy](https://stillmoment-app.github.io/stillmoment/privacy)

## Contributing

PRs welcome! See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

Apache 2.0 - [LICENSE](LICENSE)

The two UCLA Mindful recordings in `ios/StillMoment/Resources/BundledMeditations/` are not covered by it; they are licensed under CC BY-NC-ND 4.0, see the [notice next to the files](ios/StillMoment/Resources/BundledMeditations/LICENSE-UCLA-Mindful.txt).

---

**Organization**: [stillmoment-app](https://github.com/stillmoment-app) | **Maintainer**: [Helmut Zechmann](https://github.com/HelmutZechmann)
