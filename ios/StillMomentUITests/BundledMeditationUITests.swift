//
//  BundledMeditationUITests.swift
//  Still Moment
//
//  UI Tests for the meditation that ships with the app (shared-151)
//

import XCTest

final class BundledMeditationUITests: XCTestCase {
    // MARK: Internal

    // swiftlint:disable:next implicitly_unwrapped_optional
    var app: XCUIApplication!

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        self.app = XCUIApplication()
    }

    override func tearDown() {
        self.app = nil
        super.tearDown()
    }

    // MARK: - First launch

    func testFirstLaunchShowsExactlyOneMeditationWithoutAnyMarking() {
        // Given / When
        self.launch()

        // Then
        XCTAssertTrue(self.app.staticTexts["Breathing Meditation"].waitForExistence(timeout: 5))
        XCTAssertTrue(self.app.staticTexts["UCLA Mindful"].exists)
        XCTAssertFalse(self.app.buttons["library.button.import.emptyState"].exists)

        XCTAssertEqual(
            self.app.cells.staticTexts.allElementsBoundByIndex.map(\.label),
            ["UCLA Mindful", "Breathing Meditation", "5:31"],
            "One teacher with one meditation: title and duration, nothing else"
        )
        XCTAssertEqual(self.app.cells.images.count, 1, "Only the play button")
    }

    func testLibraryIsEmptyWhenTheLaunchAsksForIt() {
        // Given / When
        self.launch(arguments: [TestLaunchArguments.emptyLibrary])

        // Then
        XCTAssertTrue(self.app.buttons["library.button.import.emptyState"].waitForExistence(timeout: 5))
        XCTAssertFalse(self.app.staticTexts["Breathing Meditation"].exists)
    }

    // MARK: - Attribution

    func testSoundAttributionsNameTheMeditation() {
        // Given
        self.launch()

        // When
        self.openSoundAttributions()

        // Then
        self.assertAttributionIsShown()
    }

    func testSoundAttributionsNameTheMeditationEvenIfTheLibraryIsEmpty() {
        // Given
        self.launch(arguments: [TestLaunchArguments.emptyLibrary])

        // When
        self.openSoundAttributions()

        // Then
        self.assertAttributionIsShown()
    }

    // MARK: Private

    private func launch(arguments: [String] = []) {
        self.app.launchArguments = [
            "-AppleLanguages", "(en)",
            TestLaunchArguments.useTestStorage
        ] + arguments
        self.app.launch()
        XCTAssertTrue(self.app.wait(for: .runningForeground, timeout: 5))
    }

    private func openSoundAttributions() {
        self.app.tabBars.buttons["Settings"].tap()
        let row = self.app.buttons["app.settings.row.soundAttributions"]
        XCTAssertTrue(row.waitForExistence(timeout: 3))
        row.tap()
        XCTAssertTrue(self.app.staticTexts["Gong Sounds"].waitForExistence(timeout: 3))
        self.app.swipeUp()
    }

    private func assertAttributionIsShown(file: StaticString = #filePath, line: UInt = #line) {
        // Title, author and copyright are read out as one element
        let credit = self.app.descendants(matching: .any)["soundAttributions.bundledMeditation.credit"]
        XCTAssertTrue(credit.waitForExistence(timeout: 3), file: file, line: line)
        for text in ["Breathing Meditation", "UCLA Mindful", "© The Regents of the University of California"] {
            XCTAssertTrue(credit.label.contains(text), "\(text) missing in \(credit.label)", file: file, line: line)
        }

        let license = self.app.descendants(matching: .any)["soundAttributions.bundledMeditation.license"]
        XCTAssertTrue(license.isHittable, file: file, line: line)
        XCTAssertEqual(license.label, "License: CC BY-NC-ND 4.0", file: file, line: line)

        let source = self.app.descendants(matching: .any)["soundAttributions.bundledMeditation.source"]
        XCTAssertTrue(source.isHittable, file: file, line: line)
        XCTAssertEqual(source.label, "Source at UCLA Mindful", file: file, line: line)
    }
}
