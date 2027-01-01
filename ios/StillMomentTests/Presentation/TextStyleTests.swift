//
//  TextStyleTests.swift
//  Still Moment
//
//  Unit tests fuer Typografie 2.1 (TextStyle.swift).
//
//  Acceptance-Quelle: handoffs/Typografie 2.1 - Plan.html (Sektion "Die zehn Tokens").
//

import SwiftUI
import UIKit
import XCTest
@testable import StillMoment

final class TextStyleTests: XCTestCase {
    // MARK: - System Shape

    func testHasExactlyTenTokens() {
        // Plan-Regel: zehn Tokens, niemals mehr. Ein elftes hiesse, ein Screen ist
        // falsch entworfen — nicht das System.
        XCTAssertEqual(TextStyle.allCases.count, 10)
    }

    // MARK: - Dynamic-Type-Basis pro Token

    func testTextStyleMapping() {
        XCTAssertEqual(TextStyle.display.textStyle, .largeTitle)
        XCTAssertEqual(TextStyle.title.textStyle, .largeTitle)
        XCTAssertEqual(TextStyle.screenTitle.textStyle, .title)
        XCTAssertEqual(TextStyle.section.textStyle, .title3)
        XCTAssertEqual(TextStyle.body.textStyle, .body)
        XCTAssertEqual(TextStyle.bodyEmphasis.textStyle, .body)
        XCTAssertEqual(TextStyle.bodyItalic.textStyle, .body)
        XCTAssertEqual(TextStyle.caption.textStyle, .subheadline)
        XCTAssertEqual(TextStyle.micro.textStyle, .caption2)
        XCTAssertEqual(TextStyle.eyebrow.textStyle, .caption2)
    }

    // MARK: - Base-Size pro Token (bei Dynamic-Type "Large")

    func testBaseSizesFollowPlan() {
        XCTAssertEqual(TextStyle.title.baseSize, 30)
        XCTAssertEqual(TextStyle.screenTitle.baseSize, 26)
        XCTAssertEqual(TextStyle.section.baseSize, 20)
        XCTAssertEqual(TextStyle.body.baseSize, 17)
        XCTAssertEqual(TextStyle.bodyEmphasis.baseSize, 17)
        XCTAssertEqual(TextStyle.bodyItalic.baseSize, 17)
        XCTAssertEqual(TextStyle.caption.baseSize, 14)
        XCTAssertEqual(TextStyle.micro.baseSize, 11)
        XCTAssertEqual(TextStyle.eyebrow.baseSize, 11)
    }

    // MARK: - Tracking & Casing

    func testEyebrowHasTrackedCaps() {
        XCTAssertTrue(TextStyle.eyebrow.uppercase)
        XCTAssertGreaterThan(TextStyle.eyebrow.tracking, 0)
    }

    func testOnlyEyebrowIsUppercase() {
        for token in TextStyle.allCases where token != .eyebrow {
            XCTAssertFalse(token.uppercase, "Token \(token) must not force uppercase")
        }
    }

    func testTitleAndScreenTitleHaveTighterTracking() {
        // Editorial-Display: leicht enger fuer grosse Buchstaben.
        XCTAssertLessThan(TextStyle.title.tracking, 0)
        XCTAssertLessThan(TextStyle.screenTitle.tracking, 0)
    }

    func testBodyAndCaptionHaveNoTracking() {
        XCTAssertEqual(TextStyle.body.tracking, 0)
        XCTAssertEqual(TextStyle.caption.tracking, 0)
        XCTAssertEqual(TextStyle.micro.tracking, 0)
    }

    // MARK: - Schnitt je Darstellung und "Fetter Text"

    func testSectionHeadingIsRegularOnLightAndLightOnDark() {
        for legibility in [LegibilityWeight.regular, nil] {
            XCTAssertEqual(
                TextStyle.section.effectiveFontName(legibility: legibility, colorScheme: .light),
                "Newsreader16pt-Regular"
            )
            XCTAssertEqual(
                TextStyle.section.effectiveFontName(legibility: legibility, colorScheme: .dark),
                "Newsreader16pt-Light"
            )
        }
    }

    func testBoldTextMakesSectionHeadingOneStepHeavierInBothAppearances() {
        XCTAssertEqual(
            TextStyle.section.effectiveFontName(legibility: .bold, colorScheme: .light),
            "Newsreader16pt-Medium"
        )
        XCTAssertEqual(
            TextStyle.section.effectiveFontName(legibility: .bold, colorScheme: .dark),
            "Newsreader16pt-Regular"
        )
    }

    func testOtherTokensLookTheSameInBothAppearances() {
        // Token: (Standard, "Fetter Text"). Kursiv hat keinen fetteren Schnitt.
        let expected: [TextStyle: (regular: String, bold: String)] = [
            .display: ("Newsreader16pt-Light", "Newsreader16pt-Regular"),
            .title: ("Newsreader16pt-Light", "Newsreader16pt-Regular"),
            .screenTitle: ("Newsreader16pt-Light", "Newsreader16pt-Regular"),
            .body: ("Geist-Regular", "Geist-Medium"),
            .bodyEmphasis: ("Geist-Medium", "Geist-SemiBold"),
            .bodyItalic: ("Newsreader16pt-Italic", "Newsreader16pt-Italic"),
            .caption: ("Geist-Regular", "Geist-Medium"),
            .micro: ("Geist-Regular", "Geist-Medium"),
            .eyebrow: ("Geist-Regular", "Geist-Medium")
        ]
        for token in TextStyle.allCases where token != .section {
            for colorScheme in ColorScheme.allCases {
                XCTAssertEqual(
                    token.effectiveFontName(legibility: .regular, colorScheme: colorScheme),
                    expected[token]?.regular,
                    "\(token), \(colorScheme)"
                )
                XCTAssertEqual(
                    token.effectiveFontName(legibility: .bold, colorScheme: colorScheme),
                    expected[token]?.bold,
                    "\(token), \(colorScheme), Fetter Text"
                )
            }
        }
    }

    func testEveryFontCutIsAvailableInTheApp() {
        // Fehlt ein Schnitt, zeigt iOS stillschweigend die Systemschrift.
        for token in TextStyle.allCases {
            for colorScheme in ColorScheme.allCases {
                for legibility in [LegibilityWeight.regular, .bold] {
                    let name = token.effectiveFontName(legibility: legibility, colorScheme: colorScheme)
                    XCTAssertNotNil(UIFont(name: name, size: token.baseSize), name)
                }
            }
        }
    }
}
