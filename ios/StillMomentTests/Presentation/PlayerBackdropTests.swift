//
//  PlayerBackdropTests.swift
//  Still Moment
//
//  Die mitgelieferten Kulissen des Players (ios-068).
//
//  Die Tests merken, wenn ein Bild fehlt oder ein anderes Seitenverhaeltnis hat — nicht, wenn es
//  eine andere Szene zeigt. Wer das Raumbild tauscht, misst neu und passt `RoomEdges` an.
//

import SwiftUI
import UIKit
import XCTest
@testable import StillMoment

/// Am Raumbild gemessene Kanten, in Anteilen der Bildbreite bzw. -hoehe. Bewusst unabhaengig von
/// den Angaben der Kulisse: Wer deren Bereich zu eng fasst, faellt gegen diese Werte auf.
private enum RoomEdges {
    /// Kerzenschale links bis rechte Ecke der Matte
    static let group: ClosedRange<CGFloat> = 0.215...0.653
    /// Kerze rechts mit beiden Schalen
    static let candle: ClosedRange<CGFloat> = 0.698...0.772
    /// Spitze der hoechsten Flamme bis Unterkante der Matte
    static let groupHeight: ClosedRange<CGFloat> = 0.664...0.815
}

final class PlayerBackdropTests: XCTestCase {
    /// Hochformat-Groessen aller iPhones ab iOS 16, dazu 320 x 568 (Anzeigezoom)
    private let iPhoneScreens: [CGSize] = [
        CGSize(width: 320, height: 568),
        CGSize(width: 375, height: 667),
        CGSize(width: 375, height: 812),
        CGSize(width: 390, height: 844),
        CGSize(width: 393, height: 852),
        CGSize(width: 402, height: 874),
        CGSize(width: 414, height: 736),
        CGSize(width: 414, height: 896),
        CGSize(width: 420, height: 912),
        CGSize(width: 428, height: 926),
        CGSize(width: 430, height: 932),
        CGSize(width: 440, height: 956)
    ]

    // MARK: - Welche Kulisse gilt

    func testPlayerShowsTheRoomByDefault() {
        XCTAssertEqual(EnvironmentValues().playerBackdrop, .room)
    }

    func testRoomFollowsTheAppearance() throws {
        // Given
        let picture = try self.roomPicture()

        // When / Then - Bild und Schleier wechseln gemeinsam
        XCTAssertEqual(picture.version(for: .light), picture.light)
        XCTAssertEqual(picture.version(for: .dark), picture.dark)
        XCTAssertNotEqual(picture.light.imageName, picture.dark.imageName)
        XCTAssertNotEqual(picture.light.scrim, picture.dark.scrim)
    }

    func testScrimIsStrongestAtTheTopWhereTheTextStands() throws {
        let picture = try self.roomPicture()

        for version in [picture.light, picture.dark] {
            let top = try XCTUnwrap(version.scrim.first)
            XCTAssertEqual(top.location, 0)
            XCTAssertEqual(top.opacity, version.scrim.map(\.opacity).max())
        }
    }

    // MARK: - Angaben zum Bild

    func testRoomDescriptionIsConsistent() throws {
        // Given
        let picture = try self.roomPicture()
        let whole: ClosedRange<CGFloat> = 0...1

        // Then - alle Bereiche liegen im Bild
        for part in [picture.essentialWidth, picture.essentialHeight] + picture.accessories {
            XCTAssertTrue(whole.contains(part.lowerBound) && whole.contains(part.upperBound), "\(part)")
        }
        // und Beiwerk gehoert nicht zum Wesentlichen
        for accessory in picture.accessories {
            XCTAssertFalse(accessory.overlaps(picture.essentialWidth))
        }
        // und Kissen und Kerzen stehen auf dem Boden, nicht an der Wand
        XCTAssertLessThan(PlayerBackdrop.room.floorEdge, RoomEdges.groupHeight.lowerBound)
        // und der Schleier laeuft von oben nach unten
        for version in [picture.light, picture.dark] {
            let locations = version.scrim.map(\.location)
            XCTAssertEqual(locations, locations.sorted())
            XCTAssertTrue(locations.allSatisfy(whole.contains))
        }
    }

    func testBothImagesShipWithTheAppInTheDescribedAspectRatio() throws {
        let picture = try self.roomPicture()

        for version in [picture.light, picture.dark] {
            let image = try XCTUnwrap(UIImage(named: version.imageName), "\(version.imageName) fehlt")
            XCTAssertEqual(image.size.width / image.size.height, picture.aspectRatio, accuracy: 0.001)
        }
    }

    // MARK: - Ausschnitt auf echten Bildschirmen

    func testGroupIsFullyVisibleAndCandleNeverCroppedOnEveryIPhone() throws {
        let picture = try self.roomPicture()

        for screen in self.iPhoneScreens {
            // When
            let visible = self.visibleWidth(of: picture, on: screen)

            // Then - Kerzen, Kissen und Matte ganz drin, die Kerze rechts ganz draussen
            XCTAssertLessThan(visible.lowerBound, RoomEdges.group.lowerBound, "\(screen)")
            XCTAssertGreaterThan(visible.upperBound, RoomEdges.group.upperBound, "\(screen)")
            XCTAssertLessThan(visible.upperBound, RoomEdges.candle.lowerBound, "\(screen)")
        }
    }

    func testPictureCoversTheScreenInEveryFormat() throws {
        let picture = try self.roomPicture()
        let others = [
            CGSize(width: 820, height: 1180),
            CGSize(width: 1180, height: 820),
            CGSize(width: 320, height: 1000)
        ]

        for screen in self.iPhoneScreens + others {
            let rect = BackdropFraming.placement(of: picture, on: screen).pictureRect

            XCTAssertLessThanOrEqual(rect.minX, 0.001, "\(screen)")
            XCTAssertLessThanOrEqual(rect.minY, 0.001, "\(screen)")
            XCTAssertGreaterThanOrEqual(rect.maxX, screen.width - 0.001, "\(screen)")
            XCTAssertGreaterThanOrEqual(rect.maxY, screen.height - 0.001, "\(screen)")
        }
    }

    func testCropOnIPhoneMovesToTheLeftAsDesigned() throws {
        // Given / When
        let visible = try self.visibleWidth(of: self.roomPicture(), on: CGSize(width: 390, height: 844))

        // Then - 20,4 % bis 66,6 % der Bildbreite
        XCTAssertEqual(visible.lowerBound, 0.204, accuracy: 0.001)
        XCTAssertEqual(visible.upperBound, 0.666, accuracy: 0.001)
    }

    func testCropOnIPhoneSEEndsAtTheCandle() throws {
        // Given
        let picture = try self.roomPicture()

        // When
        let visible = self.visibleWidth(of: picture, on: CGSize(width: 375, height: 667))

        // Then - so weit rechts wie moeglich, ohne die Kerze anzuschneiden
        XCTAssertLessThan(visible.upperBound, RoomEdges.candle.lowerBound)
        XCTAssertEqual(visible.upperBound, RoomEdges.candle.lowerBound, accuracy: 0.002)
    }

    func testWideScreensShowTheCandleToo() throws {
        // Given
        let picture = try self.roomPicture()

        // When
        let portrait = self.visibleWidth(of: picture, on: CGSize(width: 820, height: 1180))
        let landscape = self.visibleWidth(of: picture, on: CGSize(width: 1180, height: 820))

        // Then - hochkant mittig, quer in voller Breite
        XCTAssertEqual(portrait.lowerBound, 1 - portrait.upperBound, accuracy: 0.0001)
        XCTAssertGreaterThan(portrait.upperBound, RoomEdges.candle.upperBound)
        XCTAssertEqual(landscape.lowerBound, 0, accuracy: 0.0001)
        XCTAssertEqual(landscape.upperBound, 1, accuracy: 0.0001)
    }

    func testLandscapeKeepsCandlesAndMatInView() throws {
        // Given
        let picture = try self.roomPicture()
        let screen = CGSize(width: 1180, height: 820)

        // When
        let placement = BackdropFraming.placement(of: picture, on: screen)

        // Then
        XCTAssertGreaterThanOrEqual(placement.y(atPictureHeight: RoomEdges.groupHeight.lowerBound), 0)
        XCTAssertLessThanOrEqual(placement.y(atPictureHeight: RoomEdges.groupHeight.upperBound), screen.height)
    }

    func testGroupIsCenteredOnScreensNarrowerThanTheGroup() throws {
        // Given
        let picture = try self.roomPicture()

        // When
        let visible = self.visibleWidth(of: picture, on: CGSize(width: 320, height: 1000))

        // Then - links und rechts fehlt gleich viel
        XCTAssertEqual(
            visible.lowerBound - picture.essentialWidth.lowerBound,
            picture.essentialWidth.upperBound - visible.upperBound,
            accuracy: 0.0001
        )
    }

    // MARK: - Bodenkante

    func testFloorEdgeSitsWhereTheWallEndsInThePicture() {
        // Given / When - auf dem iPhone fuellt das Bild die ganze Hoehe
        let edge = BackdropFraming.floorEdge(of: .room, on: CGSize(width: 390, height: 844))

        // Then - 64,5 % von 844
        XCTAssertEqual(edge, 544, accuracy: 1)
    }

    func testLayoutKeepsItsFloorEdgeWithoutAPicture() {
        // Given - eine Kulisse ohne Bild
        for screen in self.iPhoneScreens {
            // When
            let edge = BackdropFraming.floorEdge(of: .plain, on: screen)

            // Then - Wellenform oben, Knopf unten: die Anordnung bleibt wie beim Raumbild
            XCTAssertEqual(edge, BackdropFraming.floorEdge(of: .room, on: screen), accuracy: 1, "\(screen)")
        }
    }

    // MARK: - Cover auf dem Sperrbildschirm (ios-069)

    func testLockScreenCoverOfTheRoomShowsCushionAndCandlesInFull() throws {
        for appearance in [ColorScheme.light, .dark] {
            // When
            let crop = try XCTUnwrap(PlayerBackdrop.room.lockScreenCover(for: appearance)).crop

            // Then - die gemessene Gruppe liegt mit Luft zu jeder Seite im Cover
            let air = crop.width * 0.05
            XCTAssertLessThan(crop.x + air, RoomEdges.group.lowerBound)
            XCTAssertGreaterThan(crop.x + crop.width - air, RoomEdges.group.upperBound)
            XCTAssertLessThan(crop.y + air, RoomEdges.groupHeight.lowerBound)
            XCTAssertGreaterThan(crop.y + crop.height - air, RoomEdges.groupHeight.upperBound)
        }
    }

    func testLockScreenCoverOfTheRoomLeavesTheSingleCandleOut() throws {
        let crop = try XCTUnwrap(PlayerBackdrop.room.lockScreenCover(for: .light)).crop

        XCTAssertLessThan(crop.x + crop.width, RoomEdges.candle.lowerBound)
    }

    func testLockScreenCoverFollowsTheAppearance() throws {
        // Given
        let picture = try self.roomPicture()

        // When
        let light = try XCTUnwrap(PlayerBackdrop.room.lockScreenCover(for: .light))
        let dark = try XCTUnwrap(PlayerBackdrop.room.lockScreenCover(for: .dark))

        // Then - dieselbe Fassung wie im Player, derselbe Ausschnitt
        XCTAssertEqual(light.imageName, picture.light.imageName)
        XCTAssertEqual(dark.imageName, picture.dark.imageName)
        XCTAssertEqual(light.crop, dark.crop)
    }

    func testLockScreenCoverIsLargeEnoughForFullScreen() throws {
        for appearance in [ColorScheme.light, .dark] {
            // Given
            let cover = try XCTUnwrap(PlayerBackdrop.room.lockScreenCover(for: appearance))
            let image = try XCTUnwrap(UIImage(named: cover.imageName))

            // Then - das breiteste iPhone hat 1320 Pixel; darunter waere das Vollbild sichtbar unscharf
            XCTAssertGreaterThanOrEqual(image.size.width * image.scale * cover.crop.width, 1200)
        }
    }

    func testReplacedPictureMovesTheCoverToItsEssentialPart() throws {
        // Given - eine andere Kulisse, deren wesentlicher Bereich rechts oben liegt
        let version = BackdropPicture.Version(imageName: "garden", scrim: [])
        let garden = PlayerBackdrop(
            id: "garden",
            picture: BackdropPicture(
                light: version,
                dark: version,
                aspectRatio: 1.5,
                essentialWidth: 0.6...0.8,
                essentialHeight: 0.2...0.4,
                accessories: []
            ),
            floorEdge: 0.5
        )

        // When
        let cover = try XCTUnwrap(garden.lockScreenCover(for: .light))

        // Then - das Cover zeigt dieses Bild, mittig um diesen Bereich
        XCTAssertEqual(cover.imageName, "garden")
        XCTAssertEqual(cover.crop.x + cover.crop.width / 2, 0.7, accuracy: 0.0001)
        XCTAssertEqual(cover.crop.y + cover.crop.height / 2, 0.3, accuracy: 0.0001)
    }

    func testBackdropWithoutPictureHasNoLockScreenCover() {
        XCTAssertNil(PlayerBackdrop.plain.lockScreenCover(for: .light))
        XCTAssertNil(PlayerBackdrop.plain.lockScreenCover(for: .dark))
    }

    // MARK: - Helpers

    private func roomPicture() throws -> BackdropPicture {
        try XCTUnwrap(PlayerBackdrop.room.picture)
    }

    /// Sichtbarer Teil der Bildbreite in Anteilen
    private func visibleWidth(of picture: BackdropPicture, on screen: CGSize) -> ClosedRange<CGFloat> {
        let rect = BackdropFraming.placement(of: picture, on: screen).pictureRect
        let start = -rect.minX / rect.width
        return start...(start + screen.width / rect.width)
    }
}
