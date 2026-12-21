//
//  MeditationTranscriptProviderTests+Failures.swift
//  Still Moment
//
//  ios-067: Fehlversuche, Aufgeben, Ueberspringen, "nicht jetzt" und der Rueckfall.
//

import Combine
import XCTest
@testable import StillMoment

extension MeditationTranscriptProviderTests {
    // MARK: - Fehlversuche

    func testAFailedMeditationIsNotTriedAgainInTheSameSession() async {
        // Given — the newest meditation fails, e.g. because of a passing problem
        let broken = self.makeMeditation("broken.mp3", addedAt: 3)
        let fine = self.makeMeditation("fine.mp3", addedAt: 2)
        let later = self.makeMeditation("later.mp3", addedAt: 1)
        self.sut.keepTranscribed([broken, fine])
        await self.waitForRun(1)
        self.engine.fail()

        // When — the queue moves on, and the library is reported again in the same session
        await self.waitForRun(2)
        self.engine.finish()
        await self.waitUntil("fine recognized") { self.snapshot.spokenTexts[fine.id] != nil }
        self.sut.keepTranscribed([broken, fine, later])

        // Then — the failed one waits for a later session, although it would come first
        await self.waitForRun(3)
        XCTAssertEqual(self.engine.calls.map(\.fileName), ["broken.mp3", "fine.mp3", "later.mp3"])
        XCTAssertEqual(self.snapshot.states[broken.id], .open(attempts: 1))
    }

    func testAfterThreeFailedAttemptsTheAppGivesUpForThatMeditation() async {
        // Given — a meditation the engine cannot read
        let broken = self.makeMeditation("broken.mp3", addedAt: 2)

        // When — recognition fails in three app sessions, once in each
        await self.failOnce(broken, expecting: .open(attempts: 1))
        self.startProvider()
        await self.failOnce(broken, expecting: .open(attempts: 2))
        self.startProvider()
        await self.failOnce(broken, expecting: .failed)

        // Then — the broken one is given up and has no text
        XCTAssertEqual(self.engine.calls.map(\.fileName), ["broken.mp3", "broken.mp3", "broken.mp3"])
        XCTAssertNil(self.snapshot.spokenTexts[broken.id])
    }

    func testAGivenUpMeditationIsNotTriedAgainAfterRestart() async {
        // Given — the app gave up on a meditation
        let broken = self.makeMeditation("broken.mp3", addedAt: 2)
        await self.failOnce(broken, expecting: .open(attempts: 1))
        self.startProvider()
        await self.failOnce(broken, expecting: .open(attempts: 2))
        self.startProvider()
        await self.failOnce(broken, expecting: .failed)

        // When — the app starts again and the library is caught up
        self.startProvider()
        self.sut.keepTranscribed([broken, self.makeMeditation("fine.mp3", addedAt: 1)])

        // Then — the next job skips the broken one
        await self.waitForRun(4)
        XCTAssertEqual(self.engine.calls.last?.fileName, "fine.mp3")
        XCTAssertEqual(self.snapshot.states[broken.id], .failed)
    }

    func testFailedAttemptsAreRememberedAcrossRestarts() async {
        // Given — one failed attempt
        let meditation = self.makeMeditation()
        await self.failOnce(meditation, expecting: .open(attempts: 1))

        // When — the app starts again and the next attempt is cancelled because the user leaves the app
        self.startProvider()
        await self.waitUntil("attempt remembered") { self.snapshot.states[meditation.id] == .open(attempts: 1) }
        let runsBefore = self.engine.calls.count
        self.sut.keepTranscribed([meditation])
        await self.waitForRun(runsBefore + 1)
        self.conditions.change(to: MockDeviceConditionsProvider.inBackground)
        await self.waitUntil("retry cancelled") { self.engine.runsInProgress == 0 }
        self.startProvider()

        // Then — the count is still one, the cancelled attempt did not add to it
        await self.waitUntil("attempt remembered") { self.snapshot.states[meditation.id] == .open(attempts: 1) }
    }

    // MARK: - Nicht jetzt

    func testAMissingLanguageModelIsNotAFailedAttempt() async {
        // Given
        let meditation = self.makeMeditation()

        // When — the language model is not available on four occasions, more often than
        // failed attempts are allowed
        for run in 1...4 {
            self.sut.keepTranscribed([meditation])
            await self.waitForRun(run)
            self.engine.fail(with: TranscriptionError.languageModelUnavailable)
        }

        // Then — the meditation is still open and recognized at the next occasion
        self.sut.keepTranscribed([meditation])
        await self.waitForRun(5)
        XCTAssertNil(self.snapshot.states[meditation.id])
        self.engine.finish(text: "Endlich erkannt")
        await self.waitUntil("spoken text published") { self.snapshot.spokenTexts[meditation.id] != nil }
    }

    func testACancelledJobIsNotAFailedAttempt() async {
        // Given
        let meditation = self.makeMeditation()
        self.sut.keepTranscribed([meditation])

        // When — leaving the app cancels the job four times
        for run in 1...4 {
            await self.waitForRun(run)
            self.conditions.change(to: MockDeviceConditionsProvider.inBackground)
            await self.waitUntil("run cancelled") { self.engine.runsInProgress == 0 }
            self.conditions.change(to: MockDeviceConditionsProvider.favourable)
        }

        // Then — it is simply tried again
        await self.waitForRun(5)
        XCTAssertNil(self.snapshot.states[meditation.id])
        self.engine.finish(text: "Endlich erkannt")
        await self.waitUntil("spoken text published") { self.snapshot.spokenTexts[meditation.id] != nil }
    }

    // MARK: - Ueberspringen und Loeschen

    func testAMeditationWithoutAudioFileIsSkipped() async {
        // Given — a meditation whose audio file cannot be found, and one that is fine
        let missing = GuidedMeditation(
            fileBookmark: Data(),
            fileName: "missing.mp3",
            duration: 600,
            teacher: "Teacher",
            name: "Missing",
            dateAdded: Date(timeIntervalSince1970: 2)
        )
        let fine = self.makeMeditation("fine.mp3", addedAt: 1)

        // When
        self.sut.keepTranscribed([missing, fine])
        await self.waitForRun(1)

        // Then — the engine never sees the missing one, the queue moves on
        XCTAssertEqual(self.engine.calls.map(\.fileName), ["fine.mp3"])
        XCTAssertEqual(self.snapshot.states[missing.id], .skipped)
    }

    func testRemovingAMeditationWhileItIsRecognizedDiscardsTheResult() async {
        // Given — a meditation is being recognized
        let deleted = self.makeMeditation("deleted.mp3", addedAt: 2)
        let other = self.makeMeditation("other.mp3", addedAt: 1)
        self.sut.keepTranscribed([deleted, other])
        await self.waitForRun(1)

        // When — the user deletes it
        self.sut.remove(id: deleted.id)

        // Then — the queue moves on, and nothing of the deleted one is kept
        await self.waitForRun(2)
        XCTAssertEqual(self.engine.calls.map(\.fileName), ["deleted.mp3", "other.mp3"])
        XCTAssertNil(self.snapshot.states[deleted.id])
        XCTAssertFalse(self.hasStoredFile(for: deleted))
    }

    // MARK: - Rueckfall

    func testWithoutRecognitionStoredTextsStaySearchableAndNothingIsAttempted() async {
        // Given — a text recognized earlier; since then the device cannot recognize any more
        let known = self.makeMeditation("known.mp3")
        await self.recognize(known, text: "Ein Felsen am Meer")
        let queriesBefore = self.engine.availabilityQueries.count
        self.engine.availabilities = [:]
        self.startProvider()
        await self.waitUntil("stored text published") { self.snapshot.spokenTexts[known.id] != nil }

        // When — the library reports a new import, twice
        let imported = self.makeMeditation("imported.mp3")
        self.sut.keepTranscribed([known, imported])
        await self.waitUntil("asked once") { self.engine.availabilityQueries.count == queriesBefore + 2 }
        self.sut.keepTranscribed([known, imported])
        await self.waitUntil("asked twice") { self.engine.availabilityQueries.count == queriesBefore + 4 }

        // Then — the old text is searchable, the import was never handed to the engine
        XCTAssertEqual(self.snapshot.spokenTexts[known.id]?.original, "Ein Felsen am Meer")
        XCTAssertEqual(self.engine.calls.map(\.fileName), ["known.mp3"])
        XCTAssertNil(self.snapshot.states[imported.id])
        XCTAssertFalse(self.hasStoredFile(for: imported))
    }

    func testOnADeviceWithoutRecognitionNothingIsAttemptedAndStoredTextsStaySearchable() async {
        // Given — a text recognized earlier (say, restored from a backup of a newer device)
        let known = self.makeMeditation("known.mp3")
        await self.recognize(known, text: "Ein Felsen am Meer")

        // When — the app runs with the service every device without recognition gets
        let unavailable = TranscriptionServiceSpy(watching: UnavailableTranscriptionService())
        let provider = MeditationTranscriptProvider(
            transcriptionService: unavailable,
            conditionsProvider: self.conditions,
            meditationService: self.meditationService,
            baseDirectory: self.storage.baseDirectory,
            appLanguage: .german
        )
        var snapshot = TranscriptSnapshot.empty
        let events = PassthroughSubject<Void, Never>()
        let subscriptions = [
            provider.snapshotPublisher.sink { published in
                snapshot = published
                events.send()
            },
            unavailable.activity.sink { events.send() }
        ]
        defer { subscriptions.forEach { $0.cancel() } }
        await self.waitUntil("stored text published", on: events) { snapshot.spokenTexts[known.id] != nil }

        // ... and the library reports an import, on two occasions (the second one is only
        // looked at once the first is over and done with)
        let imported = self.makeMeditation("imported.mp3")
        provider.keepTranscribed([known, imported])
        await self.waitUntil("asked once", on: events) { unavailable.availabilityQueries.count == 2 }
        provider.keepTranscribed([known, imported])
        await self.waitUntil("asked twice", on: events) { unavailable.availabilityQueries.count == 4 }

        // Then — the old text is searchable; the import was never handed to the service and
        // left no trace
        XCTAssertEqual(snapshot.spokenTexts[known.id]?.original, "Ein Felsen am Meer")
        XCTAssertEqual(unavailable.transcribedFileNames, [])
        XCTAssertNil(snapshot.states[imported.id])
        XCTAssertFalse(self.hasStoredFile(for: imported))
    }

    // MARK: - Aelteres Format

    func testATextInAnOlderFormatStaysSearchableAndIsRecognizedAgain() async throws {
        // Given — a text stored by an earlier version of the format
        let meditation = self.makeMeditation()
        try self.storeTextInOlderFormat("Alter Text", for: meditation)
        self.startProvider()
        await self.waitUntil("old text published") { self.snapshot.spokenTexts[meditation.id] != nil }
        XCTAssertEqual(self.snapshot.spokenTexts[meditation.id]?.original, "Alter Text")

        // When — the library is caught up
        self.sut.keepTranscribed([meditation])
        await self.waitForRun(1)
        self.engine.finish(text: "Neuer Text")

        // Then — the new text replaces the old one
        await self.waitUntil("new text published") {
            self.snapshot.spokenTexts[meditation.id]?.original == "Neuer Text"
        }
    }

    func testAFailedAttemptNeverReplacesAnOlderText() async throws {
        // Given — a text in an older format whose new recognition fails
        let meditation = self.makeMeditation()
        try self.storeTextInOlderFormat("Alter Text", for: meditation)
        self.startProvider()
        self.sut.keepTranscribed([meditation])
        await self.waitForRun(1)
        self.engine.fail()
        await self.waitUntil("attempt counted") { self.snapshot.states[meditation.id] == .open(attempts: 1) }

        // When — the app starts again
        self.startProvider()

        // Then — the old text is still there
        await self.waitUntil("old text published") { self.snapshot.spokenTexts[meditation.id] != nil }
        XCTAssertEqual(self.snapshot.spokenTexts[meditation.id]?.original, "Alter Text")
    }

    // MARK: - Nicht lesbare Ablage

    func testAStoredFileThatCannotBeReadIsIgnoredAndTheMeditationRecognizedAgain() async throws {
        // Given — files the app cannot make sense of: damaged, and neither text nor attempts
        let damaged = self.makeMeditation("damaged.mp3", addedAt: 2)
        let incomplete = self.makeMeditation("incomplete.mp3", addedAt: 1)
        try self.writeStoredFile("{\"formatVersion\":1,\"transc", for: damaged)
        try self.writeStoredFile("{\"formatVersion\":1}", for: incomplete)
        self.startProvider()

        // When — the library is caught up
        self.sut.keepTranscribed([damaged, incomplete])
        await self.waitForRun(1)
        self.engine.finish(text: "Neu erkannt")
        await self.waitForRun(2)
        self.engine.finish(text: "Auch neu erkannt")

        // Then — both are recognized as if nothing had been stored
        await self.waitUntil("both recognized") { self.snapshot.spokenTexts.count == 2 }
        XCTAssertEqual(self.snapshot.spokenTexts[damaged.id]?.original, "Neu erkannt")
        XCTAssertEqual(self.snapshot.spokenTexts[incomplete.id]?.original, "Auch neu erkannt")
    }

    func testWhatIsStoredIsAReadableVersionedFile() async throws {
        // Given — one meditation is recognized, the recognition of another one fails
        let recognized = self.makeMeditation("recognized.mp3", addedAt: 2)
        let broken = self.makeMeditation("broken.mp3", addedAt: 1)
        self.sut.keepTranscribed([recognized, broken])
        await self.waitForRun(1)
        self.engine.finish(text: "Ein Felsen am Meer", confidence: 0.5)
        await self.waitForRun(2)
        self.engine.fail()
        await self.waitUntil("failed attempt counted") { self.snapshot.states[broken.id] == .open(attempts: 1) }

        // Then — a text is a complete transcript, a failed attempt is only a count
        let text = try XCTUnwrap(self.storedJSON(for: recognized))
        XCTAssertEqual(text["formatVersion"] as? Int, 1)
        XCTAssertNil(text["failedAttempts"])
        let transcript = try XCTUnwrap(text["transcript"] as? [String: Any])
        XCTAssertEqual(transcript["language"] as? String, "de")
        XCTAssertEqual((transcript["probes"] as? [[String: Any]])?.count, 1)
        XCTAssertEqual((transcript["segments"] as? [[String: Any]])?.first?["text"] as? String, "Ein Felsen am Meer")

        let note = try XCTUnwrap(self.storedJSON(for: broken))
        XCTAssertEqual(note["formatVersion"] as? Int, 1)
        XCTAssertEqual(note["failedAttempts"] as? Int, 1)
        XCTAssertNil(note["transcript"])
    }

    // MARK: - Helpers

    private func storedJSON(for meditation: GuidedMeditation) throws -> [String: Any]? {
        let file = self.storage.baseDirectory
            .appendingPathComponent("Transcripts")
            .appendingPathComponent("\(meditation.id.uuidString).json")
        return try JSONSerialization.jsonObject(with: Data(contentsOf: file)) as? [String: Any]
    }

    /// Lets the recognition of a meditation fail once in the current app session.
    private func failOnce(_ meditation: GuidedMeditation, expecting state: TranscriptionState) async {
        let runsBefore = self.engine.calls.count
        self.sut.keepTranscribed([meditation])
        await self.waitForRun(runsBefore + 1)
        self.engine.fail()
        await self.waitUntil("failed attempt counted") { self.snapshot.states[meditation.id] == state }
    }

    /// Writes a stored text as a format version before the current one would have left it.
    private func storeTextInOlderFormat(_ text: String, for meditation: GuidedMeditation) throws {
        let json = """
            {"formatVersion":0,"transcript":{"language":"de","probes":[{"language":"de","confidence":0.8}],\
            "segments":[{"start":0,"text":"\(text)"}]}}
            """
        try self.writeStoredFile(json, for: meditation)
    }

    private func writeStoredFile(_ content: String, for meditation: GuidedMeditation) throws {
        let directory = self.storage.baseDirectory.appendingPathComponent("Transcripts")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data(content.utf8).write(to: directory.appendingPathComponent("\(meditation.id.uuidString).json"))
    }
}
