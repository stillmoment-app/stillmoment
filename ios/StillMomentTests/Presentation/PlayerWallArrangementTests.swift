//
//  PlayerWallArrangementTests.swift
//  Still Moment
//
//  Was im Player wo vor der Wand steht (ios-068). Die Hoehen der Texte sind an den
//  Simulator-Fotos gemessen.
//

import CoreGraphics
import XCTest
@testable import StillMoment

final class PlayerWallArrangementTests: XCTestCase {
    private typealias Content = PlayerWallArrangement.Content

    private static let oneLineTitle = Content(titleHeight: 71, titleBaseline: 63, progressHeight: 57, lineOffset: 22)
    private static let twoLineTitle = Content(titleHeight: 101, titleBaseline: 93, progressHeight: 57, lineOffset: 22)
    private static let largestText = Content(titleHeight: 175, titleBaseline: 160, progressHeight: 92, lineOffset: 22)

    /// Wand von der Oberkante des Inhalts bis zur Bodenkante
    private static let wallOfCurrentIPhone: CGFloat = 443
    private static let wallOfSmallIPhone: CGFloat = 366

    // MARK: - Wiedergabe

    func testWaveformStandsHalfwayBetweenTitleAndProgressLine() {
        for content in [Self.oneLineTitle, Self.twoLineTitle, Self.largestText] {
            for wall in [Self.wallOfCurrentIPhone, Self.wallOfSmallIPhone] {
                // When
                let arrangement = PlayerWallArrangement(content: content, height: wall)

                // Then - gemessen von der Grundlinie des Titels bis zur sichtbaren Linie
                let line = arrangement.progress.top + content.lineOffset
                XCTAssertEqual(
                    arrangement.waveform.center - content.titleBaseline,
                    line - arrangement.waveform.center,
                    accuracy: 0.001
                )
                XCTAssertGreaterThan(arrangement.waveform.height, 0)
            }
        }
    }

    func testRemainingTimeStandsJustAboveTheFloorEdge() {
        let arrangement = PlayerWallArrangement(content: Self.oneLineTitle, height: Self.wallOfCurrentIPhone)

        XCTAssertEqual(arrangement.progress.bottom, Self.wallOfCurrentIPhone - 20)
    }

    func testWaveformHasItsFullHeightWhereThereIsRoom() {
        let arrangement = PlayerWallArrangement(content: Self.twoLineTitle, height: Self.wallOfSmallIPhone)

        XCTAssertEqual(arrangement.waveform.height, 140)
    }

    func testWaveformGivesWayFirstWhenTextIsLarge() {
        // Given - groesste Schrift auf dem kleinen iPhone
        let arrangement = PlayerWallArrangement(content: Self.largestText, height: Self.wallOfSmallIPhone)

        // Then - die Wellenform wird niedriger, die Restzeit bleibt vor der Wand
        XCTAssertLessThan(arrangement.waveform.height, 140)
        XCTAssertGreaterThanOrEqual(arrangement.waveform.height, 50)
        XCTAssertEqual(arrangement.progress.bottom, Self.wallOfSmallIPhone - 20)
    }

    func testNeededHeightKeepsTheWaveformRecognizable() {
        // Given - Anzeigezoom 320 x 568: Die Wand (302) reicht der groessten Schrift nicht
        let needed = PlayerWallArrangement.neededHeight(for: Self.largestText)
        XCTAssertGreaterThan(needed, 302)

        // Then - in der angeforderten Hoehe ist die Wellenform 60 hoch und der Knopf bleibt frei
        XCTAssertLessThanOrEqual(needed, 420)
        XCTAssertEqual(PlayerWallArrangement(content: Self.largestText, height: needed).waveform.height, 60)
    }

    func testNothingOverlapsAtAnyHeight() {
        for content in [Self.oneLineTitle, Self.twoLineTitle, Self.largestText] {
            // Auch dort, wo selbst die niedrigste Wellenform nicht mehr passt
            for height in stride(from: CGFloat(0), through: 700, by: 10) {
                let arrangement = PlayerWallArrangement(content: content, height: height)

                XCTAssertEqual(arrangement.title.height, content.titleHeight)
                XCTAssertEqual(arrangement.progress.height, content.progressHeight)
                XCTAssertGreaterThanOrEqual(arrangement.waveform.height, 0)
                XCTAssertLessThanOrEqual(arrangement.title.bottom, arrangement.waveform.top)
                XCTAssertLessThanOrEqual(arrangement.waveform.bottom, arrangement.progress.top + 0.001)
            }
        }
    }

    // MARK: - Vorbereitung

    func testRingHasItsFullSizeWhereThereIsRoom() {
        let arrangement = PreRollWallArrangement(titleHeight: 71, height: Self.wallOfCurrentIPhone)

        XCTAssertEqual(arrangement.ring.height, 280)
        XCTAssertEqual(arrangement.ring.top - arrangement.title.bottom, 28)
    }

    func testRingEndsAboveTheFloorEvenWithLargestTextOnASmallIPhone() {
        for titleHeight in [CGFloat(71), 101, 175] {
            let arrangement = PreRollWallArrangement(titleHeight: titleHeight, height: Self.wallOfSmallIPhone)

            XCTAssertLessThan(arrangement.ring.bottom, Self.wallOfSmallIPhone)
            XCTAssertGreaterThan(arrangement.ring.top, arrangement.title.bottom)
            XCTAssertGreaterThanOrEqual(arrangement.ring.height, 160)
        }
    }

    func testNeededHeightKeepsTheCountdownReadable() {
        let needed = PreRollWallArrangement.neededHeight(titleHeight: 175)

        XCTAssertEqual(PreRollWallArrangement(titleHeight: 175, height: needed).ring.height, 120)
    }

    func testRingNeverTouchesTheTitle() {
        for height in stride(from: CGFloat(0), through: 700, by: 10) {
            let arrangement = PreRollWallArrangement(titleHeight: 175, height: height)

            XCTAssertGreaterThan(arrangement.ring.top, arrangement.title.bottom)
            XCTAssertGreaterThanOrEqual(arrangement.ring.height, 0)
        }
    }
}
