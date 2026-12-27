//
//  PlayerStageLayoutTests.swift
//  Still Moment
//
//  Wie sich der Player auf Wand und Boden der Kulisse verteilt (ios-068).
//

import CoreGraphics
import XCTest
@testable import StillMoment

final class PlayerStageLayoutTests: XCTestCase {
    func testWallContentEndsAtTheFloorEdge() {
        // Given - Text und Wellenform passen vor die Wand
        let height = PlayerStageLayout.wallHeight(floorEdge: 440, needed: 330, available: 700, floorContent: 84)

        // Then
        XCTAssertEqual(height, 440)
    }

    func testLargeTextKeepsItsSpaceEvenBelowTheFloorEdge() {
        // Given - sehr grosse Schrift braucht mehr als die Wand
        let height = PlayerStageLayout.wallHeight(floorEdge: 440, needed: 520, available: 700, floorContent: 84)

        // Then - der Text behaelt seinen Platz
        XCTAssertEqual(height, 520)
    }

    func testWallContentNeverCoversTheButton() {
        // Given - kleines iPhone mit groesster Schrift
        let height = PlayerStageLayout.wallHeight(floorEdge: 300, needed: 560, available: 500, floorContent: 84)

        // Then - der Knopf behaelt seinen Platz am unteren Rand
        XCTAssertEqual(height, 416)
    }
}
