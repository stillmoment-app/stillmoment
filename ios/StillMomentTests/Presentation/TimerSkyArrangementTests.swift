//
//  TimerSkyArrangementTests.swift
//  Still Moment
//
//  Wo Text und Rund (Mond oder Countdown-Ring) des laufenden Timers im Himmel stehen (ios-073).
//

import SwiftUI
import XCTest
@testable import StillMoment

final class TimerSkyArrangementTests: XCTestCase {
    private enum Stage: CaseIterable {
        case preparation
        case meditation
    }

    private let phones = IPhoneScreens.standard
    private let iPhoneSE = IPhoneScreens.iPhoneSE
    private let iPhone14 = IPhoneScreens.iPhone14
    private let zoomed = IPhoneScreens.zoomed

    // MARK: - Nichts ueberdeckt Kissen, Kerze oder Flamme

    func testTextAndRoundStandBetweenCloseButtonAndFlameOnEveryIPhone() throws {
        for phone in self.phones + [self.zoomed] {
            for stage in Stage.allCases {
                // When
                let arrangement = self.arrange(stage, on: phone)

                // Then
                let name = "\(phone.size) \(stage)"
                XCTAssertGreaterThan(arrangement.textTop, phone.contentTop, name)
                XCTAssertGreaterThan(arrangement.roundTop, arrangement.textTop + self.textHeight(stage, phone), name)
                XCTAssertLessThan(arrangement.roundBottom, try self.flame(on: phone), name)
            }
        }
    }

    func testSkyStaysFreeAboveTheFlameAsDesigned() throws {
        for stage in Stage.allCases {
            // When
            let standard = self.arrange(stage, on: self.iPhone14)
            let small = self.arrange(stage, on: self.iPhoneSE)

            // Then
            XCTAssertGreaterThanOrEqual(try self.flame(on: self.iPhone14) - standard.roundBottom, 90)
            XCTAssertGreaterThanOrEqual(try self.flame(on: self.iPhoneSE) - small.roundBottom, 70)
        }
    }

    func testSkyStaysFreeBelowTheTallerNavigationBarOfIOS26() throws {
        // Given
        let small = self.iPhoneSE.withTallNavigationBar
        let standard = self.iPhone14.withTallNavigationBar

        for stage in Stage.allCases {
            // When
            let onSmall = self.arrange(stage, on: small)
            let onStandard = self.arrange(stage, on: standard)

            // Then
            XCTAssertGreaterThanOrEqual(try self.flame(on: small) - onSmall.roundBottom, 70)
            XCTAssertGreaterThanOrEqual(try self.flame(on: standard) - onStandard.roundBottom, 90)
            XCTAssertGreaterThan(onSmall.textTop, small.contentTop)
            XCTAssertGreaterThan(onSmall.roundTop, onSmall.textTop + self.textHeight(stage, small))
        }
    }

    func testLargeTextTakesRoomFromTheSkyButNeverReachesTheFlame() throws {
        // Given - auf dem kleinsten iPhone ein Textblock, der doppelt so hoch ist wie ueblich
        let normal = self.arrange(.meditation, on: self.iPhoneSE)
        let doubled = 2 * self.textHeight(.meditation, self.iPhoneSE)

        // When
        let large = self.arrange(.meditation, on: self.iPhoneSE, textHeight: doubled)

        // Then - der Himmel schrumpft, das Rund bleibt ueber der Flamme
        XCTAssertGreaterThan(large.roundBottom, normal.roundBottom)
        XCTAssertLessThan(large.roundBottom, try self.flame(on: self.iPhoneSE))
        XCTAssertGreaterThan(large.textTop, self.iPhoneSE.contentTop)
    }

    // MARK: - Kein Sprung

    func testMoonEndsWhereTheCountdownRingEndedAtStandardTextSize() {
        for phone in self.phones + self.phones.map(\.withTallNavigationBar) {
            XCTAssertEqual(
                self.arrange(.preparation, on: phone).roundBottom,
                self.arrange(.meditation, on: phone).roundBottom,
                accuracy: 0.001,
                "\(phone)"
            )
        }
    }

    // MARK: - Text und Mond stehen dort, wo der Entwurf sie zeigt

    func testTextBeginsBelowTheCloseButtonAndMoonSitsJustBelowTheMiddle() {
        // When
        let arrangement = self.arrange(.meditation, on: self.iPhone14)

        // Then - 30 pt unter dem Schliessen-Knopf, Mondmitte bei etwa 52 %
        XCTAssertEqual(arrangement.textTop, 121, accuracy: 0.001)
        let moonCenter = (arrangement.roundTop + arrangement.roundBottom) / 2
        XCTAssertEqual(moonCenter / self.iPhone14.size.height, 0.52, accuracy: 0.01)
    }

    func testArrangementHoldsWithoutAPicture() {
        for phone in self.phones {
            // When - Kulisse ohne Bild
            let arrangement = self.arrange(.meditation, on: phone, backdrop: .plain)

            // Then
            XCTAssertGreaterThan(arrangement.textTop, phone.contentTop, "\(phone.size)")
            XCTAssertGreaterThan(
                arrangement.roundTop,
                arrangement.textTop + self.textHeight(.meditation, phone),
                "\(phone.size)"
            )
            XCTAssertLessThan(arrangement.roundBottom, phone.size.height, "\(phone.size)")
        }
    }

    // MARK: - Groessen

    func testMoonIsSmallerOnSmallIPhones() {
        for phone in [self.zoomed] + self.phones {
            let isSmall = self.hasScarceSky(phone)
            XCTAssertEqual(TimerSkyArrangement.moonDiameter(screenHeight: phone.size.height), isSmall ? 180 : 220)
            XCTAssertEqual(TimerSkyArrangement.countdownDiameter(screenHeight: phone.size.height), isSmall ? 240 : 280)
        }
    }

    func testTextGrowsWithoutLimitExceptWhereTheSkyIsScarce() {
        for phone in [self.zoomed] + self.phones {
            // When
            let largest = TimerSkyArrangement.largestTextSize(screenHeight: phone.size.height)

            // Then - begrenzt nur dort, wo auch Mond und Ring kleiner sind
            XCTAssertEqual(largest, self.hasScarceSky(phone) ? .accessibility2 : .accessibility5, "\(phone)")
        }
    }

    // MARK: - Helpers

    private func arrange(
        _ stage: Stage,
        on phone: IPhoneScreen,
        backdrop: TimerBackdrop = .openSky,
        textHeight: CGFloat? = nil
    ) -> TimerSkyArrangement {
        let height = phone.size.height
        return TimerSkyArrangement(
            screenHeight: height,
            contentTop: phone.contentTop,
            skyEnd: BackdropFraming.skyEnd(of: backdrop, on: phone.size),
            textHeight: textHeight ?? self.textHeight(stage, phone),
            roundDiameter: stage == .preparation
                ? TimerSkyArrangement.countdownDiameter(screenHeight: height)
                : TimerSkyArrangement.moonDiameter(screenHeight: height)
        )
    }

    /// iPhone SE (auch mit Anzeigezoom), 8 Plus und 13 mini
    private func hasScarceSky(_ phone: IPhoneScreen) -> Bool {
        [568, 667, 736, 812].contains(phone.size.height)
    }

    /// Bei Standardschrift gemessen: Ueberschrift der Vorbereitung 55 pt, Zeit-Block 109 pt
    /// (Mond 180) bzw. 121 pt (Mond 220)
    private func textHeight(_ stage: Stage, _ phone: IPhoneScreen) -> CGFloat {
        switch stage {
        case .preparation: 55
        case .meditation: phone.size.height < 844 ? 109 : 121
        }
    }

    private func flame(on phone: IPhoneScreen) throws -> CGFloat {
        let picture = try XCTUnwrap(TimerBackdrop.openSky.picture)
        return BackdropFraming.placement(of: picture, on: phone.size).y(atPictureHeight: SkyMeasurements.flameTip)
    }
}
