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
