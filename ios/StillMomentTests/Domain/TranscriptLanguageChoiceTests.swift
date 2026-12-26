//
//  TranscriptLanguageChoiceTests.swift
//  Still Moment
//
//  Tests fuer die Sprachwahl des gesprochenen Texts (ios-067).
//

import XCTest
@testable import StillMoment

final class TranscriptLanguageChoiceTests: XCTestCase {
    func testTheMoreConfidentlyRecognizedLanguageWins() {
        // Given — an English meditation in a German app
        let probes = [
            TranscriptProbe(language: .german, confidence: 0.41),
            TranscriptProbe(language: .english, confidence: 0.87)
        ]

        // When
        let chosen = TranscriptLanguageChoice.language(for: probes, appLanguage: .german)

        // Then
        XCTAssertEqual(chosen, .english)
    }

    func testTheOrderOfTheProbesDoesNotMatter() {
        let probes = [
            TranscriptProbe(language: .english, confidence: 0.3),
            TranscriptProbe(language: .german, confidence: 0.9)
        ]

        XCTAssertEqual(TranscriptLanguageChoice.language(for: probes, appLanguage: .english), .german)
    }

    func testOnATieTheAppLanguageWins() {
        let probes = [
            TranscriptProbe(language: .german, confidence: 0.5),
            TranscriptProbe(language: .english, confidence: 0.5)
        ]

        XCTAssertEqual(TranscriptLanguageChoice.language(for: probes, appLanguage: .english), .english)
        XCTAssertEqual(TranscriptLanguageChoice.language(for: probes, appLanguage: .german), .german)
    }

    func testASingleAvailableLanguageIsTaken() {
        // Given — the device can only recognize English, the app runs in German
        let probes = [TranscriptProbe(language: .english, confidence: 0.1)]

        XCTAssertEqual(TranscriptLanguageChoice.language(for: probes, appLanguage: .german), .english)
    }

    func testWithoutAnyProbeNoLanguageIsChosen() {
        XCTAssertNil(TranscriptLanguageChoice.language(for: [], appLanguage: .german))
    }

    // MARK: - App language and probing order

    func testAGermanAppProbesGermanFirst() {
        XCTAssertEqual(TranscriptLanguage(appLocalization: "de"), .german)
        XCTAssertEqual(TranscriptLanguage.candidates(appLanguageFirst: .german), [.german, .english])
    }

    func testAnyOtherAppLanguageProbesEnglishFirst() {
        XCTAssertEqual(TranscriptLanguage(appLocalization: "en"), .english)
        XCTAssertEqual(TranscriptLanguage(appLocalization: nil), .english)
        XCTAssertEqual(TranscriptLanguage.candidates(appLanguageFirst: .english), [.english, .german])
    }

    // MARK: - Reihenfolge beim Antesten

    func testTheAppLanguageIsProbedFirstWhenBothLanguagesAreReady() {
        let order = TranscriptLanguageChoice.probeOrder(
            appLanguage: .english,
            availabilities: [.german: .ready, .english: .ready]
        )

        XCTAssertEqual(order, [.english, .german])
    }

    func testALanguageWhoseModelIsMissingIsProbedBeforeAReadyOne() {
        // Given — the app language is ready, the other one still needs its language model
        let order = TranscriptLanguageChoice.probeOrder(
            appLanguage: .german,
            availabilities: [.german: .ready, .english: .languageModelMissing]
        )

        // Then — if the model cannot be loaded, that shows before any work was done in vain
        XCTAssertEqual(order, [.english, .german])
    }

    func testTheAppLanguageIsProbedFirstWhenBothModelsAreMissing() {
        let order = TranscriptLanguageChoice.probeOrder(
            appLanguage: .german,
            availabilities: [.german: .languageModelMissing, .english: .languageModelMissing]
        )

        XCTAssertEqual(order, [.german, .english])
    }

    func testALanguageTheDeviceCanNeverRecognizeIsNotProbed() {
        let order = TranscriptLanguageChoice.probeOrder(
            appLanguage: .german,
            availabilities: [.german: .never, .english: .ready]
        )

        XCTAssertEqual(order, [.english])
    }
}
