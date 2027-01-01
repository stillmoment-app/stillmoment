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
            try self.guide(.website, language: "de"),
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
            try self.guide(.podcast, language: "de"),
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
            try self.text(XCTUnwrap(ImportGuide.podcast.noteKey), language: "de"),
            "Du kannst nur einzelne Folgen hinzufügen, keine ganzen Podcasts."
        )
    }

    func testGermanFilesGuideReadsAsAgreed() throws {
        XCTAssertEqual(
            try self.guide(.files, language: "de"),
            Guide(
                title: "So holst du eine Meditation aus deinen Dateien",
                intro: "Die Aufnahme liegt schon auf deinem iPhone? Dann wählst du sie direkt aus.",
                steps: [
                    Step(title: "Dateien öffnen", body: "Tippe unten auf „Dateien öffnen“."),
                    Step(
                        title: "Aufnahme wählen",
                        body: "Suche die Aufnahme, zum Beispiel im Ordner „Downloads“, und tippe sie an."
                    ),
                    Step(
                        title: "Fertig",
                        body: "Die Meditation wird hinzugefügt. Titel und Namen kannst du anpassen, wenn du willst."
                    )
                ]
            )
        )
    }

    // MARK: - Anleitungen (englisch)

    func testEnglishWebsiteGuideReadsAsAgreed() throws {
        XCTAssertEqual(
            try self.guide(.website, language: "en"),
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
            try self.guide(.podcast, language: "en"),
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
            try self.guide(.files, language: "en"),
            Guide(
                title: "How to get a meditation from your files",
                intro: "Is the recording already on your iPhone? Then you can pick it directly.",
                steps: [
                    Step(title: "Open Files", body: "Tap “Open Files” below."),
                    Step(
                        title: "Pick a recording",
                        body: "Find the recording, for example in the Downloads folder, and tap it."
                    ),
                    Step(
                        title: "Done",
                        body: "The meditation is added. You can adjust the title and name if you like."
                    )
                ]
            )
        )
    }

    // MARK: - Schritt 3 und die Maske nach dem Teilen

    func testLastStepAfterSharingNamesTheConfirmButton() throws {
        let buttonKey = GuidedMeditationEditSheetMode.importMode.saveButtonKey

        for language in self.languages {
            let button = try self.quotedAppText(buttonKey, language: language)
            for guide in [ImportGuide.website, .podcast] {
                let lastStep = try XCTUnwrap(self.guide(guide, language: language).steps.last)
                XCTAssertTrue(lastStep.body.contains(button), "\(language), \(guide): \(lastStep.body)")
            }
        }
    }

    // MARK: - Zitate: Die Texte nennen Knoepfe beim Namen

    func testFirstStepOfFilesGuideNamesTheButtonBelow() throws {
        for language in self.languages {
            let button = try self.quotedAppText(ImportGuide.files.openButtonKey, language: language)
            let firstStep = try XCTUnwrap(self.guide(.files, language: language).steps.first)
            XCTAssertTrue(firstStep.body.contains(button), "\(language): \(firstStep.body)")
        }
    }

    func testHintsInHelpNameTheSwipeActions() throws {
        let actions = ["edit": "guided_meditations.edit", "delete": "guided_meditations.delete.confirm"]
        for language in self.languages {
            for (hint, actionKey) in actions {
                let action = try self.quotedAppText(actionKey, language: language)
                let text = try self.text("guided_meditations.help.\(hint).subtitle", language: language)
                XCTAssertTrue(text.contains(action), "\(language): \(text)")
            }
        }
    }

    // MARK: - Wege, Empfehlungen, Hilfe (shared-152)

    func testGermanPagesReadAsAgreed() throws {
        let agreed = [
            "path.section": "So wächst deine Sammlung",
            "path.find.title": "Ich suche Meditationen",
            "path.find.subtitle": "Empfehlungen für den Anfang",
            "path.own.title": "Ich habe schon Aufnahmen",
            "path.own.subtitle": "Auf dem Gerät, von einer Webseite, aus einem Podcast",
            "recommendations.title": "Empfehlungen",
            "recommendations.intro": "Gute Meditationen gibt es frei verfügbar auf Webseiten und in Podcasts. "
                + "Ein paar Empfehlungen findest du unten. "
                + "Tippe auf eine, dann zeigen wir dir kurz, wie es geht.",
            "recommendations.goodStart": "Guter Anfang",
            "guide.openWebsite": "Webseite öffnen",
            "guide.openPodcast": "Podcast öffnen",
            "guide.openFiles": "Dateien öffnen",
            "addRecordings.title": "Aufnahmen hinzufügen",
            "addRecordings.question": "Wo liegt deine Aufnahme?",
            "addRecordings.files.title": "Aus deinen Dateien",
            "addRecordings.files.subtitle": "Aufnahmen, die schon auf dem Gerät liegen",
            "addRecordings.website.title": "Von einer Webseite",
            "addRecordings.website.subtitle": "Zum Beispiel von der Seite deines Kurses",
            "addRecordings.podcast.title": "Aus einem Podcast",
            "addRecordings.podcast.subtitle": "Eine einzelne Folge hinzufügen",
            "help.title": "Hilfe",
            "help.collection": "In deiner Sammlung",
            "help.edit.title": "So bearbeitest du eine Meditation",
            "help.edit.subtitle": "Nach links wischen, dann „Bearbeiten“",
            "help.delete.title": "So löschst du eine Meditation",
            "help.delete.subtitle": "Nach links wischen, dann „Löschen“"
        ]
        for (key, text) in agreed {
            XCTAssertEqual(try self.text("guided_meditations.\(key)", language: "de"), text, key)
        }
    }

    func testEachGuideLeadsOnWithItsOwnButton() {
        XCTAssertEqual(ImportGuide.allCases.map(\.openButtonKey), [
            "guided_meditations.guide.openFiles",
            "guided_meditations.guide.openWebsite",
            "guided_meditations.guide.openPodcast"
        ])
    }

    func testOnlyThePodcastGuideCarriesTheNoteAboutSingleEpisodes() {
        XCTAssertEqual(ImportGuide.allCases.filter { $0.noteKey != nil }, [.podcast])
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

    /// Die Anleitung, wie die App sie zusammensetzt.
    private func guide(_ guide: ImportGuide, language: String) throws -> Guide {
        try Guide(
            title: self.text(guide.titleKey, language: language),
            intro: self.text(guide.introKey, language: language),
            steps: guide.steps.map { step in
                try Step(
                    title: self.text(step.titleKey, language: language),
                    body: self.text(step.bodyKey, language: language)
                )
            }
        )
    }

    private func text(_ key: String, language: String) throws -> String {
        try XCTUnwrap(self.appTexts(language: language)[key], "\(language): \(key)")
    }

    /// Text der App, wie ihn die Anleitungen zitieren: in den Anfuehrungszeichen der Sprache.
    private func quotedAppText(_ key: String, language: String) throws -> String {
        let text = try self.text(key, language: language)
        return language == "de" ? "„\(text)“" : "“\(text)”"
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
