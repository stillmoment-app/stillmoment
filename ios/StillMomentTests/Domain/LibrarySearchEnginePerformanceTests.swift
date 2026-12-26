//
//  LibrarySearchEnginePerformanceTests.swift
//  Still Moment
//
//  Die Suche im gesprochenen Text bleibt bei grosser Bibliothek fluessig (ios-067).
//

import XCTest
@testable import StillMoment

final class LibrarySearchEnginePerformanceTests: XCTestCase {
    // MARK: Internal

    override func setUp() {
        super.setUp()
        // 300 Meditationen mit je rund 50 KB gesprochenem Text. Der Felsen kommt in jeder erst
        // ganz am Ende vor: fuer Treffer und Ausschnitt muss der ganze Text durchgesehen werden.
        let spokenText = SpokenText(Self.spokenText(ending: "Stell dir zum Schluss einen Felsen, am Meer vor."))
        XCTAssertGreaterThanOrEqual(spokenText.original.utf8.count, 50000)

        self.meditations = (0..<Self.librarySize).map { index in
            GuidedMeditation(
                id: UUID(),
                localFilePath: "test.mp3",
                fileName: "test.mp3",
                duration: 1800,
                teacher: "Lehrerin \(index)",
                name: "Meditation \(index)",
                dateAdded: Date(timeIntervalSince1970: TimeInterval(index))
            )
        }
        var spokenTexts: [UUID: SpokenText] = [:]
        for meditation in self.meditations {
            spokenTexts[meditation.id] = spokenText
        }
        self.transcripts = TranscriptSnapshot(spokenTexts: spokenTexts)
    }

    override func tearDown() {
        self.meditations = []
        self.transcripts = .empty
        super.tearDown()
    }

    func testASearchThatHitsEverySpokenTextStaysFluidInALargeLibrary() {
        // Given — der teuerste Fall: der Begriff steht in allen 300 Texten ganz am Ende, anders
        // geschrieben als eingegeben; jeder Treffer bekommt seinen Ausschnitt.

        // When
        let start = Date()
        let hits = self.search("felsen-am")
        let seconds = Date().timeIntervalSince(start)

        // Then — 300 Treffer, jeder mit Ausschnitt
        XCTAssertEqual(hits.count, Self.librarySize)
        XCTAssertEqual(hits.compactMap(\.snippet).count, Self.librarySize)
        XCTAssertEqual(hits.first?.snippet, "… dir zum Schluss einen Felsen, am Meer vor.")
        XCTAssertLessThan(seconds, Self.bound, "took \(seconds) s")
    }

    func testASearchWithoutAnyHitStaysFluidInALargeLibrary() {
        // When — alle 300 Texte werden ganz durchgesehen, keiner trifft
        let start = Date()
        let hits = self.search("wolkenkratzer")
        let seconds = Date().timeIntervalSince(start)

        // Then
        XCTAssertTrue(hits.isEmpty)
        XCTAssertLessThan(seconds, Self.bound, "took \(seconds) s")
    }

    // MARK: Private

    private static let librarySize = 300
    /// Sekunden, die ein Suchlauf hoechstens brauchen darf. Gemessen im Simulator (Debug):
    /// 0,04 s mit Treffern in allen Texten, 0,015 s ohne Treffer. Die Grenze laesst einer
    /// langsamen CI-Maschine das Zehnfache und faengt trotzdem ab, wenn je Treffer wieder ein
    /// ganzer Text durchsucht oder gefaltet wird (das kostete 1,9 s).
    private static let bound: TimeInterval = 0.5

    private var meditations: [GuidedMeditation] = []
    private var transcripts: TranscriptSnapshot = .empty

    /// Rund 50 KB Anleitung mit eigenem Schluss.
    private static func spokenText(ending: String) -> String {
        let sentence = "Spüre deinen Atem, wie er ruhig kommt und geht, und lass jeden Gedanken weiterziehen. "
        return String(repeating: sentence, count: 600) + ending
    }

    private func search(_ query: String) -> [LibrarySearchHit] {
        LibrarySearchEngine.search(meditations: self.meditations, query: query, transcripts: self.transcripts)
    }
}
