//
//  LibraryHelpWordingTests.swift
//  Still Moment
//
//  Wortlaut der Hilfe zur Bibliothek in einfacher Sprache (shared-150). Geprueft werden
//  die ausgelieferten Uebersetzungstabellen von App und Share Extension je Sprache,
//  unabhaengig von der Sprache des Testlaufs.
//

import XCTest
@testable import StillMoment

final class LibraryHelpWordingTests: XCTestCase {
    // MARK: Internal

    // MARK: - Anleitungen (deutsch)

    func testGermanWebsiteGuideReadsAsAgreed() throws {
        XCTAssertEqual(
            try self.guide("browser", language: "de"),
            Guide(
                title: "So holst du eine Meditation von einer Webseite",
                intro: "Du musst nichts herunterladen. "
                    + "Du schickst die Aufnahme direkt von der Webseite an Still Moment.",
                steps: [
                    Step(
                        title: "Aufnahme gedrückt halten",
                        body: "Halte den Finger auf dem Link zur Aufnahme, bis ein Menü erscheint. "
                            + "Tippe auf „Teilen…“."
                    ),
                    Step(title: "Still Moment wählen", body: "Tippe auf Still Moment und dann auf „Fertig“."),
                    Step(
                        title: "Zurück zu Still Moment",
                        body: "Öffne Still Moment. " + self.germanEnding
                    )
                ]
            )
        )
    }

    func testGermanPodcastGuideReadsAsAgreed() throws {
        XCTAssertEqual(
            try self.guide("podcasts", language: "de"),
            Guide(
                title: "So holst du eine Meditation aus einem Podcast",
                intro: "Viele Lehrende veröffentlichen ihre Meditationen als Podcast. "
                    + "Eine einzelne Folge kannst du in deine Sammlung holen.",
                steps: [
                    Step(
                        title: "Folge suchen",
                        body: "Öffne die App „Podcasts“ und suche die Folge, die du hören möchtest."
                    ),
                    Step(
                        title: "Folge teilen",
                        body: "Öffne die Folge und tippe auf das Teilen-Symbol. "
                            + "Tippe auf Still Moment und dann auf „Fertig“."
                    ),
                    Step(
                        title: "Zurück zu Still Moment",
                        body: "Öffne Still Moment. " + self.germanEnding
                    )
                ]
            )
        )
        XCTAssertEqual(
            try self.appTexts(language: "de")["guided_meditations.guide.howto.podcasts.note"],
            "Du kannst nur einzelne Folgen hinzufügen, keine ganzen Podcasts."
        )
    }

    func testGermanFilesGuideHasAgreedTitleAndEnding() throws {
        let guide = try self.guide("files", language: "de")

        XCTAssertEqual(guide.title, "So holst du eine Meditation aus deinen Dateien")
        XCTAssertEqual(guide.steps.last?.body, self.germanEnding)
    }

    // MARK: - Anleitungen (englisch)

    func testEnglishWebsiteGuideReadsAsAgreed() throws {
        XCTAssertEqual(
            try self.guide("browser", language: "en"),
            Guide(
                title: "How to get a meditation from a website",
                intro: "No need to download anything. "
                    + "You send the recording straight from the website to Still Moment.",
                steps: [
                    Step(
                        title: "Touch and hold the recording",
                        body: "Touch and hold the link to the recording until a menu appears. Tap “Share…”."
                    ),
                    Step(title: "Choose Still Moment", body: "Tap Still Moment, then tap “Done”."),
                    Step(
                        title: "Back to Still Moment",
                        body: "Open Still Moment. " + self.englishEnding
                    )
                ]
            )
        )
    }

    func testEnglishPodcastGuideReadsAsAgreed() throws {
        XCTAssertEqual(
            try self.guide("podcasts", language: "en"),
            Guide(
                title: "How to get a meditation from a podcast",
                intro: "Many teachers publish their meditations as a podcast. "
                    + "You can add a single episode to your collection.",
                steps: [
                    Step(
                        title: "Find the episode",
                        body: "Open the Podcasts app and find the episode you'd like to hear."
                    ),
                    Step(
                        title: "Share the episode",
                        body: "Open the episode and tap the share icon. Tap Still Moment, then tap “Done”."
                    ),
                    Step(
                        title: "Back to Still Moment",
                        body: "Open Still Moment. " + self.englishEnding
                    )
                ]
            )
        )
    }

    func testEnglishFilesGuideReadsAsAgreed() throws {
        XCTAssertEqual(
            try self.guide("files", language: "en"),
            Guide(
                title: "How to get a meditation from your files",
                intro: "Is the recording already on your iPhone? Then you can pick it directly.",
                steps: [
                    Step(
                        title: "Tap “Add meditation”",
                        body: "In Still Moment, tap “Add meditation” or “+” at the top right. The Files app opens."
                    ),
                    Step(
                        title: "Pick a recording",
                        body: "Find the recording, for example in the Downloads folder, and tap it."
                    ),
                    Step(title: "Done", body: self.englishEnding)
                ]
            )
        )
    }

    // MARK: - Schritt 3 und die Maske nach dem Teilen

    func testLastStepOfEachGuideNamesTheConfirmButton() throws {
        let buttonKey = GuidedMeditationEditSheetMode.importMode.saveButtonKey

        for language in self.languages {
            let button = try self.quotedAppText(buttonKey, language: language)
            for name in self.guideNames {
                let lastStep = try XCTUnwrap(self.guide(name, language: language).steps.last)
                XCTAssertTrue(lastStep.body.contains(button), "\(language), \(name): \(lastStep.body)")
            }
        }
    }

    // MARK: - Schritt 1 der Datei-Anleitung und die Wege zum Hinzufuegen

    /// Leere Sammlung: nur der Knopf. Gefuellte Sammlung: nur das „+" oben rechts.
    func testFirstStepOfFilesGuideNamesBothWaysToAdd() throws {
        for language in self.languages {
            let button = try self.quotedAppText("guided_meditations.import", language: language)
            let firstStep = try XCTUnwrap(self.guide("files", language: language).steps.first)
            XCTAssertTrue(firstStep.title.contains(button), "\(language): \(firstStep.title)")
            XCTAssertTrue(firstStep.body.contains(button), "\(language): \(firstStep.body)")
            let plus = self.quoted("+", language: language)
            XCTAssertTrue(firstStep.body.contains(plus), "\(language): \(firstStep.body)")
        }
    }

    // MARK: - Banner

    func testEachBannerCarriesTheTitleOfItsGuide() throws {
        for language in self.languages {
            let texts = try self.appTexts(language: language)
            for name in self.guideNames {
                let bannerTitle = try XCTUnwrap(texts["guided_meditations.guide.banner.\(name).title"])
                XCTAssertEqual(bannerTitle, try self.guide(name, language: language).title, "\(language), \(name)")
            }
        }
    }

    // MARK: - „hinzufuegen" statt „importieren"

    func testNoTextOnTheWayIntoTheLibrarySaysImportOrBrowser() throws {
        for language in self.languages {
            let appTexts = try self.appTexts(language: language).filter { key, _ in
                !self.prefixesOutsideTheLibrary.contains { key.hasPrefix($0) }
            }
            self.assertNoText(in: appTexts, contains: self.technicalWords, source: "App (\(language))")
            try self.assertNoText(
                in: self.shareExtensionTexts(language: language),
                contains: self.technicalWords,
                source: "Share Extension (\(language))"
            )
        }

        let sources = MeditationSourceRepository(bundle: .main).catalog().sourcesByLanguage.values.flatMap { $0 }
        self.assertNoText(
            in: Dictionary(uniqueKeysWithValues: sources.map { ($0.id, $0.description) }),
            contains: self.technicalWords,
            source: "Quellenkatalog"
        )
    }

    // MARK: - „Sammlung" statt „Bibliothek"

    func testTextsCallTheLibraryACollection() throws {
        let words = ["bibliothek", "library"]
        for language in self.languages {
            try self.assertNoText(
                in: self.appTexts(language: language),
                contains: words,
                source: "App (\(language))"
            )
            try self.assertNoText(
                in: self.shareExtensionTexts(language: language),
                contains: words,
                source: "Share Extension (\(language))"
            )
        }
    }

    // MARK: - Knoepfe

    func testAddButtonIsReadAsAddMeditation() throws {
        let german = try self.appTexts(language: "de")
        let english = try self.appTexts(language: "en")

        // „+" im Kopf der Bibliothek
        XCTAssertEqual(german["guided_meditations.add"], "Meditation hinzufügen")
        XCTAssertEqual(english["guided_meditations.add"], "Add meditation")
        // Knopf in der leeren Bibliothek
        XCTAssertEqual(german["guided_meditations.import"], "Meditation hinzufügen")
        XCTAssertEqual(english["guided_meditations.import"], "Add meditation")
    }

    func testConfirmButtonAfterSharingSaysAdd() throws {
        let key = GuidedMeditationEditSheetMode.importMode.saveButtonKey

        XCTAssertEqual(try self.appTexts(language: "de")[key], "Hinzufügen")
        XCTAssertEqual(try self.appTexts(language: "en")[key], "Add")
    }

    func testEmptyLibraryInvitesToBuildACollection() throws {
        let key = "guided_meditations.empty.message"

        XCTAssertEqual(
            try self.appTexts(language: "de")[key],
            "Hole dir Meditationen von Lehrenden, die dir gefallen, in deine persönliche Sammlung."
        )
        XCTAssertEqual(
            try self.appTexts(language: "en")[key],
            "Bring meditations from your favorite teachers and build a collection that's truly yours."
        )
    }

    // MARK: Private

    private struct Step: Equatable {
        let title: String
        let body: String
    }

    private struct Guide: Equatable {
        let title: String
        let intro: String
        let steps: [Step]
    }

    private let languages = ["de", "en"]
    private let guideNames = ["browser", "files", "podcasts"]

    /// Schluss jeder Anleitung: was in der Maske nach dem Teilen oder der Dateiauswahl zu tun ist.
    private let germanEnding = "Prüfe die Angaben und tippe auf „Hinzufügen“."
    private let englishEnding = "Check the details, then tap “Add”."

    private let technicalWords = ["import", "browser"]

    /// Texte, die nicht zum Weg einer Meditation in die Bibliothek gehoeren.
    private let prefixesOutsideTheLibrary = [
        "custom.audio.", // eigene Klaenge des Timers
        "praxis.", // Einstellungen des Timers
        "accessibility.appSettings." // Einstellungen der App
    ]

    private func guide(_ name: String, language: String) throws -> Guide {
        let texts = try self.appTexts(language: language)
        func text(_ part: String) throws -> String {
            let key = "guided_meditations.guide.howto.\(name).\(part)"
            return try XCTUnwrap(texts[key], "\(language): \(key)")
        }
        return try Guide(
            title: text("title"),
            intro: text("intro"),
            steps: (1...3).map { try Step(title: text("step\($0).title"), body: text("step\($0).body")) }
        )
    }

    /// Text der App, wie ihn die Anleitungen zitieren: in den Anfuehrungszeichen der Sprache.
    private func quotedAppText(_ key: String, language: String) throws -> String {
        let text = try XCTUnwrap(self.appTexts(language: language)[key], "\(language): \(key)")
        return self.quoted(text, language: language)
    }

    private func quoted(_ text: String, language: String) -> String {
        language == "de" ? "„\(text)“" : "“\(text)”"
    }

    private func appTexts(language: String) throws -> [String: String] {
        try self.texts(in: .main, language: language)
    }

    private func shareExtensionTexts(language: String) throws -> [String: String] {
        let plugIns = try XCTUnwrap(Bundle.main.builtInPlugInsURL)
        let bundle = try XCTUnwrap(
            Bundle(url: plugIns.appendingPathComponent("StillMomentShareExtension.appex")),
            "Share Extension fehlt im App-Paket"
        )
        return try self.texts(in: bundle, language: language)
    }

    /// Alle Eintraege von `Localizable.strings` einer Sprache, wie sie ausgeliefert werden.
    private func texts(in bundle: Bundle, language: String) throws -> [String: String] {
        let url = try XCTUnwrap(
            bundle.url(
                forResource: "Localizable",
                withExtension: "strings",
                subdirectory: nil,
                localization: language
            ),
            "\(bundle.bundleURL.lastPathComponent): keine Texte fuer \(language)"
        )
        let content = try PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil)
        let texts = try XCTUnwrap(content as? [String: String])
        XCTAssertFalse(texts.isEmpty, "\(url.path) ist leer")
        return texts
    }

    private func assertNoText(in texts: [String: String], contains words: [String], source: String) {
        XCTAssertFalse(texts.isEmpty, "\(source): keine Texte geprueft")
        for (key, text) in texts {
            for word in words {
                XCTAssertFalse(text.localizedCaseInsensitiveContains(word), "\(source), \(key): \(text)")
            }
        }
    }
}
