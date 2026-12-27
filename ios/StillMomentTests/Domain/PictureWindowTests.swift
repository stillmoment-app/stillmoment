//
//  PictureWindowTests.swift
//  Still Moment
//
//  Welcher Teil eines Bildes entlang einer Achse zu sehen ist (ios-068, ios-069).
//

import XCTest
@testable import StillMoment

final class PictureWindowTests: XCTestCase {
    // MARK: - Das Wesentliche bleibt sichtbar

    func testShowsWholePictureWhenItFits() {
        // Given / When - die ganze Achse ist sichtbar
        let start = PictureWindow.start(visible: 1, essential: 0.2...0.6)

        // Then
        XCTAssertEqual(start, 0, accuracy: 0.0001)
    }

    func testStaysCenteredWhenEssentialIsVisibleThere() {
        // Given - die mittleren 60 % enthalten das Wesentliche
        let start = PictureWindow.start(visible: 0.6, essential: 0.3...0.7)

        XCTAssertEqual(start, 0.2, accuracy: 0.0001)
    }

    func testMovesJustFarEnoughToShowEssentialOnTheLeft() {
        // Given - mittig (0,25-0,75) waere das Wesentliche links angeschnitten
        let start = PictureWindow.start(visible: 0.5, essential: 0.1...0.5)

        XCTAssertEqual(start, 0.1, accuracy: 0.0001)
    }

    func testMovesJustFarEnoughToShowEssentialOnTheRight() {
        let start = PictureWindow.start(visible: 0.5, essential: 0.5...0.9)

        XCTAssertEqual(start, 0.4, accuracy: 0.0001)
    }

    func testCentersOnEssentialWhenItDoesNotFit() {
        // Given - das Wesentliche ist breiter als das Fenster
        let start = PictureWindow.start(visible: 0.32, essential: 0.204...0.655)

        // Then - es steht mittig, links und rechts gleich viel abgeschnitten
        XCTAssertEqual(start, 0.2695, accuracy: 0.0001)
    }

    // MARK: - Beiwerk: ganz drin oder ganz draussen

    func testStaysCenteredWhenAccessoryIsFullyVisibleThere() {
        // Given - Wesentliches und Kerze rechts liegen beide im mittigen Fenster
        let start = PictureWindow.start(
            visible: 0.7,
            essential: 0.204...0.655,
            accessories: [0.7...0.77]
        )

        XCTAssertEqual(start, 0.15, accuracy: 0.0001)
    }

    func testMovesAwayFromAccessoryThatWouldBeCropped() {
        // Given - mittig (0,22-0,78) waere die Kerze angeschnitten, ganz drin ist weiter weg
        let start = PictureWindow.start(
            visible: 0.56,
            essential: 0.2...0.65,
            accessories: [0.7...0.9]
        )

        // Then - das Fenster endet am linken Rand der Kerze
        XCTAssertEqual(start, 0.14, accuracy: 0.0001)
    }

    func testMovesTowardsAccessoryWhenShowingItIsTheSmallerMove() {
        // Given - mittig (0,25-0,75) ist die Kerze angeschnitten; hinein fehlt weniger als hinaus
        let start = PictureWindow.start(
            visible: 0.5,
            essential: 0.4...0.6,
            accessories: [0.7...0.78]
        )

        XCTAssertEqual(start, 0.28, accuracy: 0.0001)
    }

    func testLeavesAccessoryOutWhenItDoesNotFitNextToEssential() {
        // Given - Wesentliches und Beiwerk passen nicht zugleich ins Fenster
        let start = PictureWindow.start(
            visible: 0.4,
            essential: 0.5...0.8,
            accessories: [0.35...0.45]
        )

        // Then - Beiwerk ganz draussen, Wesentliches ganz drin
        XCTAssertEqual(start, 0.45, accuracy: 0.0001)
    }

    func testKeepsEssentialVisibleWhenCroppingAccessoryIsUnavoidable() {
        // Given - das Beiwerk ist zu breit, um ganz drin oder ganz draussen zu sein
        let start = PictureWindow.start(
            visible: 0.6,
            essential: 0.1...0.4,
            accessories: [0.5...0.97]
        )

        // Then - so nah an der Mitte (0,2), wie das Wesentliche es zulaesst
        XCTAssertEqual(start, 0.1, accuracy: 0.0001)
    }

    func testPrefersWindowThatCropsNoneOfSeveralAccessories() {
        // Given - mittig sind beide angeschnitten; nach rechts bliebe das rechte halb
        let start = PictureWindow.start(
            visible: 0.5,
            essential: 0.4...0.5,
            accessories: [0.2...0.28, 0.7...0.9]
        )

        XCTAssertEqual(start, 0.2, accuracy: 0.0001)
    }

    func testCropsAsFewAccessoriesAsPossible() {
        // Given - das breite Beiwerk rechts ist immer angeschnitten, das linke nur in der Mitte
        let start = PictureWindow.start(
            visible: 0.5,
            essential: 0.35...0.45,
            accessories: [0.2...0.28, 0.46...1]
        )

        // Then - das linke ist ganz draussen, mit der kleinsten Bewegung aus der Mitte (0,25)
        XCTAssertEqual(start, 0.28, accuracy: 0.0001)
    }

    func testPrefersTheLeftWhenBothDirectionsAreEquallyGood() {
        // Given - links und rechts der Mitte (0,25) fehlt gleich viel, Mitte schneidet beide an
        let start = PictureWindow.start(
            visible: 0.5,
            essential: 0.4375...0.5625,
            accessories: [0.125...0.3125]
        )
        let mirrored = PictureWindow.start(
            visible: 0.5,
            essential: 0.4375...0.5625,
            accessories: [0.1875...0.3125, 0.6875...0.8125]
        )

        // Then - eindeutig, wo eine Richtung naeher liegt; bei Gleichstand nach links
        XCTAssertEqual(start, 0.3125, accuracy: 0.0001)
        XCTAssertEqual(mirrored, 0.1875, accuracy: 0.0001)
    }

    // MARK: - Eigene Wunschlage statt Bildmitte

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
