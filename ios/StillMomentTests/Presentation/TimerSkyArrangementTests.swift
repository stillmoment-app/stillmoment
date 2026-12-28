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
    /// Ein iPhone mit dem Beginn des Inhaltsbereichs: Statusleiste plus 44 pt Navigationsleiste
    private struct Phone {
        let screen: CGSize
        let contentTop: CGFloat

        init(_ width: CGFloat, _ height: CGFloat, contentTop: CGFloat) {
            self.screen = CGSize(width: width, height: height)
            self.contentTop = contentTop
        }
    }

    private enum Stage: CaseIterable {
        case preparation
        case meditation
    }

    /// Hoechster Punkt von Kissen und Kerze im Himmelsbild (Flammenspitze), unabhaengig gemessen
    private let flameTip: CGFloat = 0.7615

    private let iPhoneSE = Phone(375, 667, contentTop: 64)
    private let iPhone14 = Phone(390, 844, contentTop: 91)
    /// iPhone SE mit Anzeigezoom
    private let zoomed = Phone(320, 568, contentTop: 64)

    private var phones: [Phone] {
        [
            self.iPhoneSE,
            self.iPhone14,
            Phone(375, 812, contentTop: 94),
            Phone(393, 852, contentTop: 103),
            Phone(402, 874, contentTop: 106),
            Phone(414, 736, contentTop: 64),
            Phone(414, 896, contentTop: 92),
            Phone(420, 912, contentTop: 112),
            Phone(428, 926, contentTop: 91),
            Phone(430, 932, contentTop: 103),
            Phone(440, 956, contentTop: 106)
        ]
    }

    // MARK: - Nichts ueberdeckt Kissen, Kerze oder Flamme

    func testTextAndRoundStandBetweenCloseButtonAndFlameOnEveryIPhone() throws {
        for phone in self.phones + [self.zoomed] {
            for stage in Stage.allCases {
                // When
                let arrangement = self.arrange(stage, on: phone)

                // Then
                let name = "\(phone.screen) \(stage)"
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
        // Given - ab iOS 26 ist die Navigationsleiste 54 statt 44 pt hoch (am Simulator gemessen)
        let small = Phone(375, 667, contentTop: 74)
        let standard = Phone(390, 844, contentTop: 101)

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

    func testMoonEndsWhereTheCountdownRingEnded() {
        for phone in self.phones {
            XCTAssertEqual(
                self.arrange(.preparation, on: phone).roundBottom,
                self.arrange(.meditation, on: phone).roundBottom,
                accuracy: 0.001,
                "\(phone.screen)"
            )
        }
    }

    func testArrangementStaysWhenTheTabBarFadesOut() {
        // Given - derselbe Bildschirm, einmal mit und einmal ohne Tab-Leiste
        let withTabBar = BackdropFraming.screen(
            content: CGSize(width: 390, height: 670),
            safeArea: EdgeInsets(top: 91, leading: 0, bottom: 83, trailing: 0)
        )
        let withoutTabBar = BackdropFraming.screen(
            content: CGSize(width: 390, height: 719),
            safeArea: EdgeInsets(top: 91, leading: 0, bottom: 34, trailing: 0)
        )

        // Then
        XCTAssertEqual(
            self.arrange(.meditation, on: Phone(withTabBar.width, withTabBar.height, contentTop: 91)),
            self.arrange(.meditation, on: Phone(withoutTabBar.width, withoutTabBar.height, contentTop: 91))
        )
    }

    // MARK: - Text und Mond stehen dort, wo der Entwurf sie zeigt

    func testTextBeginsBelowTheCloseButtonAndMoonSitsJustBelowTheMiddle() {
        // When
        let arrangement = self.arrange(.meditation, on: self.iPhone14)

        // Then - 30 pt unter dem Schliessen-Knopf, Mondmitte bei etwa 52 %
        XCTAssertEqual(arrangement.textTop, 121, accuracy: 0.001)
        let moonCenter = (arrangement.roundTop + arrangement.roundBottom) / 2
        XCTAssertEqual(moonCenter / self.iPhone14.screen.height, 0.52, accuracy: 0.01)
    }

    func testArrangementHoldsWithoutAPicture() {
        for phone in self.phones {
            // When - Kulisse ohne Bild
            let arrangement = self.arrange(.meditation, on: phone, backdrop: .plain)

            // Then
            XCTAssertGreaterThan(arrangement.textTop, phone.contentTop, "\(phone.screen)")
            XCTAssertGreaterThan(
                arrangement.roundTop,
                arrangement.textTop + self.textHeight(.meditation, phone),
                "\(phone.screen)"
            )
            XCTAssertLessThan(arrangement.roundBottom, phone.screen.height, "\(phone.screen)")
        }
    }

    // MARK: - Groessen

    func testMoonIsSmallerOnSmallIPhones() {
        for phone in [self.zoomed, self.iPhoneSE, Phone(414, 736, contentTop: 64), Phone(375, 812, contentTop: 94)] {
            XCTAssertEqual(TimerSkyArrangement.moonDiameter(screenHeight: phone.screen.height), 180)
            XCTAssertEqual(TimerSkyArrangement.countdownDiameter(screenHeight: phone.screen.height), 240)
        }
        for phone in self.phones where phone.screen.height >= 844 {
            XCTAssertEqual(TimerSkyArrangement.moonDiameter(screenHeight: phone.screen.height), 220)
            XCTAssertEqual(TimerSkyArrangement.countdownDiameter(screenHeight: phone.screen.height), 280)
        }
    }

    // MARK: - Helpers

    private func arrange(
        _ stage: Stage,
        on phone: Phone,
        backdrop: TimerBackdrop = .openSky,
        textHeight: CGFloat? = nil
    ) -> TimerSkyArrangement {
        let height = phone.screen.height
        return TimerSkyArrangement(
            screenHeight: height,
            contentTop: phone.contentTop,
            skyEnd: BackdropFraming.skyEnd(of: backdrop, on: phone.screen),
            textHeight: textHeight ?? self.textHeight(stage, phone),
            roundDiameter: stage == .preparation
                ? TimerSkyArrangement.countdownDiameter(screenHeight: height)
                : TimerSkyArrangement.moonDiameter(screenHeight: height)
        )
    }

    /// Bei Standardschrift gemessen: Ueberschrift der Vorbereitung 55 pt, Zeit-Block 109 pt
    /// (Mond 180) bzw. 121 pt (Mond 220)
    private func textHeight(_ stage: Stage, _ phone: Phone) -> CGFloat {
        switch stage {
        case .preparation: 55
        case .meditation: phone.screen.height < 844 ? 109 : 121
        }
    }

    private func flame(on phone: Phone) throws -> CGFloat {
        let picture = try XCTUnwrap(TimerBackdrop.openSky.picture)
        return BackdropFraming.placement(of: picture, on: phone.screen).y(atPictureHeight: self.flameTip)
    }
}
