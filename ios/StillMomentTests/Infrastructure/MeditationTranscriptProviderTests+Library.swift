//
//  MeditationTranscriptProviderTests+Library.swift
//  Still Moment
//
//  ios-067: Woher der Provider die Bibliothek kennt — er liest den gespeicherten Bestand
//  selbst, beim Start und bei jedem Nachholen. Kein Bildschirm muss dafuer je erscheinen.
//

import XCTest
@testable import StillMoment

extension MeditationTranscriptProviderTests {
    // MARK: - Der gespeicherte Bestand

    func testOnceStartedTheStoredLibraryIsCaughtUp() async {
        // Given — a library from earlier sessions
        let meditation = self.makeMeditation("bestand.mp3")
        self.meditationService.meditations = [meditation]

        // When — the provider starts (the app opens in the timer tab; no screen shows the library)
        self.startProvider()
        await self.waitForRun(1)
        self.engine.finish(text: "Ein Felsen am Meer")

        // Then — the stored library is caught up
        await self.waitUntil("stored library recognized") { self.snapshot.spokenTexts[meditation.id] != nil }
        XCTAssertEqual(self.engine.calls.map(\.fileName), ["bestand.mp3"])
    }

    func testALibraryThatFailsToLoadRecognizesNothingAndDeletesNothing() async {
        // Given — a recognized meditation, and a library that cannot be read at the next start
        let known = self.makeMeditation("known.mp3", addedAt: 1)
        await self.recognize(known, text: "Stille")
        let unreadable = self.makeMeditation("unreadable.mp3", addedAt: 3)
        let later = self.makeMeditation("later.mp3", addedAt: 2)
        self.meditationService.meditations = [known, unreadable]
        self.meditationService.loadShouldThrow = true

        // When — the app starts again, and later the library can be read and has changed
        self.startProvider()
        await self.waitUntil("stored text published") { self.snapshot.spokenTexts[known.id] != nil }
        self.meditationService.loadShouldThrow = false
        self.changeLibrary([known, later])

        // Then — only what could be read is recognized (the unreadable one would be newer and
        // come first), and the stored text is untouched
        await self.waitForRun(2)
        XCTAssertEqual(self.engine.calls.map(\.fileName), ["known.mp3", "later.mp3"])
        XCTAssertEqual(self.snapshot.spokenTexts[known.id]?.original, "Stille")
        XCTAssertTrue(self.hasStoredFile(for: known))
    }

    func testALibraryThatFailsToLoadLaterKeepsWhatWasRead() async {
        // Given — a stored library of two; the first one is being recognized
        let first = self.makeMeditation("first.mp3", addedAt: 2)
        let second = self.makeMeditation("second.mp3", addedAt: 1)
        self.meditationService.meditations = [first, second]
        self.startProvider()
        await self.waitForRun(1)

        // When — catching up again, the library cannot be read
        self.meditationService.loadShouldThrow = true
        self.sut.catchUp()
        self.engine.finish()

        // Then — the failed read did not look like an empty library: the second one follows
        await self.waitForRun(2)
        XCTAssertEqual(self.engine.calls.map(\.fileName), ["first.mp3", "second.mp3"])
    }

    func testALibraryWaitingForItsMigrationIsCaughtUpOnlyAfterIt() async {
        // Given — a library from before the local-file migration; the migration belongs to
        // the library screen, which shows its overlay meanwhile
        let known = self.makeMeditation("known.mp3", addedAt: 1)
        await self.recognize(known)
        let legacy = self.makeMeditation("legacy.mp3", addedAt: 3)
        let migrated = self.makeMeditation("migrated.mp3", addedAt: 2)
        self.meditationService.meditations = [known, legacy]
        self.meditationService.mockNeedsMigration = true

        // When — the app starts again, and later the library screen has migrated the library
        self.startProvider()
        await self.waitUntil("stored text published") { self.snapshot.spokenTexts[known.id] != nil }
        self.meditationService.mockNeedsMigration = false
        self.changeLibrary([known, migrated])

        // Then — nothing was read before the migration (the legacy one would be newer)
        await self.waitForRun(2)
        XCTAssertEqual(self.engine.calls.map(\.fileName), ["known.mp3", "migrated.mp3"])
    }

    // MARK: - Loeschen beim Start

    func testAMeditationDeletedWhileTheProviderIsStartingIsNotRecognized() async {
        // Given — a stored library of two
        let deleted = self.makeMeditation("deleted.mp3", addedAt: 2)
        let kept = self.makeMeditation("kept.mp3", addedAt: 1)
        self.meditationService.meditations = [deleted, kept]

        // When — the user deletes one while the provider is still starting
        self.startProvider()
        self.meditationService.meditations = [kept]
        self.sut.remove(id: deleted.id)

        // Then — the deleted one does not come back; the other is recognized
        await self.waitForRun(1)
        self.engine.finish()
        await self.waitUntil("kept recognized") { self.snapshot.spokenTexts[kept.id] != nil }
        XCTAssertEqual(self.engine.calls.map(\.fileName), ["kept.mp3"])
        XCTAssertNil(self.snapshot.states[deleted.id])
    }

    func testAStoredTextRemovedWhileTheProviderIsStartingDoesNotComeBack() async {
        // Given — a recognized meditation
        let meditation = self.makeMeditation()
        await self.recognize(meditation)

        // When — the app starts again and the meditation is deleted before its text is loaded
        self.meditationService.meditations = []
        self.startProvider()
        self.sut.remove(id: meditation.id)
        let other = self.makeMeditation("other.mp3")
        self.changeLibrary([other])
        await self.waitForRun(2)

        // Then — its text is neither searchable nor stored
        XCTAssertNil(self.snapshot.spokenTexts[meditation.id])
        XCTAssertNil(self.snapshot.states[meditation.id])
        XCTAssertFalse(self.hasStoredFile(for: meditation))
    }
}
