//
//  PictureWindowTests.swift
//  Still Moment
//
//  Welcher Teil eines Bildes entlang einer Achse zu sehen ist, wenn er nicht zur Bildmitte,
//  sondern zu einer eigenen Wunschlage strebt (ios-069). Alles Uebrige an der Regel pruefen die
//  `BackdropFramingTests`.
//

import XCTest
@testable import StillMoment

final class PictureWindowTests: XCTestCase {
    func testWindowStaysAtThePreferredPositionWhenNothingForcesItAway() {
        // Given / When - die Wunschlage zeigt das Wesentliche ganz und schneidet nichts an
        let start = PictureWindow.start(visible: 0.5, essential: 0.5...0.6, preferredStart: 0.3)

        // Then
        XCTAssertEqual(start, 0.3, accuracy: 0.0001)
    }

    func testWindowMovesOnlyAsFarAsNeededToShowTheEssentialPartInFull() {
        // Given / When - an der Wunschlage waere das Wesentliche rechts bzw. links angeschnitten
        let movedRight = PictureWindow.start(visible: 0.5, essential: 0.5...0.9, preferredStart: 0.1)
        let movedLeft = PictureWindow.start(visible: 0.5, essential: 0.2...0.4, preferredStart: 0.45)

        // Then - das Wesentliche liegt genau an der Kante
        XCTAssertEqual(movedRight, 0.4, accuracy: 0.0001)
        XCTAssertEqual(movedLeft, 0.2, accuracy: 0.0001)
    }

    func testWindowLeavesNoAccessoryHalfVisible() {
        // Given / When - an der Wunschlage (0,2-0,7) ist das Beiwerk halb zu sehen
        let start = PictureWindow.start(
            visible: 0.5,
            essential: 0.3...0.5,
            accessories: [0.65...0.8],
            preferredStart: 0.2
        )

        // Then - hinaus (0,15) ist naeher als hinein (0,3)
        XCTAssertEqual(start, 0.15, accuracy: 0.0001)
    }
}
