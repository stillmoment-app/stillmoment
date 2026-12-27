//
//  BackdropFramingTests.swift
//  Still Moment
//
//  Welcher Teil eines Kulissen-Bildes auf dem Bildschirm zu sehen ist (ios-068).
//

import SwiftUI
import XCTest
@testable import StillMoment

final class BackdropFramingTests: XCTestCase {
    // MARK: - Eine Achse

    func testShowsWholePictureWhenItFits() {
        // Given / When - die ganze Achse ist sichtbar
        let start = BackdropFraming.windowStart(visible: 1, essential: 0.2...0.6)

        // Then
        XCTAssertEqual(start, 0, accuracy: 0.0001)
    }

    func testStaysCenteredWhenEssentialIsVisibleThere() {
        // Given - die mittleren 60 % enthalten das Wesentliche
        let start = BackdropFraming.windowStart(visible: 0.6, essential: 0.3...0.7)

        XCTAssertEqual(start, 0.2, accuracy: 0.0001)
    }

    func testMovesJustFarEnoughToShowEssentialOnTheLeft() {
        // Given - mittig (0,25-0,75) waere das Wesentliche links angeschnitten
        let start = BackdropFraming.windowStart(visible: 0.5, essential: 0.1...0.5)

        XCTAssertEqual(start, 0.1, accuracy: 0.0001)
    }

    func testMovesJustFarEnoughToShowEssentialOnTheRight() {
        let start = BackdropFraming.windowStart(visible: 0.5, essential: 0.5...0.9)

        XCTAssertEqual(start, 0.4, accuracy: 0.0001)
    }

    func testCentersOnEssentialWhenItDoesNotFit() {
        // Given - das Wesentliche ist breiter als das Fenster
        let start = BackdropFraming.windowStart(visible: 0.32, essential: 0.204...0.655)

        // Then - es steht mittig, links und rechts gleich viel abgeschnitten
        XCTAssertEqual(start, 0.2695, accuracy: 0.0001)
    }

    // MARK: - Beiwerk: ganz drin oder ganz draussen

    func testStaysCenteredWhenAccessoryIsFullyVisibleThere() {
        // Given - Wesentliches und Kerze rechts liegen beide im mittigen Fenster
        let start = BackdropFraming.windowStart(
            visible: 0.7,
            essential: 0.204...0.655,
            accessories: [0.7...0.77]
        )

        XCTAssertEqual(start, 0.15, accuracy: 0.0001)
    }

    func testMovesAwayFromAccessoryThatWouldBeCropped() {
        // Given - mittig (0,22-0,78) waere die Kerze angeschnitten, ganz drin ist weiter weg
        let start = BackdropFraming.windowStart(
            visible: 0.56,
            essential: 0.2...0.65,
            accessories: [0.7...0.9]
        )

        // Then - das Fenster endet am linken Rand der Kerze
        XCTAssertEqual(start, 0.14, accuracy: 0.0001)
    }

    func testMovesTowardsAccessoryWhenShowingItIsTheSmallerMove() {
        // Given - mittig (0,25-0,75) ist die Kerze angeschnitten; hinein fehlt weniger als hinaus
        let start = BackdropFraming.windowStart(
            visible: 0.5,
            essential: 0.4...0.6,
            accessories: [0.7...0.78]
        )

        XCTAssertEqual(start, 0.28, accuracy: 0.0001)
    }

    func testLeavesAccessoryOutWhenItDoesNotFitNextToEssential() {
        // Given - Wesentliches und Beiwerk passen nicht zugleich ins Fenster
        let start = BackdropFraming.windowStart(
            visible: 0.4,
            essential: 0.5...0.8,
            accessories: [0.35...0.45]
        )

        // Then - Beiwerk ganz draussen, Wesentliches ganz drin
        XCTAssertEqual(start, 0.45, accuracy: 0.0001)
    }

    func testKeepsEssentialVisibleWhenCroppingAccessoryIsUnavoidable() {
        // Given - das Beiwerk ist zu breit, um ganz drin oder ganz draussen zu sein
        let start = BackdropFraming.windowStart(
            visible: 0.6,
            essential: 0.1...0.4,
            accessories: [0.5...0.97]
        )

        // Then - so nah an der Mitte (0,2), wie das Wesentliche es zulaesst
        XCTAssertEqual(start, 0.1, accuracy: 0.0001)
    }

    func testPrefersWindowThatCropsNoneOfSeveralAccessories() {
        // Given - mittig sind beide angeschnitten; nach rechts bliebe das rechte halb
        let start = BackdropFraming.windowStart(
            visible: 0.5,
            essential: 0.4...0.5,
            accessories: [0.2...0.28, 0.7...0.9]
        )

        XCTAssertEqual(start, 0.2, accuracy: 0.0001)
    }

    func testCropsAsFewAccessoriesAsPossible() {
        // Given - das breite Beiwerk rechts ist immer angeschnitten, das linke nur in der Mitte
        let start = BackdropFraming.windowStart(
            visible: 0.5,
            essential: 0.35...0.45,
            accessories: [0.2...0.28, 0.46...1]
        )

        // Then - das linke ist ganz draussen, mit der kleinsten Bewegung aus der Mitte (0,25)
        XCTAssertEqual(start, 0.28, accuracy: 0.0001)
    }

    func testPrefersTheLeftWhenBothDirectionsAreEquallyGood() {
        // Given - links und rechts der Mitte (0,25) fehlt gleich viel, Mitte schneidet beide an
        let start = BackdropFraming.windowStart(
            visible: 0.5,
            essential: 0.4375...0.5625,
            accessories: [0.125...0.3125]
        )
        let mirrored = BackdropFraming.windowStart(
            visible: 0.5,
            essential: 0.4375...0.5625,
            accessories: [0.1875...0.3125, 0.6875...0.8125]
        )

        // Then - eindeutig, wo eine Richtung naeher liegt; bei Gleichstand nach links
        XCTAssertEqual(start, 0.3125, accuracy: 0.0001)
        XCTAssertEqual(mirrored, 0.1875, accuracy: 0.0001)
    }

    // MARK: - Flaeche

    func testPictureFillsPortraitScreenByHeight() {
        // Given - ein quadratisches Bild auf einem hohen Bildschirm
        let placement = BackdropFraming.placement(of: self.picture(), on: CGSize(width: 400, height: 800))

        // Then - volle Hoehe, seitlich beschnitten, Wesentliches (0,2-0,6) ganz sichtbar
        self.assertRect(placement.pictureRect, CGRect(x: -160, y: 0, width: 800, height: 800))
    }

    func testPictureFillsLandscapeScreenByWidth() {
        // Given - ein Bildschirm, der breiter ist als das Bild
        let placement = BackdropFraming.placement(of: self.picture(), on: CGSize(width: 800, height: 600))

        // Then - volle Breite, senkrecht mittig beschnitten
        self.assertRect(placement.pictureRect, CGRect(x: 0, y: -100, width: 800, height: 800))
    }

    func testPictureKeepsItsAspectRatio() {
        // Given - ein Bild, das doppelt so breit wie hoch ist
        let placement = BackdropFraming.placement(
            of: self.picture(aspectRatio: 2),
            on: CGSize(width: 400, height: 800)
        )

        XCTAssertEqual(placement.pictureRect.width, 1600, accuracy: 0.001)
        XCTAssertEqual(placement.pictureRect.height, 800, accuracy: 0.001)
    }

    func testFloorEdgeFollowsThePictureOnTheScreen() {
        // Given / When - Bodenkante auf drei Vierteln der Bildhoehe
        let portrait = BackdropFraming.placement(of: self.picture(), on: CGSize(width: 400, height: 800))
        let landscape = BackdropFraming.placement(of: self.picture(), on: CGSize(width: 800, height: 600))

        // Then - im Querformat verschiebt der senkrechte Beschnitt sie mit
        XCTAssertEqual(portrait.y(atPictureHeight: 0.75), 600, accuracy: 0.001)
        XCTAssertEqual(landscape.y(atPictureHeight: 0.75), 500, accuracy: 0.001)
    }

    func testCentersOnEssentialVerticallyWhenItDoesNotFit() {
        // Given - so breit, dass nur 30 % der Bildhoehe sichtbar sind, das Wesentliche braucht 40 %
        let placement = BackdropFraming.placement(of: self.picture(), on: CGSize(width: 1000, height: 300))

        // Then - oben und unten fehlt gleich viel
        let top = placement.y(atPictureHeight: 0.4)
        let bottom = placement.y(atPictureHeight: 0.8)
        XCTAssertEqual(-top, bottom - 300, accuracy: 0.001)
        XCTAssertGreaterThan(-top, 0)
    }

    func testCropStaysWhenTheTabBarFadesOut() {
        // Given - derselbe Bildschirm, einmal mit und einmal ohne Tab-Leiste
        let withTabBar = BackdropFraming.screen(
            content: CGSize(width: 390, height: 658),
            safeArea: EdgeInsets(top: 103, leading: 0, bottom: 83, trailing: 0)
        )
        let withoutTabBar = BackdropFraming.screen(
            content: CGSize(width: 390, height: 707),
            safeArea: EdgeInsets(top: 103, leading: 0, bottom: 34, trailing: 0)
        )

        // Then
        XCTAssertEqual(withTabBar, CGSize(width: 390, height: 844))
        XCTAssertEqual(
            BackdropFraming.placement(of: self.picture(), on: withTabBar),
            BackdropFraming.placement(of: self.picture(), on: withoutTabBar)
        )
    }

    func testEmptyScreenYieldsNoPicture() {
        // Given - vor dem ersten Layout ist die Flaeche noch leer
        let placement = BackdropFraming.placement(of: self.picture(), on: .zero)

        XCTAssertEqual(placement.pictureRect, .zero)
    }

    // MARK: - Helpers

    private func picture(aspectRatio: CGFloat = 1) -> BackdropPicture {
        let version = BackdropPicture.Version(imageName: "test", scrim: [])
        return BackdropPicture(
            light: version,
            dark: version,
            aspectRatio: aspectRatio,
            essentialWidth: 0.2...0.6,
            essentialHeight: 0.4...0.8,
            accessories: [],
            floorEdge: 0.75
        )
    }

    private func assertRect(
        _ actual: CGRect,
        _ expected: CGRect,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertEqual(actual.minX, expected.minX, accuracy: 0.001, file: file, line: line)
        XCTAssertEqual(actual.minY, expected.minY, accuracy: 0.001, file: file, line: line)
        XCTAssertEqual(actual.width, expected.width, accuracy: 0.001, file: file, line: line)
        XCTAssertEqual(actual.height, expected.height, accuracy: 0.001, file: file, line: line)
    }
}
