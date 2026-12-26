//
//  LibrarySearchEngineSpokenTextTests.swift
//  Still Moment
//
//  Tests fuer die Suche im gesprochenen Text der Bibliothek (ios-067).
//

import XCTest
@testable import StillMoment

final class LibrarySearchEngineSpokenTextTests: XCTestCase {
    // MARK: - Treffer im gesprochenen Text

    func testWordSpokenOnlyInTheMeditationFindsIt() {
        // Given
        let spoken = self.makeMeditation(name: "Abendruhe", teacher: "Tara Brach")
        let other = self.makeMeditation(name: "Body Scan", teacher: "Jon Kabat-Zinn")
        let transcripts = self.transcripts([spoken: "Stell dir einen Felsen am Meer vor"])

        // When
        let hits = LibrarySearchEngine.search(meditations: [spoken, other], query: "felsen", transcripts: transcripts)

        // Then
        XCTAssertEqual(hits.map(\.meditation.id), [spoken.id])
    }

    func testSpokenTextIgnoresCaseAndDiacritics() {
        // Given
        let umlautSpoken = self.makeMeditation(name: "Abendruhe", teacher: "Tara Brach")
        let plainSpoken = self.makeMeditation(name: "Morgenlicht", teacher: "Jon Kabat-Zinn")
        let transcripts = self.transcripts([
            umlautSpoken: "Die Übung beginnt jetzt",
            plainSpoken: "die ubung endet hier"
        ])

        // When
        let upperCaseWithoutUmlaut = LibrarySearchEngine.search(
            meditations: [umlautSpoken, plainSpoken],
            query: "UBUNG",
            transcripts: transcripts
        )
        let withUmlaut = LibrarySearchEngine.search(
            meditations: [umlautSpoken, plainSpoken],
            query: "übung",
            transcripts: transcripts
        )

        // Then
        XCTAssertEqual(Set(upperCaseWithoutUmlaut.map(\.meditation.id)), [umlautSpoken.id, plainSpoken.id])
        XCTAssertEqual(Set(withUmlaut.map(\.meditation.id)), [umlautSpoken.id, plainSpoken.id])
    }

    // MARK: - Mehrere Suchbegriffe

    func testTermsMayMatchInTitleTeacherAndSpokenText() {
        // Given — "abend" im Titel, "tara" im Lehrer, "felsen" nur gesprochen
        let meditation = self.makeMeditation(name: "Abendruhe", teacher: "Tara Brach")
        let transcripts = self.transcripts([meditation: "Stell dir einen Felsen am Meer vor"])

        // When
        let hits = LibrarySearchEngine.search(
            meditations: [meditation],
            query: "abend tara felsen",
            transcripts: transcripts
        )

        // Then
        XCTAssertEqual(hits.map(\.meditation.id), [meditation.id])
    }

    func testEveryTermMustMatchSomewhere() {
        // Given — "wolke" kommt nirgends vor
        let meditation = self.makeMeditation(name: "Abendruhe", teacher: "Tara Brach")
        let transcripts = self.transcripts([meditation: "Stell dir einen Felsen am Meer vor"])

        // When
        let hits = LibrarySearchEngine.search(
            meditations: [meditation],
            query: "tara felsen wolke",
            transcripts: transcripts
        )

        // Then
        XCTAssertTrue(hits.isEmpty)
    }

    // MARK: - Rangfolge

    func testSpokenTextHitsRankBelowAllTitleAndTeacherHits() {
        // Given — der schwaechste Treffer ohne gesprochenen Text (mitten im Lehrernamen)
        // gegen den staerksten im gesprochenen Text (Wortanfang, zudem neuer).
        let teacherMidWord = self.makeMeditation(name: "Wave", teacher: "Tatiana Brach", dateAdded: Self.older)
        let spokenWordStart = self.makeMeditation(name: "Body Scan", teacher: "Jon", dateAdded: Self.newer)
        let transcripts = self.transcripts([spokenWordStart: "Die Anatomie des Atems"])

        // When
        let hits = LibrarySearchEngine.search(
            meditations: [spokenWordStart, teacherMidWord],
            query: "ana",
            transcripts: transcripts
        )

        // Then
        XCTAssertEqual(hits.map(\.meditation.id), [teacherMidWord.id, spokenWordStart.id])
    }

    func testWordStartInSpokenTextRanksAboveHitInsideAWord() {
        // Given
        let wordStart = self.makeMeditation(name: "Abendruhe", teacher: "Jon", dateAdded: Self.older)
        let insideWord = self.makeMeditation(name: "Morgenlicht", teacher: "Jon", dateAdded: Self.newer)
        let transcripts = self.transcripts([
            wordStart: "Wir atmen ruhig weiter",
            insideWord: "Beim Ausatmen loslassen"
        ])

        // When
        let hits = LibrarySearchEngine.search(
            meditations: [insideWord, wordStart],
            query: "atme",
            transcripts: transcripts
        )

        // Then
        XCTAssertEqual(hits.map(\.meditation.id), [wordStart.id, insideWord.id])
    }

    func testWordAfterPunctuationCountsAsWordStart() {
        // Given
        let afterQuote = self.makeMeditation(name: "Abendruhe", teacher: "Jon", dateAdded: Self.older)
        let insideWord = self.makeMeditation(name: "Morgenlicht", teacher: "Jon", dateAdded: Self.newer)
        let transcripts = self.transcripts([
            afterQuote: "Sag dir leise: „Atme.“",
            insideWord: "Beim Ausatmen loslassen"
        ])

        // When
        let hits = LibrarySearchEngine.search(
            meditations: [insideWord, afterQuote],
            query: "atme",
            transcripts: transcripts
        )

        // Then
        XCTAssertEqual(hits.map(\.meditation.id), [afterQuote.id, insideWord.id])
    }

    func testHitThatNeedsSpokenTextRanksBelowHitInTitleAndTeacherAlone() {
        // Given — beide treffen "tara" im Lehrer; nur eine braucht fuer "felsen" den gesprochenen Text.
        let needsSpokenText = self.makeMeditation(name: "Abendruhe", teacher: "Tara Brach", dateAdded: Self.newer)
        let titleAndTeacher = self.makeMeditation(name: "Der Felsen", teacher: "Tara Brach", dateAdded: Self.older)
        let transcripts = self.transcripts([needsSpokenText: "Stell dir einen Felsen am Meer vor"])

        // When
        let hits = LibrarySearchEngine.search(
            meditations: [needsSpokenText, titleAndTeacher],
            query: "tara felsen",
            transcripts: transcripts
        )

        // Then
        XCTAssertEqual(hits.map(\.meditation.id), [titleAndTeacher.id, needsSpokenText.id])
    }

    // MARK: - Ausschnitt

    func testHitInSpokenTextShowsFewWordsAroundTheFirstOccurrence() {
        // Given
        let meditation = self.makeMeditation(name: "Abendruhe", teacher: "Tara Brach")
        let transcripts = self.transcripts([meditation: Self.guidance])

        // When
        let hits = LibrarySearchEngine.search(meditations: [meditation], query: "felsen", transcripts: transcripts)

        // Then — vier Woerter davor, acht danach, Zeilenumbruch und Mehrfach-Leerzeichen geglaettet
        XCTAssertEqual(
            hits.map(\.snippet),
            ["… Augen. Stell dir einen Felsen am Meer vor, die Wellen kommen und gehen, …"]
        )
    }

    func testSnippetAtTheBeginningOfTheTextHasNoLeadingEllipsis() {
        let meditation = self.makeMeditation(name: "Abendruhe", teacher: "Tara Brach")
        let transcripts = self.transcripts([meditation: Self.guidance])

        let hits = LibrarySearchEngine.search(meditations: [meditation], query: "bequem", transcripts: transcripts)

        XCTAssertEqual(hits.map(\.snippet), ["Setz dich bequem hin und schließe die Augen. Stell dir einen …"])
    }

    func testSnippetAtTheEndOfTheTextHasNoTrailingEllipsis() {
        let meditation = self.makeMeditation(name: "Abendruhe", teacher: "Tara Brach")
        let transcripts = self.transcripts([meditation: Self.guidance])

        let hits = LibrarySearchEngine.search(meditations: [meditation], query: "bleibt", transcripts: transcripts)

        XCTAssertEqual(hits.map(\.snippet), ["… aufs Neue. Der Felsen bleibt."])
    }

    func testShortSpokenTextIsShownWhole() {
        let meditation = self.makeMeditation(name: "Abendruhe", teacher: "Tara Brach")
        let transcripts = self.transcripts([meditation: "Die Übung beginnt"])

        let hits = LibrarySearchEngine.search(meditations: [meditation], query: "ubung", transcripts: transcripts)

        XCTAssertEqual(hits.map(\.snippet), ["Die Übung beginnt"])
    }

    func testSnippetSurroundsTheFirstTermThatNeedsTheSpokenText() {
        // Given — "tara" steht im Lehrer, erst "wellen" braucht den gesprochenen Text
        let meditation = self.makeMeditation(name: "Abendruhe", teacher: "Tara Brach")
        let transcripts = self.transcripts([meditation: Self.guidance])

        // When
        let hits = LibrarySearchEngine.search(
            meditations: [meditation],
            query: "tara wellen felsen",
            transcripts: transcripts
        )

        // Then
        XCTAssertEqual(
            hits.map(\.snippet),
            ["… am Meer vor, die Wellen kommen und gehen, ruhig und gleichmäßig, immer wieder …"]
        )
    }

    func testNoSnippetWhenTitleAndTeacherAloneSatisfyTheSearch() {
        // Given — "felsen" wird auch gesprochen, aber der Titel genuegt
        let meditation = self.makeMeditation(name: "Der Felsen", teacher: "Tara Brach")
        let transcripts = self.transcripts([meditation: Self.guidance])

        // When
        let hits = LibrarySearchEngine.search(
            meditations: [meditation],
            query: "tara felsen",
            transcripts: transcripts
        )

        // Then
        XCTAssertEqual(hits.map(\.meditation.id), [meditation.id])
        XCTAssertEqual(hits.map(\.snippet), [nil])
    }

    // MARK: - Ausschnitt folgt der Suchfassung

    func testTermWithPunctuationAttachedStillGetsItsSnippet() {
        // Given — der Suchbegriff wurde mit Komma eingegeben, gesprochen steht dort keins
        let meditation = self.makeMeditation(name: "Abendruhe", teacher: "Tara Brach")
        let transcripts = self.transcripts([meditation: "Der Felsen bleibt"])

        // When
        let hits = LibrarySearchEngine.search(meditations: [meditation], query: "felsen,", transcripts: transcripts)

        // Then
        XCTAssertEqual(hits.map(\.snippet), ["Der Felsen bleibt"])
    }

    func testTermJoinedByAHyphenGetsTheSnippetWhereItsWordsAreSpokenTogether() {
        // Given — "Atem" faellt frueh allein, "Atem Übung" erst spaeter
        let meditation = self.makeMeditation(name: "Abendruhe", teacher: "Tara Brach")
        let transcripts = self.transcripts([meditation: Self.breathing])

        // When
        let hits = LibrarySearchEngine.search(
            meditations: [meditation],
            query: "atem-übung",
            transcripts: transcripts
        )

        // Then — der Ausschnitt liegt um die Stelle, an der beide Woerter aufeinander folgen
        XCTAssertEqual(
            hits.map(\.snippet),
            ["… beginnen jetzt mit einer Atem Übung im Sitzen und lassen die Schultern sinken."]
        )
    }

    func testTermSpokenWithAHyphenIsFoundByItsWordsTypedWithOne() {
        let meditation = self.makeMeditation(name: "Abendruhe", teacher: "Tara Brach")
        let transcripts = self.transcripts([meditation: "Eine kleine Atem-Übung zum Einschlafen"])

        let hits = LibrarySearchEngine.search(
            meditations: [meditation],
            query: "ATEM-UBUNG",
            transcripts: transcripts
        )

        XCTAssertEqual(hits.map(\.snippet), ["Eine kleine Atem-Übung zum Einschlafen"])
    }

    func testApostropheTypedDifferentlyThanRecognizedStillGetsItsSnippet() {
        // Given — die Erkennung schreibt ein typografisches Apostroph, die Tastatur ein gerades
        let meditation = self.makeMeditation(name: "Evening", teacher: "Tara Brach")
        let transcripts = self.transcripts([meditation: "You don’t have to change anything"])

        // When
        let hits = LibrarySearchEngine.search(meditations: [meditation], query: "don't", transcripts: transcripts)

        // Then
        XCTAssertEqual(hits.map(\.snippet), ["You don’t have to change anything"])
    }

    func testEveryHitThatNeedsTheSpokenTextHasASnippet() {
        // Given — Eingaben, deren Schreibweise vom gesprochenen Text abweicht
        let meditation = self.makeMeditation(name: "Abendruhe", teacher: "Tara Brach")
        let transcripts = self.transcripts([
            meditation: "Geh die Straße entlang – atme (ruhig) weiter; zähl 1,5 Atemzüge. Don’t stop!"
        ])
        let queries = ["strasse", "straße", "(ruhig)", "weiter;", "1,5", "atemzuge.", "don't", "stop!", "–atme", "zah"]

        for query in queries {
            // When
            let hits = LibrarySearchEngine.search(meditations: [meditation], query: query, transcripts: transcripts)

            // Then
            XCTAssertEqual(hits.count, 1, "no hit for \(query)")
            XCTAssertNotNil(hits.first?.snippet, "hit without snippet for \(query)")
        }
    }

    // MARK: - Hervorhebung im Ausschnitt

    func testSnippetHighlightsTheSpokenWordWhenTheTermWasTypedWithPunctuation() {
        let snippet = "… einen Felsen am Meer vor, …"

        let highlighted = self.highlighted(in: snippet, query: "felsen,")

        XCTAssertEqual(highlighted, ["Felsen"])
    }

    func testSnippetHighlightsWordsOfAHyphenatedTermWhereTheyAreSpokenTogether() {
        // Given — "Atem" steht auch allein im Ausschnitt
        let snippet = "Dein Atem kommt. Wir beginnen mit einer Atem Übung im Sitzen"

        let highlighted = self.highlighted(in: snippet, query: "atem-übung")

        XCTAssertEqual(highlighted, ["Atem Übung"])
    }

    func testSnippetHighlightsAWordWhoseApostropheWasTypedDifferently() {
        // Given — ein einzelnes "t" irgendwo im Ausschnitt gehoert nicht zum Begriff
        let snippet = "You don’t have to change anything"

        let highlighted = self.highlighted(in: snippet, query: "don't")

        XCTAssertEqual(highlighted, ["don’t"])
    }

    func testSnippetHighlightsEveryTermAndEveryOccurrence() {
        let snippet = "… Der Felsen bleibt, die Wellen gehen, der Felsen ruht."

        let highlighted = self.highlighted(in: snippet, query: "FELS wellen")

        XCTAssertEqual(highlighted, ["Fels", "Wellen", "Fels"])
    }

    // MARK: - Helpers

    /// "Felsen" kommt zweimal vor; die erste Fundstelle zaehlt.
    private static let guidance = """
        Setz dich bequem hin und schließe die Augen. Stell dir einen Felsen am Meer vor,
        die Wellen kommen   und gehen, ruhig und gleichmäßig, immer wieder aufs Neue. Der Felsen bleibt.
        """

    /// "Atem" kommt frueh allein vor, "Atem Übung" erst danach.
    private static let breathing = """
        Dein Atem kommt und geht ganz von selbst, du musst nichts dafür tun. Wir beginnen jetzt
        mit einer Atem Übung im Sitzen und lassen die Schultern sinken.
        """

    private static let older = Date(timeIntervalSince1970: 1000)
    private static let newer = Date(timeIntervalSince1970: 2000)

    private func highlighted(in snippet: String, query: String) -> [String] {
        LibrarySearchEngine.snippetHighlightRanges(in: snippet, query: query).map { String(snippet[$0]) }
    }

    private func transcripts(_ texts: KeyValuePairs<GuidedMeditation, String>) -> TranscriptSnapshot {
        var spokenTexts: [UUID: SpokenText] = [:]
        for (meditation, text) in texts {
            spokenTexts[meditation.id] = SpokenText(text)
        }
        return TranscriptSnapshot(spokenTexts: spokenTexts)
    }

    private func makeMeditation(
        name: String,
        teacher: String,
        dateAdded: Date = Date(timeIntervalSince1970: 1000)
    ) -> GuidedMeditation {
        GuidedMeditation(
            id: UUID(),
            localFilePath: "test.mp3",
            fileName: "test.mp3",
            duration: 600,
            teacher: teacher,
            name: name,
            dateAdded: dateAdded
        )
    }
}
