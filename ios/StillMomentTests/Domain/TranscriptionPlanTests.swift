//
//  TranscriptionPlanTests.swift
//  Still Moment
//
//  Tests fuer die Reihenfolge und das Aufgeben der Erkennung (ios-067).
//

import XCTest
@testable import StillMoment

final class TranscriptionPlanTests: XCTestCase {
    // MARK: Internal

    // MARK: - Was als Naechstes erkannt wird

    func testAMeditationWithoutStoredTextIsNext() {
        // Given
        let meditation = self.makeMeditation()

        // When
        let next = TranscriptionPlan.next(in: [meditation], states: [:])

        // Then
        XCTAssertEqual(next, meditation)
    }

    func testNothingIsNextWhenEveryMeditationIsRecognized() {
        let meditation = self.makeMeditation()
        let states: [UUID: TranscriptionState] = [meditation.id: .done(language: .german, probes: [])]

        XCTAssertNil(TranscriptionPlan.next(in: [meditation], states: states))
    }

    func testNothingIsNextInAnEmptyLibrary() {
        XCTAssertNil(TranscriptionPlan.next(in: [], states: [UUID(): .open(attempts: 0)]))
    }

    func testAMeditationThatIsNotInTheLibraryIsNeverPlanned() {
        // Given — an open entry is left over from a meditation that is not in the library
        let recognized = self.makeMeditation()
        let states: [UUID: TranscriptionState] = [
            recognized.id: .done(language: .english, probes: []),
            UUID(): .open(attempts: 1)
        ]

        XCTAssertNil(TranscriptionPlan.next(in: [recognized], states: states))
    }

    func testAMeditationWithFailedAttemptsLeftIsTriedAgain() {
        let meditation = self.makeMeditation()

        let next = TranscriptionPlan.next(in: [meditation], states: [meditation.id: .open(attempts: 2)])

        XCTAssertEqual(next, meditation)
    }

    func testAMeditationThatFailedInThisSessionWaitsForTheNextOne() {
        // Given — the newest meditation failed since the app was started
        let failed = self.makeMeditation(addedAt: 2000)
        let other = self.makeMeditation(addedAt: 1000)
        let states: [UUID: TranscriptionState] = [failed.id: .open(attempts: 1)]

        // When
        let next = TranscriptionPlan.next(in: [failed, other], states: states, failedThisSession: [failed.id])

        // Then — the queue moves on to the other one
        XCTAssertEqual(next, other)
    }

    func testGivenUpAndSkippedMeditationsAreNotTriedAgain() {
        let givenUp = self.makeMeditation()
        let skipped = self.makeMeditation()
        let states: [UUID: TranscriptionState] = [givenUp.id: .failed, skipped.id: .skipped]

        XCTAssertNil(TranscriptionPlan.next(in: [givenUp, skipped], states: states))
    }

    func testTheMostRecentlyAddedOpenMeditationComesFirst() {
        // Given — a large library is still being caught up when a new meditation is imported
        let old = self.makeMeditation(addedAt: 1000)
        let imported = self.makeMeditation(addedAt: 3000)
        let older = self.makeMeditation(addedAt: 2000)

        // When
        let next = TranscriptionPlan.next(in: [old, imported, older], states: [:])

        // Then — the import does not wait behind the whole backlog
        XCTAssertEqual(next, imported)
    }

    // MARK: - Unterbrochenes stellt sich hinten an

    func testAnInterruptedMeditationWaitsBehindEveryOtherOpenOne() {
        // Given — the newest meditation was interrupted by a starting meditation
        let interrupted = self.makeMeditation(addedAt: 3000)
        let newer = self.makeMeditation(addedAt: 2000)
        let older = self.makeMeditation(addedAt: 1000)

        // When
        let next = TranscriptionPlan.next(
            in: [older, interrupted, newer],
            states: [:],
            interruptedThisSession: [interrupted.id]
        )

        // Then — the rest of the backlog gets its turn first, newest first
        XCTAssertEqual(next, newer)
    }

    func testAmongInterruptedMeditationsTheOneWaitingLongestIsTriedAgain() {
        // Given — nothing else is open; the newest one was interrupted first
        let first = self.makeMeditation(addedAt: 2000)
        let second = self.makeMeditation(addedAt: 1000)

        // When
        let next = TranscriptionPlan.next(
            in: [second, first],
            states: [:],
            interruptedThisSession: [first.id, second.id]
        )
        let afterFirstWasInterruptedAgain = TranscriptionPlan.next(
            in: [second, first],
            states: [:],
            interruptedThisSession: [second.id, first.id]
        )

        // Then — they take turns, so one long meditation cannot keep the other from its turn
        XCTAssertEqual(next, first)
        XCTAssertEqual(afterFirstWasInterruptedAgain, second)
    }

    func testAnInterruptedMeditationThatIsRecognizedMeanwhileIsNotPlanned() {
        let recognized = self.makeMeditation()
        let states: [UUID: TranscriptionState] = [recognized.id: .done(language: .german, probes: [])]

        let next = TranscriptionPlan.next(in: [recognized], states: states, interruptedThisSession: [recognized.id])

        XCTAssertNil(next)
    }

    // MARK: - Zustand aus dem Gespeicherten

    func testNoStoredEntryMeansOpenWithoutAttempts() {
        XCTAssertEqual(TranscriptionPlan.state(of: nil, currentFormatVersion: 1), .open(attempts: 0))
    }

    func testAStoredTextMeansDone() {
        let probes = [TranscriptProbe(language: .german, confidence: 0.8)]
        let stored = self.recognized(language: .german, probes: probes)

        let state = TranscriptionPlan.state(of: stored, currentFormatVersion: stored.formatVersion)

        XCTAssertEqual(state, .done(language: .german, probes: probes))
    }

    func testATextInAnOlderFormatIsRecognizedAgain() {
        let stored = self.recognized(language: .german, probes: [])

        let state = TranscriptionPlan.state(of: stored, currentFormatVersion: stored.formatVersion + 1)

        XCTAssertEqual(state, .open(attempts: 0))
    }

    func testFailedAttemptsOfAnOlderFormatAreForgotten() {
        let stored = TranscriptRecord(.failedAttempts(3))

        let state = TranscriptionPlan.state(of: stored, currentFormatVersion: stored.formatVersion + 1)

        XCTAssertEqual(state, .open(attempts: 0))
    }

    func testStoredFailedAttemptsAreRemembered() {
        let stored = TranscriptRecord(.failedAttempts(2))

        let state = TranscriptionPlan.state(of: stored, currentFormatVersion: stored.formatVersion)

        XCTAssertEqual(state, .open(attempts: 2))
    }

    // MARK: - Fehlversuche und Aufgeben

    func testTheFirstFailedAttemptIsNoted() {
        // Given — a meditation that was never attempted before
        // When — its recognition fails
        let noted = TranscriptionPlan.record(afterFailedAttemptIn: nil)

        // Then — one attempt is on record, the meditation stays open
        XCTAssertEqual(noted, TranscriptRecord(.failedAttempts(1)))
        XCTAssertEqual(TranscriptionPlan.state(of: noted), .open(attempts: 1))
    }

    func testEveryFurtherFailedAttemptAddsOne() {
        let noted = TranscriptionPlan.record(afterFailedAttemptIn: .open(attempts: 1))

        XCTAssertEqual(TranscriptionPlan.state(of: noted), .open(attempts: 2))
    }

    func testTheAppGivesUpAfterThreeFailedAttempts() {
        // Given — two attempts failed already
        // When — the third fails as well
        let noted = TranscriptionPlan.record(afterFailedAttemptIn: .open(attempts: 2))

        // Then
        XCTAssertEqual(TranscriptionPlan.state(of: noted), .failed)
    }

    func testAFailedAttemptAtATextInAnOlderFormatCountsAsTheFirst() {
        // Given — a text in an older format is open again, without attempts
        let older = self.recognized(language: .german, probes: [])
        let state = TranscriptionPlan.state(of: older, currentFormatVersion: older.formatVersion + 1)

        // When
        let noted = TranscriptionPlan.record(afterFailedAttemptIn: state)

        // Then
        XCTAssertEqual(TranscriptionPlan.state(of: noted), .open(attempts: 1))
    }

    // MARK: Private

    private func recognized(language: TranscriptLanguage, probes: [TranscriptProbe]) -> TranscriptRecord {
        TranscriptRecord(.transcript(MeditationTranscript(language: language, probes: probes, segments: [])))
    }

    private func makeMeditation(addedAt seconds: TimeInterval = 0) -> GuidedMeditation {
        GuidedMeditation(
            localFilePath: "meditation.mp3",
            fileName: "meditation.mp3",
            duration: 600,
            teacher: "Teacher",
            name: "Meditation",
            dateAdded: Date(timeIntervalSince1970: seconds)
        )
    }
}
