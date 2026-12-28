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

    // MARK: - Der Knopf wartet nicht auf die Tab-Leiste (ios-071)

    func testButtonRestsAtItsFinalPlaceWhileTheTabBarIsStillLeaving() {
        // Given - bis iOS 18 zaehlt die Tab-Leiste (49) zum sicheren Bereich, darunter der Home-Balken (34)
        let drop = PlayerStageLayout.floorDrop(safeAreaBottom: 83, screenBottomInset: 34, tabBarLeaves: true)

        // Then - der Knopf steht schon dort, wo er ohne Tab-Leiste steht
        XCTAssertEqual(drop, 49)
    }

    func testButtonRestsAtItsFinalPlaceOnAnIPhoneWithHomeButton() {
        // Given - kein Home-Balken: der Bildschirmrand ist 0, der sichere Bereich nur die Tab-Leiste
        let drop = PlayerStageLayout.floorDrop(safeAreaBottom: 49, screenBottomInset: 0, tabBarLeaves: true)

        // Then
        XCTAssertEqual(drop, 49)
    }

    func testButtonStaysWhereItIsOnceTheTabBarIsGone() {
        let drop = PlayerStageLayout.floorDrop(safeAreaBottom: 34, screenBottomInset: 34, tabBarLeaves: true)

        XCTAssertEqual(drop, 0)
    }

    func testButtonStaysAboveATabBarThatRemains() {
        // Given - die Tab-Leiste bleibt (z.B. nach einem Ladefehler)
        let drop = PlayerStageLayout.floorDrop(safeAreaBottom: 83, screenBottomInset: 34, tabBarLeaves: false)

        // Then
        XCTAssertEqual(drop, 0)
    }

    func testButtonKeepsToTheSafeAreaWhenTheScreenInsetIsUnknown() {
        let drop = PlayerStageLayout.floorDrop(safeAreaBottom: 83, screenBottomInset: nil, tabBarLeaves: true)

        XCTAssertEqual(drop, 0)
    }
}
