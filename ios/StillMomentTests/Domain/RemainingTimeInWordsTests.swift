//
//  RemainingTimeInWordsTests.swift
//  Still Moment
//
//  Restzeit einer gefuehrten Meditation in ganzen Minuten oder Sekunden (ios-068).
//

import XCTest
@testable import StillMoment

final class RemainingTimeInWordsTests: XCTestCase {
    func testCountsWholeMinutesRoundedDownFromOneMinuteOn() {
        // Given / When / Then - eine angebrochene Minute zaehlt nicht mit
        XCTAssertEqual(RemainingTimeInWords(remaining: 12 * 60 + 34), .minutes(12))
        XCTAssertEqual(RemainingTimeInWords(remaining: 2 * 60), .minutes(2))
    }

    func testOneMinuteStaysForAWholeMinute() {
        XCTAssertEqual(RemainingTimeInWords(remaining: 119.9), .minutes(1))
        XCTAssertEqual(RemainingTimeInWords(remaining: 60), .minutes(1))
    }

    func testLongMeditationsCountInMinutesNotHours() {
        XCTAssertEqual(RemainingTimeInWords(remaining: 75 * 60 + 10), .minutes(75))
    }

    func testCountsSecondsInTheLastMinute() {
        XCTAssertEqual(RemainingTimeInWords(remaining: 59.9), .seconds(59))
        XCTAssertEqual(RemainingTimeInWords(remaining: 1), .seconds(1))
    }

    func testNeverShowsZeroSeconds() {
        // Given - der letzte Augenblick, in dem noch etwas zu hoeren ist
        XCTAssertEqual(RemainingTimeInWords(remaining: 0.4), .seconds(1))
    }

    func testNothingLeftAtTheEnd() {
        // Given - am Ende, knapp davor durch Rundung der Position oder schon dahinter
        for remaining: TimeInterval in [0.001, 0, -0.3] {
            // When / Then
            XCTAssertNil(RemainingTimeInWords(remaining: remaining))
        }
    }
}
