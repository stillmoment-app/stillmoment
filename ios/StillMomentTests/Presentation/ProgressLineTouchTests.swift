//
//  ProgressLineTouchTests.swift
//  Still Moment
//
//  Tippen und Ziehen auf der Fortschrittslinie (ios-068). Die Linie ist hier 240 breit und
//  beginnt 24 rechts vom Rand der Tippflaeche.
//

import CoreGraphics
import XCTest
@testable import StillMoment

final class ProgressLineTouchTests: XCTestCase {
    private var touch = ProgressLineTouch(lineWidth: 240, area: CGSize(width: 288, height: 44))

    func testTouchingDownAloneDoesNotJump() {
        XCTAssertNil(self.touch.moved(to: 144, sideways: 0))
    }

    func testTapJumpsWhenTheFingerLifts() {
        _ = self.touch.moved(to: 144, sideways: 0)

        XCTAssertEqual(self.touch.lifted(at: CGPoint(x: 144, y: 22)), .jump(0.5))
    }

    func testTremblingTapStaysATap() {
        XCTAssertNil(self.touch.moved(to: 147, sideways: 3))

        XCTAssertEqual(self.touch.lifted(at: CGPoint(x: 144, y: 22)), .jump(0.5))
    }

    func testLiftingOutsideTheTouchAreaDoesNotJump() {
        _ = self.touch.moved(to: 144, sideways: 0)

        XCTAssertNil(self.touch.lifted(at: CGPoint(x: 144, y: 90)))
    }

    func testDraggedPearlFollowsTheFingerAndStaysWhereItIsReleased() {
        XCTAssertEqual(self.touch.moved(to: 204, sideways: 60), .drag(0.75))
        // Zurueck zum Anfang: bleibt ein Ziehen, auch dicht am Startpunkt
        XCTAssertEqual(self.touch.moved(to: 144, sideways: 0), .drag(0.5))

        // Der Finger darf beim Ziehen die Tippflaeche verlassen
        XCTAssertEqual(self.touch.lifted(at: CGPoint(x: 144, y: 90)), .drop)
    }

    func testInterruptedDragIsTakenBack() {
        _ = self.touch.moved(to: 204, sideways: 60)

        XCTAssertEqual(self.touch.interrupted(), .cancel)
    }

    func testInterruptedTapDoesNothing() {
        _ = self.touch.moved(to: 144, sideways: 0)

        XCTAssertNil(self.touch.interrupted())
    }
}
