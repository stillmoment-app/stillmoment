//
//  DragEndTests.swift
//  Still Moment
//
//  Losgelassen oder abgebrochen (ios-068). In welcher Reihenfolge SwiftUI das Loslassen meldet, ist
//  nicht dokumentiert; beide muessen zum selben Ergebnis fuehren.
//

import XCTest
@testable import StillMoment

final class DragEndTests: XCTestCase {
    private var end = DragEnd()

    func testLiftedFinger_endReportedBeforeTheReset() {
        self.end.moved()

        XCTAssertTrue(self.end.lifted())
        XCTAssertFalse(self.end.reset(), "Nichts mehr offen")
        XCTAssertFalse(self.end.settle())
    }

    func testLiftedFinger_endReportedAfterTheReset() {
        self.end.moved()

        XCTAssertTrue(self.end.reset())
        XCTAssertTrue(self.end.lifted(), "Das Loslassen zaehlt, das Spulen geht nicht verloren")
        XCTAssertFalse(self.end.settle(), "und gilt nicht zusaetzlich als Abbruch")
    }

    func testTouchTakenAway_isInterruptedOnce() {
        self.end.moved()

        XCTAssertTrue(self.end.reset())
        XCTAssertTrue(self.end.settle())
        XCTAssertFalse(self.end.settle())
    }

    func testEndReportedTooLate_isNotReportedOnTopOfTheInterruption() {
        self.end.moved()
        _ = self.end.reset()
        _ = self.end.settle()

        XCTAssertFalse(self.end.lifted())
    }

    func testNextTouchAfterAnInterruptionEndsNormally() {
        self.end.moved()
        _ = self.end.reset()
        _ = self.end.settle()

        self.end.moved()
        XCTAssertTrue(self.end.lifted())
    }

    func testNewTouchBeforeTheReasonIsSettled_isNotInterrupted() {
        self.end.moved()
        _ = self.end.reset()

        self.end.moved()
        XCTAssertFalse(self.end.settle())
        XCTAssertTrue(self.end.lifted())
    }

    func testEndWithoutAnyMovement_isReported() {
        XCTAssertTrue(self.end.lifted())
    }
}
