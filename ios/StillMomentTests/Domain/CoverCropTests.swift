//
//  CoverCropTests.swift
//  Still Moment
//
//  Welchen quadratischen Teil eines Bildes das Cover auf dem Sperrbildschirm zeigt (ios-069).
//

import XCTest
@testable import StillMoment

final class CoverCropTests: XCTestCase {
    func testCoverIsSquareInPixelsForEveryAspectRatio() {
        for aspectRatio in [0.5, 1, 1.5, 2] {
            // When
            let crop = CoverCrop.square(
                essentialWidth: 0.4...0.6,
                essentialHeight: 0.5...0.7,
                aspectRatio: aspectRatio
            )

            // Then - Breite und Hoehe in derselben Einheit, der Bildhoehe
            XCTAssertEqual(crop.width * aspectRatio, crop.height, accuracy: 0.0001, "\(aspectRatio)")
            XCTAssertGreaterThan(crop.width, 0)
        }
    }

    func testEssentialPartLiesInsideWithAMarginOnEverySide() {
        // Given - ein Bereich mitten im Bild, breiter als hoch
        let crop = CoverCrop.square(essentialWidth: 0.35...0.65, essentialHeight: 0.45...0.55, aspectRatio: 1)

        // Then - links und rechts ein Achtel der Kante, oben und unten gleich viel
        let margin = crop.width / 8
        XCTAssertEqual(0.35 - crop.x, margin, accuracy: 0.0001)
        XCTAssertEqual(crop.x + crop.width - 0.65, margin, accuracy: 0.0001)
        XCTAssertEqual(0.45 - crop.y, crop.y + crop.height - 0.55, accuracy: 0.0001)
        XCTAssertGreaterThan(0.45 - crop.y, margin)
    }

    func testCoverStaysInsideThePicture() {
        // Given - der Bereich liegt nahe einer Ecke; mittig darauf stuende das Cover ueber
        for corner in [0.02...0.32, 0.68...0.98] {
            let crop = CoverCrop.square(essentialWidth: corner, essentialHeight: corner, aspectRatio: 1)

            // Then - es stoesst an den Bildrand, das Wesentliche bleibt ganz drin
            XCTAssertGreaterThanOrEqual(crop.x, 0)
            XCTAssertGreaterThanOrEqual(crop.y, 0)
            XCTAssertLessThanOrEqual(crop.x + crop.width, 1.0001)
            XCTAssertLessThanOrEqual(crop.y + crop.height, 1.0001)
            XCTAssertEqual(crop.width, 0.4, accuracy: 0.0001)
            self.assertContains(crop, width: corner, height: corner)
        }
    }

    func testAccessoryIsNeverCutInHalf() {
        // Given - mittig auf dem Bereich reichte das Cover bis 0,7 und damit in das Beiwerk
        let crop = CoverCrop.square(
            essentialWidth: 0.35...0.65,
            essentialHeight: 0.45...0.55,
            accessories: [0.68...0.8],
            aspectRatio: 1
        )

        // Then - es rueckt gerade so weit, dass das Beiwerk ganz draussen ist
        XCTAssertEqual(crop.x + crop.width, 0.68, accuracy: 0.0001)
        self.assertContains(crop, width: 0.35...0.65, height: 0.45...0.55)
    }

    func testMarginShrinksWhenThePictureIsTooSmall() {
        // Given - mit vollem Rand waere das Cover breiter als das Bild
        let crop = CoverCrop.square(essentialWidth: 0.05...0.95, essentialHeight: 0.4...0.6, aspectRatio: 1)

        // Then - das ganze Bild, das Wesentliche ist nicht angeschnitten
        XCTAssertEqual(crop, CoverCrop(x: 0, y: 0, width: 1, height: 1))
    }

    func testEssentialPartWiderThanThePictureIsCentered() {
        // Given - ein Bild, doppelt so breit wie hoch: kein Quadrat fasst 80 % der Breite
        let crop = CoverCrop.square(essentialWidth: 0.1...0.9, essentialHeight: 0.4...0.6, aspectRatio: 2)

        // Then - volle Hoehe, links und rechts fehlt gleich viel
        XCTAssertEqual(crop.height, 1, accuracy: 0.0001)
        XCTAssertEqual(crop.x - 0.1, 0.9 - crop.x - crop.width, accuracy: 0.0001)
    }

    // MARK: - Helpers

    private func assertContains(
        _ crop: CoverCrop,
        width: ClosedRange<Double>,
        height: ClosedRange<Double>,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertLessThanOrEqual(crop.x, width.lowerBound, file: file, line: line)
        XCTAssertGreaterThanOrEqual(crop.x + crop.width, width.upperBound, file: file, line: line)
        XCTAssertLessThanOrEqual(crop.y, height.lowerBound, file: file, line: line)
        XCTAssertGreaterThanOrEqual(crop.y + crop.height, height.upperBound, file: file, line: line)
    }
}
