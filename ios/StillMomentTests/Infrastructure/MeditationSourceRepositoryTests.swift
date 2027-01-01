//
//  MeditationSourceRepositoryTests.swift
//  Still Moment
//
//  Tests for the JSON-driven catalog of recommended sources.
//

import XCTest
@testable import StillMoment

final class MeditationSourceRepositoryTests: XCTestCase {
    // MARK: Internal

    // MARK: - Decoding

    func testDeCatalogHasExpectedEntries() throws {
        let catalog = try MeditationSourceRepository.decodeCatalog(from: Data(self.validJSON.utf8))
        XCTAssertEqual(catalog.sourcesByLanguage["de"]?.count, 2)
    }

    func testEnCatalogHasExpectedEntries() throws {
        let catalog = try MeditationSourceRepository.decodeCatalog(from: Data(self.validJSON.utf8))
        XCTAssertEqual(catalog.sourcesByLanguage["en"]?.count, 1)
    }

    func testEntryWithOfferPreservesIt() throws {
        let catalog = try MeditationSourceRepository.decodeCatalog(from: Data(self.validJSON.utf8))
        let mangold = catalog.sourcesByLanguage["de"]?.first { $0.id == "mangold" }
        XCTAssertEqual(mangold?.name, "Jörg Mangold")
        XCTAssertEqual(mangold?.offer, "Achtsamkeit & Selbstmitgefühl")
    }

    func testNullOfferBecomesNilInDomain() throws {
        let catalog = try MeditationSourceRepository.decodeCatalog(from: Data(self.validJSON.utf8))
        let braehler = catalog.sourcesByLanguage["de"]?.first { $0.id == "braehler" }
        XCTAssertNotNil(braehler)
        XCTAssertNil(braehler?.offer)
    }

    func testBlankOfferBecomesNilInDomain() throws {
        let json = """
            {
              "en": [
                {
                  "id": "x",
                  "name": "X",
                  "offer": "   ",
                  "description": "d",
                  "host": "h",
                  "url": "https://example.com/",
                  "guide": "website"
                }
              ]
            }
            """
        let catalog = try MeditationSourceRepository.decodeCatalog(from: Data(json.utf8))
        XCTAssertNil(catalog.sourcesByLanguage["en"]?.first?.offer)
    }

    func testNonHttpUrlIsRejected() throws {
        let json = """
            {
              "en": [
                {
                  "id": "bad",
                  "name": "Bad",
                  "offer": null,
                  "description": "d",
                  "host": "h",
                  "url": "javascript:alert(1)",
                  "guide": "website"
                },
                {
                  "id": "good",
                  "name": "Good",
                  "offer": null,
                  "description": "d",
                  "host": "h",
                  "url": "https://example.com/",
                  "guide": "website"
                }
              ]
            }
            """
        let catalog = try MeditationSourceRepository.decodeCatalog(from: Data(json.utf8))
        XCTAssertEqual(catalog.sourcesByLanguage["en"]?.map(\.id), ["good"])
    }

    func testSourceWithoutGuideForSourcesIsLeftOut() throws {
        let json = """
            {
              "en": [
                { "id": "none", "name": "N", "description": "d", "host": "h", "url": "https://example.com/" },
                {
                  "id": "unknown", "name": "N", "description": "d", "host": "h", "url": "https://example.com/",
                  "guide": "radio"
                },
                {
                  "id": "files", "name": "N", "description": "d", "host": "h", "url": "https://example.com/",
                  "guide": "files"
                },
                {
                  "id": "good", "name": "N", "description": "d", "host": "h", "url": "https://example.com/",
                  "guide": "podcast"
                }
              ]
            }
            """
        let catalog = try MeditationSourceRepository.decodeCatalog(from: Data(json.utf8))
        XCTAssertEqual(catalog.sourcesByLanguage["en"]?.map(\.id), ["good"])
    }

    func testParsedEntriesExposeAllFields() throws {
        let catalog = try MeditationSourceRepository.decodeCatalog(from: Data(self.validJSON.utf8))
        let tara = try XCTUnwrap(catalog.sourcesByLanguage["en"]?.first)
        XCTAssertEqual(tara.name, "Tara Brach")
        XCTAssertEqual(tara.description, "Guided meditations, RAIN practice.")
        XCTAssertEqual(tara.host, "tarabrach.com")
        XCTAssertEqual(tara.url.absoluteString, "https://example.com/tara")
        XCTAssertEqual(tara.guide, .website)
        XCTAssertFalse(tara.isGoodStart)
    }

    // MARK: - Shipped catalog (meditation_sources.json in the app bundle)

    func testShippedCatalogOffersFiveGermanAndFourEnglishSourcesInOrder() {
        let catalog = MeditationSourceRepository(bundle: .main).catalog()

        XCTAssertEqual(
            catalog.sourcesByLanguage["de"]?.map(\.name),
            ["Melissa Gein", "Kirsten Tofahrn", "Christine Brähler", "Jörg Mangold", "UCLA Mindful"]
        )
        XCTAssertEqual(
            catalog.sourcesByLanguage["en"]?.map(\.name),
            ["Audio Dharma", "Tara Brach", "UCLA Mindful", "Free Mindfulness Project"]
        )
    }

    func testShippedCatalogNamesTheOfferOnlyWhereItHasItsOwnName() {
        let sources = self.shippedSources()
        let offers = Dictionary(uniqueKeysWithValues: sources.map { ($0.id, $0.offer) })

        XCTAssertEqual(offers["koeln"], "Zentrum für Achtsamkeit Köln")
        XCTAssertEqual(offers["braehler"], .some(nil))
        XCTAssertEqual(offers["mangold"], "Achtsamkeit & Selbstmitgefühl")
        XCTAssertEqual(offers["gein"], "Podcast \u{201E}Einfach meditieren\u{201C}")
        XCTAssertEqual(offers["tara-brach"], .some(nil))
        XCTAssertEqual(offers["audio-dharma"], "Insight Meditation Center")
        XCTAssertEqual(offers["ucla-mindful"], "UCLA Health")
        XCTAssertEqual(offers["ucla-mindful-de"], "UCLA Health")
        XCTAssertEqual(offers["free-mindfulness"], .some(nil))
    }

    func testMelissaGeinLeadsToHerPodcastInApplePodcasts() throws {
        let gein = try XCTUnwrap(self.shippedSources().first { $0.name == "Melissa Gein" })

        XCTAssertEqual(
            gein.url.absoluteString,
            "https://podcasts.apple.com/de/podcast/einfach-meditieren-einfach-achtsam-leben/id1588419775"
        )
        XCTAssertEqual(gein.host, "podcasts.apple.com")
    }

    func testNoShippedDescriptionNamesThePersonWithVon() {
        for source in self.shippedSources() {
            XCTAssertFalse(source.description.contains("Von "), "\(source.id): \(source.description)")
        }
    }

    func testShippedGermanDescriptionsUsePlainLanguage() {
        XCTAssertEqual(self.shippedDescriptions(language: "de"), [
            "Kirsten Tofahrn": "Kurze Übungen für den Einstieg und für den Alltag. Auch aus dem MBSR-Kurs.",
            "Christine Brähler": "Meditationen für mehr Freundlichkeit mit dir selbst.",
            "Jörg Mangold": "Achtsamkeit und Selbstmitgefühl, von kurz bis lang. Auch aus dem MBSR-Kurs.",
            "Melissa Gein": "Großes Archiv mit kurzen und langen Übungen, auch zur Entspannung.",
            "UCLA Mindful": "Atem, Body-Scan, liebevolle Güte. "
                + "Englische Seite — die deutschen Aufnahmen stehen unter „German“."
        ])
    }

    func testShippedEnglishDescriptionsAreUnchanged() {
        XCTAssertEqual(self.shippedDescriptions(language: "en"), [
            "Audio Dharma": "Guided meditations library, multiple teachers. Vipassana tradition.",
            "Tara Brach": "Guided meditations, RAIN practice. Compassion, presence, sleep.",
            "UCLA Mindful": "Research-based mindfulness. Available in many languages.",
            "Free Mindfulness Project": "Body scans, breathing, sitting meditations. Creative-commons licensed."
        ])
    }

    // MARK: - Recommendations (shared-152)

    func testUCLAMindfulLeadsToItsMeditationsInBothLanguages() {
        let addresses = Dictionary(uniqueKeysWithValues: self.shippedSources()
            .filter { $0.name == "UCLA Mindful" }
            .map { ($0.id, $0.url.absoluteString) })

        XCTAssertEqual(addresses, [
            "ucla-mindful-de": "https://www.uclahealth.org/uclamindful/guided-meditations",
            "ucla-mindful": "https://www.uclahealth.org/uclamindful/free-guided-meditations"
        ])
    }

    func testEveryShippedSourceCanBeToldApart() {
        let ids = self.shippedSources().map(\.id)

        XCTAssertEqual(ids.count, 9)
        XCTAssertEqual(Set(ids).count, ids.count, "\(ids)")
    }

    func testOnlyMelissaGeinIsExplainedAsAPodcast() {
        let podcasts = self.shippedSources().filter { $0.guide == .podcast }.map(\.name)

        XCTAssertEqual(podcasts, ["Melissa Gein"])
        XCTAssertTrue(self.shippedSources().allSatisfy { $0.guide != .files })
    }

    func testOnlyMelissaGeinIsAGoodStart() {
        XCTAssertEqual(self.shippedSources().filter(\.isGoodStart).map(\.name), ["Melissa Gein"])
    }

    // MARK: Private

    private let validJSON = """
        {
          "de": [
            {
              "id": "mangold",
              "name": "Jörg Mangold",
              "offer": "Achtsamkeit & Selbstmitgefühl",
              "description": "MBSR, MSC, Körperscans.",
              "host": "example.de",
              "url": "https://example.de/mangold",
              "guide": "website"
            },
            {
              "id": "braehler",
              "name": "Christine Brähler",
              "offer": null,
              "description": "Selbstmitgefühl mit Tiefe.",
              "host": "example.de",
              "url": "https://example.de/braehler",
              "guide": "website"
            }
          ],
          "en": [
            {
              "id": "tara-brach",
              "name": "Tara Brach",
              "offer": null,
              "description": "Guided meditations, RAIN practice.",
              "host": "tarabrach.com",
              "url": "https://example.com/tara",
              "guide": "website"
            }
          ]
        }
        """

    private func shippedSources() -> [MeditationSource] {
        MeditationSourceRepository(bundle: .main).catalog().sourcesByLanguage.values.flatMap { $0 }
    }

    private func shippedDescriptions(language: String) -> [String: String] {
        let sources = MeditationSourceRepository(bundle: .main).catalog().sourcesByLanguage[language] ?? []
        return Dictionary(uniqueKeysWithValues: sources.map { ($0.name, $0.description) })
    }
}
