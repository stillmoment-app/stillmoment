//
//  LibraryFlowUITests.swift
//  Still Moment
//
//  UI Tests for Guided Meditations Library and Player features (ios-012)
//

import XCTest

final class LibraryFlowUITests: XCTestCase {
    // swiftlint:disable:next implicitly_unwrapped_optional
    var app: XCUIApplication!

    override func setUp() {
        super.setUp()
        continueAfterFailure = false

        self.app = XCUIApplication()
        self.app.launchArguments = [
            "-AppleLanguages", "(en)", // Force English for consistent testing
            "-DisablePreparation", // Skip preparation phase for faster, more reliable tests
            TestLaunchArguments.useTestStorage, // Storage of its own, independent of the simulator's data
            TestLaunchArguments.emptyLibrary // Without the meditation that ships with the app
        ]

        self.app.launch()

        // Force portrait orientation
        XCUIDevice.shared.orientation = .portrait

        // Wait for app to be fully ready after launch
        let appReady = self.app.wait(for: .runningForeground, timeout: 5)
        XCTAssertTrue(appReady, "App should be running in foreground after launch")
    }

    override func tearDown() {
        self.app = nil
        super.tearDown()
    }

    // MARK: - Helper Methods

    /// Find tab button by localized label (TabBar buttons use labels, not identifiers)
    private func timerTab() -> XCUIElement {
        self.app.tabBars.buttons["Timer"]
    }

    private func libraryTab() -> XCUIElement {
        self.app.tabBars.buttons["Meditations"]
    }

    /// Ensure we're on the Timer tab (app remembers last tab via @AppStorage)
    private func navigateToTimerTab() {
        let timerTab = self.timerTab()
        if timerTab.exists, !timerTab.isSelected {
            timerTab.tap()
            _ = self.app.buttons["timer.button.start"].waitForExistence(timeout: 2.0)
        }
    }

    /// Ensure we're on the Library tab
    private func navigateToLibraryTab() {
        let libraryTab = self.libraryTab()
        if libraryTab.exists, !libraryTab.isSelected {
            libraryTab.tap()
        }
        // Wait for Library content to load
        _ = self.app.buttons["library.button.add"].waitForExistence(timeout: 3.0)
    }

    /// Tap a button and wait for it first.
    private func tapButton(_ identifier: String, file: StaticString = #filePath, line: UInt = #line) {
        let button = self.app.buttons[identifier]
        XCTAssertTrue(button.waitForExistence(timeout: 3.0), "\(identifier) missing", file: file, line: line)
        button.tap()
    }

    /// The back button is the leading button in the navigation bar.
    private func goBack() {
        let backButton = self.app.navigationBars.buttons.element(boundBy: 0)
        XCTAssertTrue(backButton.waitForExistence(timeout: 2.0), "Back button should exist")
        backButton.tap()
    }

    private func assertText(
        _ identifier: String,
        reads text: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let element = self.app.descendants(matching: .any)[identifier].firstMatch
        XCTAssertTrue(element.waitForExistence(timeout: 3.0), "\(identifier) missing", file: file, line: line)
        XCTAssertEqual(element.label, text, file: file, line: line)
    }

    // MARK: - Flow Test 1: Tab Navigation

    /// Tests tab navigation between Timer and Library
    func testTabNavigationFlow() {
        // Navigate to Timer first (app may remember last tab)
        self.navigateToTimerTab()

        XCTContext.runActivity(named: "Verify Timer tab content") { _ in
            // Timer tab should be selected
            let timerTab = self.timerTab()
            XCTAssertTrue(timerTab.exists, "Timer tab should exist")
            XCTAssertTrue(timerTab.isSelected, "Timer tab should be selected")

            // Start button should be visible (Timer view)
            let startButton = self.app.buttons["timer.button.start"]
            XCTAssertTrue(startButton.exists, "Start button should be visible on Timer tab")
        }

        XCTContext.runActivity(named: "Navigate to Library tab") { _ in
            let libraryTab = self.libraryTab()
            XCTAssertTrue(libraryTab.exists, "Library tab should exist")
            libraryTab.tap()

            // Library tab should be selected
            XCTAssertTrue(libraryTab.waitForExistence(timeout: 2.0))

            XCTAssertTrue(
                self.app.buttons["library.button.add"].waitForExistence(timeout: 3.0),
                "Add button should be visible on Library tab"
            )
        }

        XCTContext.runActivity(named: "Navigate back to Timer tab") { _ in
            self.timerTab().tap()

            // Start button should be visible again
            let startButton = self.app.buttons["timer.button.start"]
            XCTAssertTrue(
                startButton.waitForExistence(timeout: 2.0),
                "Start button should be visible after returning to Timer"
            )
        }
    }

    // MARK: - Flow Test 2: Empty library (shared-152)

    func testEmptyLibraryShowsTwoWaysOnAndOnlyThePlusInTheHeader() {
        self.navigateToLibraryTab()

        self.assertText("library.path.find", reads: "I'm looking for meditations, Recommendations to get started")
        self.assertText(
            "library.path.own",
            reads: "I already have recordings, On your device, from a website, from a podcast"
        )
        self.assertText("library.button.add", reads: "Add meditation")
        XCTAssertTrue(self.app.staticTexts["How your collection grows"].exists)

        XCTAssertFalse(self.app.staticTexts["library.intro"].exists)
        XCTAssertFalse(self.app.textFields["library.search.field"].exists, "Nothing to search")
        XCTAssertFalse(self.app.buttons["library.button.help"].exists, "The ways on are already there")
    }

    // MARK: - Flow Test 3: Setting Rows

    /// Tests navigation from settings list rows into their detail views (shared-089)
    func testSettingRowsFlow() {
        // Navigate to Timer first (app may remember last tab)
        self.navigateToTimerTab()

        XCTContext.runActivity(named: "Verify all four setting rows exist") { _ in
            for identifier in [
                "timer.row.preparation",
                "timer.row.gong",
                "timer.row.interval",
                "timer.row.background"
            ] {
                let row = self.app.buttons[identifier]
                XCTAssertTrue(row.waitForExistence(timeout: 2.0), "\(identifier) should exist")
            }
        }

        XCTContext.runActivity(named: "Open Interval Gongs detail view") { _ in
            self.app.buttons["timer.row.interval"].tap()

            // The interval gongs editor exposes its toggle via this identifier
            let intervalToggle = self.app.switches["praxis.editor.toggle.intervalGongs"]
            XCTAssertTrue(
                intervalToggle.waitForExistence(timeout: 3.0),
                "Interval gongs editor should appear"
            )
        }

        XCTContext.runActivity(named: "Navigate back to Timer") { _ in
            self.app.navigationBars.buttons.firstMatch.tap()

            let startButton = self.app.buttons["timer.button.start"]
            XCTAssertTrue(
                startButton.waitForExistence(timeout: 2.0),
                "Start button should be visible after navigating back"
            )
        }
    }

    // MARK: - Flow Test 4: Timer Integration with Library

    /// Tests that Timer and Library tabs maintain independent state
    func testTimerAndLibraryIndependentState() {
        // Navigate to Timer first (app may remember last tab)
        self.navigateToTimerTab()

        XCTContext.runActivity(named: "Start and end timer") { _ in
            // Start the timer
            let startButton = self.app.buttons["timer.button.start"]
            startButton.tap()

            // Verify timer is running (end button visible)
            let endButton = self.app.buttons["timer.button.end"]
            XCTAssertTrue(endButton.waitForExistence(timeout: 3.0), "Timer should be running with end button")

            // End timer to return to idle
            endButton.tap()

            // Verify we're back to idle state
            let startButtonAgain = self.app.buttons["timer.button.start"]
            XCTAssertTrue(startButtonAgain.waitForExistence(timeout: 2.0), "Should return to idle state")
        }

        XCTContext.runActivity(named: "Switch to Library tab") { _ in
            self.libraryTab().tap()

            // Library should show its content
            XCTAssertTrue(
                self.app.buttons["library.button.add"].waitForExistence(timeout: 3.0),
                "Library content should be visible"
            )
        }

        XCTContext.runActivity(named: "Return to Timer and verify idle state preserved") { _ in
            self.timerTab().tap()

            // Timer should still be in idle state with start button visible
            let startButton = self.app.buttons["timer.button.start"]
            XCTAssertTrue(startButton.waitForExistence(timeout: 2.0), "Timer should be in idle state")

            // Atemkreis-Dial sollte sichtbar sein (shared-086)
            let dial = self.app.descendants(matching: .any)["timer.dial"]
            XCTAssertTrue(dial.exists, "Dial should be visible")
        }
    }

    // MARK: - Flow Test 5: Add recordings (shared-152)

    /// The "+" and the row lead to the same page; a guide from there names no source.
    func testAddRecordingsOffersThreeWaysWithTheirGuides() {
        self.navigateToLibraryTab()
        self.tapButton("library.button.add")
        self.assertText("library.addRecordings.files", reads: "From your files, Recordings already on your device")
        self.assertText(
            "library.addRecordings.website",
            reads: "From a website, For example from your course's page"
        )
        self.assertText("library.addRecordings.podcast", reads: "From a podcast, Add a single episode")
        self.goBack()
        self.tapButton("library.path.own")

        for guide in ["website", "podcast"] {
            self.tapButton("library.addRecordings.\(guide)")
            XCTAssertTrue(self.app.staticTexts["library.guide.\(guide).title"].waitForExistence(timeout: 3.0))
            XCTAssertFalse(self.app.buttons["library.guide.open"].exists, "\(guide): there is no source to open")
            XCTAssertFalse(self.app.staticTexts["library.guide.address"].exists, guide)
            self.goBack()
        }

        self.tapButton("library.addRecordings.files")
        XCTAssertTrue(self.app.staticTexts["library.guide.files.title"].waitForExistence(timeout: 3.0))
        self.assertText("library.guide.open", reads: "Open Files")
    }

    // MARK: - Flow Test 6: Recommendations (shared-152)

    /// UI tests run in English, so the list starts with the English sources.
    func testRecommendationLeadsToItsGuideAndBack() {
        self.navigateToLibraryTab()
        self.tapButton("library.path.find")
        self.tapButton("library.recommendations.row.tara-brach")

        XCTAssertTrue(self.app.staticTexts["library.guide.website.title"].waitForExistence(timeout: 3.0))
        self.assertText("library.guide.open", reads: "Open website")
        self.assertText("library.guide.address", reads: "tarabrach.com")

        // Another tab leaves the page where it is
        self.timerTab().tap()
        XCTAssertTrue(self.app.buttons["timer.button.start"].waitForExistence(timeout: 3.0))
        self.libraryTab().tap()
        XCTAssertTrue(self.app.staticTexts["library.guide.website.title"].waitForExistence(timeout: 3.0))

        self.goBack()
        XCTAssertTrue(self.app.buttons["library.recommendations.row.tara-brach"].waitForExistence(timeout: 3.0))
        self.goBack()
        XCTAssertTrue(self.app.buttons["library.path.find"].waitForExistence(timeout: 3.0))
    }

    /// Own-language sources are open; another language unfolds and folds again (shared-137).
    /// UI tests run in English, so German is the other language.
    func testOtherLanguageRowUnfoldsAndFoldsItsSources() {
        self.navigateToLibraryTab()
        self.tapButton("library.path.find")

        let ownSource = self.app.buttons["library.recommendations.row.tara-brach"]
        let otherSource = self.app.buttons["library.recommendations.row.koeln"]
        let germanRow = self.app.buttons["library.recommendations.language.de"]

        XCTAssertTrue(ownSource.waitForExistence(timeout: 2.0), "English sources should be open")
        XCTAssertTrue(germanRow.waitForExistence(timeout: 2.0), "German row should be shown")
        XCTAssertFalse(otherSource.exists, "German sources should start collapsed")
        XCTAssertEqual(germanRow.value as? String, "collapsed")

        germanRow.tap()
        XCTAssertTrue(otherSource.waitForExistence(timeout: 2.0), "German sources should unfold")
        XCTAssertEqual(germanRow.value as? String, "expanded")

        germanRow.tap()
        XCTAssertTrue(otherSource.waitForNonExistence(timeout: 2.0), "German sources should fold again")
    }

    // MARK: - Flow Test 7: Own collection (shared-152)

    private func relaunchWithOwnMeditation(_ argument: String = TestLaunchArguments.ownMeditation) {
        self.app.terminate()
        self.app.launchArguments.append(argument)
        self.app.launch()
        self.navigateToLibraryTab()
        XCTAssertTrue(self.app.staticTexts["Evening Rest"].waitForExistence(timeout: 5.0))
    }

    func testHelpOfAFilledLibraryShowsTwoWaysOnAndTwoHints() {
        self.relaunchWithOwnMeditation()
        XCTAssertFalse(self.app.buttons["library.path.find"].exists, "The ways on have moved to the help")

        self.tapButton("library.button.help")
        XCTAssertTrue(self.app.navigationBars.staticTexts["Help"].waitForExistence(timeout: 3.0))
        self.assertText(
            "library.help.path.find",
            reads: "I'm looking for meditations, Recommendations to get started"
        )
        self.assertText(
            "library.help.path.own",
            reads: "I already have recordings, On your device, from a website, from a podcast"
        )
        self.assertText("library.help.hint.edit", reads: "How to edit a meditation, Swipe left, then “Edit”")
        self.assertText("library.help.hint.delete", reads: "How to delete a meditation, Swipe left, then “Delete”")

        self.tapButton("library.help.path.find")
        XCTAssertTrue(self.app.buttons["library.recommendations.row.tara-brach"].waitForExistence(timeout: 3.0))
        self.goBack()
        XCTAssertTrue(self.app.buttons["library.help.path.find"].waitForExistence(timeout: 3.0))
    }

    func testPlusOfAFilledLibraryOpensAddRecordings() {
        self.relaunchWithOwnMeditation()
        self.tapButton("library.button.add")
        XCTAssertTrue(self.app.buttons["library.addRecordings.files"].waitForExistence(timeout: 3.0))
    }

    func testPlayButtonSaysThatItStartsTheMeditation() {
        self.relaunchWithOwnMeditation()
        let playButton = self.app.buttons["Start meditation"]
        XCTAssertTrue(playButton.waitForExistence(timeout: 3.0))

        playButton.tap()

        XCTAssertTrue(self.app.staticTexts["player.text.remainingTime"].waitForExistence(timeout: 12.0))
    }

    // MARK: - Flow Test 8: Another tab ends the player (shared-152)

    /// The tab bar only shows while nothing plays, so the meditation has no audio file here.
    func testComingBackAfterAnotherTabShowsTheLibraryInsteadOfAnEndedPlayer() {
        self.relaunchWithOwnMeditation(TestLaunchArguments.ownMeditationWithoutAudio)
        self.tapButton("Start meditation")
        let alert = self.app.alerts.firstMatch
        XCTAssertTrue(alert.waitForExistence(timeout: 20.0), "The missing audio file is reported")
        alert.buttons.firstMatch.tap()
        XCTAssertTrue(self.app.buttons["player.button.close"].waitForExistence(timeout: 3.0))

        self.timerTab().tap()
        XCTAssertTrue(self.app.buttons["timer.button.start"].waitForExistence(timeout: 3.0))
        self.libraryTab().tap()

        XCTAssertTrue(self.app.buttons["player.button.close"].waitForNonExistence(timeout: 3.0))
        XCTAssertTrue(self.app.staticTexts["Evening Rest"].isHittable)
        XCTAssertTrue(self.app.buttons["library.button.add"].isHittable)
    }

    // MARK: - Flow Test 9: A second recording waits for the first (shared-138, shared-152)

    private func leaveAndReturn() {
        XCUIDevice.shared.press(.home)
        XCTAssertTrue(self.app.wait(for: .runningBackground, timeout: 5.0))
        self.app.activate()
    }

    private func assertEditorShows(_ fileName: String, line: UInt = #line) {
        let file = self.app.descendants(matching: .any)
            .matching(identifier: "editSheet.fileInfo")
            .matching(NSPredicate(format: "label CONTAINS %@", fileName))
            .firstMatch
        XCTAssertTrue(file.waitForExistence(timeout: 8.0), "\(fileName) is not shown", line: line)
    }

    /// The first recording's page is open, the second recording waits behind it.
    private func shareTwoRecordings() {
        self.app.terminate()
        self.app.launchArguments.append(TestLaunchArguments.shareInBackground)
        self.app.launch()
        self.navigateToLibraryTab()
        self.leaveAndReturn()
        self.assertEditorShows("shared-1.mp3")
        self.leaveAndReturn()
        self.assertEditorShows("shared-1.mp3")
    }

    private func assertSecondRecordingOpensAndStays(line: UInt = #line) {
        self.assertEditorShows("shared-2.mp3", line: line)
        XCTAssertFalse(
            self.app.buttons["editSheet.button.save"].waitForNonExistence(timeout: 3.0),
            "The second page must stay",
            line: line
        )
    }

    /// On iOS 17 the second page closed again at once: it opened while the first was leaving.
    func testARecordingThatWaitedOpensWhenTheFirstOneIsCancelledAndStays() {
        self.shareTwoRecordings()

        self.tapButton("editSheet.button.cancel")

        self.assertSecondRecordingOpensAndStays()
    }

    func testARecordingThatWaitedOpensWhenTheFirstOneIsSavedAndStays() {
        self.shareTwoRecordings()

        let teacher = self.app.textFields["editSheet.field.teacher"]
        XCTAssertTrue(teacher.waitForExistence(timeout: 3.0))
        teacher.tap()
        teacher.typeText("Anna")
        self.tapButton("editSheet.button.save")

        self.assertSecondRecordingOpensAndStays()
    }
}
