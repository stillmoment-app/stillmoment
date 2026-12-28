//
//  TimerBackdropTests.swift
//  Still Moment
//
//  Die mitgelieferten Kulissen des laufenden Timers (ios-073).
//
//  Die Tests merken, wenn ein Bild fehlt oder ein anderes Seitenverhaeltnis hat — nicht, wenn es
//  eine andere Szene zeigt. Wer das Himmelsbild tauscht, misst neu und passt `SkyEdges` an.
//

import SwiftUI
import UIKit
import XCTest
@testable import StillMoment

/// Am Himmelsbild gemessene Kanten, in Anteilen der Bildbreite bzw. -hoehe. Bewusst unabhaengig
/// von den Angaben der Kulisse: Wer deren Bereich zu eng fasst, faellt gegen diese Werte auf.
private enum SkyEdges {
    /// Linke Ecke der Matte bis rechter Rand des Kerzentellers
    static let group: ClosedRange<CGFloat> = 0.072...0.922
    /// Flammenspitze (dunkle Fassung) bis Unterkante der Matte mit Schatten
    static let groupHeight: ClosedRange<CGFloat> = 0.7615...0.905
}

final class TimerBackdropTests: XCTestCase {
    private let iPhoneSE = CGSize(width: 375, height: 667)

    // MARK: - Welche Kulisse gilt

    func testRunningTimerShowsTheOpenSkyByDefault() {
        XCTAssertEqual(EnvironmentValues().timerBackdrop, .openSky)
    }

    func testDarkAppearanceShowsTheNightAndLightTheMorning() throws {
        // Given
        let picture = try self.skyPicture()

        // When / Then - Bild und Schleier wechseln gemeinsam
        XCTAssertEqual(picture.version(for: .light), picture.light)
        XCTAssertEqual(picture.version(for: .dark), picture.dark)
        XCTAssertNotEqual(picture.light.imageName, picture.dark.imageName)
        XCTAssertNotEqual(picture.light.scrim, picture.dark.scrim)
    }

    // MARK: - Angaben zum Bild

    func testBothImagesShipWithTheAppInTheDescribedAspectRatio() throws {
        let picture = try self.skyPicture()

        for version in [picture.light, picture.dark] {
            let image = try XCTUnwrap(UIImage(named: version.imageName), "\(version.imageName) fehlt")
            XCTAssertEqual(image.size.width / image.size.height, picture.aspectRatio, accuracy: 0.001)
        }
    }

    func testDescriptionCoversEverythingThatMustStayVisible() throws {
        // Given
        let picture = try self.skyPicture()
        let whole: ClosedRange<CGFloat> = 0...1

        // Then - alle Bereiche liegen im Bild
        for part in [picture.essentialWidth, picture.essentialHeight] + picture.accessories {
            XCTAssertTrue(whole.contains(part.lowerBound) && whole.contains(part.upperBound), "\(part)")
        }
        // und Matte, Kissen, Kerze und Teller gehoeren ganz zum Wesentlichen
        XCTAssertLessThanOrEqual(picture.essentialWidth.lowerBound, SkyEdges.group.lowerBound)
        XCTAssertGreaterThanOrEqual(picture.essentialWidth.upperBound, SkyEdges.group.upperBound)
        XCTAssertLessThanOrEqual(picture.essentialHeight.lowerBound, SkyEdges.groupHeight.lowerBound)
        XCTAssertGreaterThanOrEqual(picture.essentialHeight.upperBound, SkyEdges.groupHeight.upperBound)
        // und der freie Himmel endet spaetestens an der Flammenspitze
        XCTAssertLessThanOrEqual(TimerBackdrop.openSky.skyEnd, SkyEdges.groupHeight.lowerBound)
    }

    func testScrimFadesOutBeforeItReachesCushionAndCandle() throws {
        let picture = try self.skyPicture()

        for version in [picture.light, picture.dark] {
            let locations = version.scrim.map(\.location)
            let opacities = version.scrim.map(\.opacity)

            // Der Schleier laeuft von oben nach unten und wird dabei nur schwaecher
            XCTAssertEqual(locations.first, 0)
            XCTAssertEqual(locations, locations.sorted())
            XCTAssertEqual(opacities, opacities.sorted(by: >))
            // und ist ueber Kissen und Kerze ausgelaufen
            XCTAssertEqual(opacities.last, 0)
            XCTAssertLessThan(try XCTUnwrap(locations.last), SkyEdges.groupHeight.lowerBound)
        }
    }

    // MARK: - Ausschnitt auf echten Bildschirmen

    func testCushionMatCandleAndDishAreFullyVisibleOnEveryIPhone() throws {
        let picture = try self.skyPicture()

        for screen in IPhoneScreens.all {
            // When
            let placement = BackdropFraming.placement(of: picture, on: screen)
            let rect = placement.pictureRect

            // Then
            XCTAssertGreaterThan(rect.minX + SkyEdges.group.lowerBound * rect.width, 0, "\(screen)")
            XCTAssertLessThan(rect.minX + SkyEdges.group.upperBound * rect.width, screen.width, "\(screen)")
            XCTAssertGreaterThan(placement.y(atPictureHeight: SkyEdges.groupHeight.lowerBound), 0, "\(screen)")
            XCTAssertLessThan(
                placement.y(atPictureHeight: SkyEdges.groupHeight.upperBound),
                screen.height,
                "\(screen)"
            )
        }
    }

    func testPictureCoversTheScreenAndLosesHeightOnlyAtTheTop() throws {
        let picture = try self.skyPicture()

        for screen in IPhoneScreens.all {
            let rect = BackdropFraming.placement(of: picture, on: screen).pictureRect

            XCTAssertLessThanOrEqual(rect.minX, 0.001, "\(screen)")
            XCTAssertGreaterThanOrEqual(rect.maxX, screen.width - 0.001, "\(screen)")
            XCTAssertLessThanOrEqual(rect.minY, 0.001, "\(screen)")
            // Der untere Bildrand ist der untere Bildschirmrand
            XCTAssertEqual(rect.maxY, screen.height, accuracy: 0.001, "\(screen)")
        }
    }

    func testIPhoneSELosesAFifthOfThePictureInTheSky() throws {
        let rect = try BackdropFraming.placement(of: self.skyPicture(), on: self.iPhoneSE).pictureRect

        XCTAssertEqual(-rect.minY / rect.height, 0.18, accuracy: 0.005)
        XCTAssertEqual(rect.width, self.iPhoneSE.width, accuracy: 0.001)
    }

    func testLargestIPhoneShowsTheWholePicture() throws {
        // Given
        let screen = CGSize(width: 440, height: 956)

        // When
        let rect = try BackdropFraming.placement(of: self.skyPicture(), on: screen).pictureRect

        // Then
        XCTAssertEqual(rect.width, screen.width, accuracy: 0.01)
        XCTAssertEqual(rect.height, screen.height, accuracy: 0.01)
    }

    // MARK: - Ende des freien Himmels

    func testSkyEndsAtTheFlameWhereverThePictureLies() {
        // Given / When - auf dem iPhone SE verschiebt der Beschnitt die Flamme nach oben
        let standard = BackdropFraming.skyEnd(of: .openSky, on: CGSize(width: 390, height: 844))
        let small = BackdropFraming.skyEnd(of: .openSky, on: self.iPhoneSE)

        // Then
        XCTAssertEqual(standard, 642, accuracy: 1)
        XCTAssertEqual(small, 473, accuracy: 1)
    }

    func testWithoutAPictureTheGradientKeepsTheArrangement() {
        // Given
        let plain = TimerBackdrop.plain
        let screen = CGSize(width: 390, height: 844)

        // Then - kein Bild, aber der Himmel endet dort, wo er mit Bild endet
        XCTAssertNil(plain.picture)
        XCTAssertEqual(
            BackdropFraming.skyEnd(of: plain, on: screen),
            BackdropFraming.skyEnd(of: .openSky, on: screen),
            accuracy: 2
        )
    }

    // MARK: - Helpers

    private func skyPicture() throws -> BackdropPicture {
        try XCTUnwrap(TimerBackdrop.openSky.picture)
    }
}
