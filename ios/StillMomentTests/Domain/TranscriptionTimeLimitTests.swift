//
//  TranscriptionTimeLimitTests.swift
//  Still Moment
//
//  Tests fuer die Zeitgrenze eines Erkennungslaufs: sie zaehlt ab dem ersten Wort (ios-067).
//

import XCTest
@testable import StillMoment

final class TranscriptionTimeLimitTests: XCTestCase {
    func testSpeechAfterLongIntroMusicIsStillProbedInFull() {
        // Given — three minutes are probed; the speaker only begins after 400 seconds of music
        var limit = TranscriptionTimeLimit(seconds: 180)

        // When
        let firstWords = limit.admits(speechFrom: 400, to: 412)
        let reachedAfterFirstWords = limit.isReached
        let twoMinutesLater = limit.admits(speechFrom: 520, to: 531)

        // Then — the limit counts from the first word, not from the beginning of the file
        XCTAssertTrue(firstWords)
        XCTAssertFalse(reachedAfterFirstWords)
        XCTAssertTrue(twoMinutesLater)
        XCTAssertFalse(limit.isReached)
    }

    func testTheRunEndsThatManySecondsAfterTheFirstWord() {
        // Given — speech begins at 400 seconds, so the probe ends at 580
        var limit = TranscriptionTimeLimit(seconds: 180)
        _ = limit.admits(speechFrom: 400, to: 412)

        // When — one stretch of speech crosses the end, the next one lies behind it
        let crossingTheEnd = limit.admits(speechFrom: 570, to: 585)
        let reachedByCrossing = limit.isReached
        let behindTheEnd = limit.admits(speechFrom: 590, to: 600)

        // Then — the crossing stretch is the last one that belongs to the run
        XCTAssertTrue(crossingTheEnd)
        XCTAssertTrue(reachedByCrossing)
        XCTAssertFalse(behindTheEnd)
        XCTAssertTrue(limit.isReached)
    }

    func testSpeechFromTheVeryBeginningIsLimitedAsBefore() {
        var limit = TranscriptionTimeLimit(seconds: 180)

        XCTAssertTrue(limit.admits(speechFrom: 0, to: 20))
        XCTAssertFalse(limit.admits(speechFrom: 180, to: 190))
        XCTAssertTrue(limit.isReached)
    }

    func testWithoutALimitTheWholeFileBelongsToTheRun() {
        var limit = TranscriptionTimeLimit(seconds: nil)

        XCTAssertTrue(limit.admits(speechFrom: 0, to: 20))
        XCTAssertTrue(limit.admits(speechFrom: 3500, to: 3600))
        XCTAssertFalse(limit.isReached)
    }
}
