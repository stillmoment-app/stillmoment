//
//  BundledMeditationTests.swift
//  Still Moment
//
//  Domain tests - which recording ships for which language, and when it is added (shared-151)
//

import XCTest
@testable import StillMoment

final class BundledMeditationTests: XCTestCase {
    // MARK: - Language

    func testGermanAppGetsTheGermanRecording() {
        for localization in ["de", "de-AT"] {
            let recording = BundledMeditation.recording(appLocalization: localization)

            XCTAssertEqual(recording.title, "Atem-Meditation", localization)
            XCTAssertEqual(recording.teacher, "UCLA Mindful", localization)
            XCTAssertEqual(recording.fileName, "German-Breath.mp3", localization)
        }
    }

    func testEveryOtherLanguageGetsTheEnglishRecording() {
        for localization in ["en", "fr", nil] {
            let recording = BundledMeditation.recording(appLocalization: localization)

            XCTAssertEqual(recording.title, "Breathing Meditation", localization ?? "nil")
            XCTAssertEqual(recording.teacher, "UCLA Mindful", localization ?? "nil")
            XCTAssertEqual(recording.fileName, "01_Breathing_Meditation.mp3", localization ?? "nil")
        }
    }

    // MARK: - Once per installation

    func testAnEmptyLibraryGetsTheMeditationOnce() {
        XCTAssertEqual(BundledMeditation.delivery(alreadyDecided: false, libraryIsEmpty: true), .addToLibrary)
    }

    func testALibraryWithMeditationsGetsNothingAndIsNotAskedAgain() {
        XCTAssertEqual(
            BundledMeditation.delivery(alreadyDecided: false, libraryIsEmpty: false),
            .onlyRememberDecision
        )
    }

    func testOnceDecidedNothingEverHappensAgain() {
        XCTAssertEqual(BundledMeditation.delivery(alreadyDecided: true, libraryIsEmpty: true), .nothing)
        XCTAssertEqual(BundledMeditation.delivery(alreadyDecided: true, libraryIsEmpty: false), .nothing)
    }
}
