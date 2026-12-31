//
//  ScrollEndUITests.swift
//  Still Moment
//
//  UI Tests for the end of scrolling screens (shared-149)
//

import XCTest

/// Scrolled to the end, the last row stands clear of the tab bar, at the same distance on every screen.
final class ScrollEndUITests: XCTestCase {
    // swiftlint:disable:next implicitly_unwrapped_optional
    var app: XCUIApplication!

    override func setUp() {
        super.setUp()
        continueAfterFailure = false

        self.app = XCUIApplication()
        self.app.launchArguments = [
            "-AppleLanguages", "(en)",
            // Very large text: every screen is longer than the display and really scrolls
            "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXL",
            TestLaunchArguments.useTestStorage
        ]
        self.app.launch()
        XCUIDevice.shared.orientation = .portrait
        XCTAssertTrue(self.app.wait(for: .runningForeground, timeout: 5))
    }

    override func tearDown() {
        self.app = nil
        super.tearDown()
    }

    func testLastRowStandsClearOfTheTabBarAtTheSameDistanceEverywhere() {
        // Given - a list screen and a screen built from cards
        let settingsGap = self.gapBelowLastSettingsRow()
        let gongGap = self.gapBelowLastCard(
            openedBy: "timer.row.gong",
            lastCard: "praxis.editor.slider.gongVolume"
        )

        // Then
        XCTAssertGreaterThan(settingsGap, 0, "The last settings row is hidden behind the tab bar")
        XCTAssertGreaterThan(gongGap, 0, "The volume card is hidden behind the tab bar")
        XCTAssertEqual(settingsGap, gongGap, accuracy: 1, "Both screens end at the same distance")
    }

    // MARK: - Helper Methods

    private func gapBelowLastSettingsRow() -> CGFloat {
        self.app.tabBars.buttons["Settings"].tap()
        let firstRow = self.app.cells.firstMatch
        XCTAssertTrue(firstRow.waitForExistence(timeout: 3))
        self.scrollToEnd()
        // The list keeps cells it just scrolled away; only the lowest one counts
        let lowestEdge = self.app.cells.allElementsBoundByIndex.map(\.frame.maxY).max() ?? .infinity
        return self.tabBarTop - lowestEdge
    }

    private func gapBelowLastCard(openedBy row: String, lastCard: String) -> CGFloat {
        self.app.tabBars.buttons["Timer"].tap()
        let settingsRow = self.app.buttons[row]
        XCTAssertTrue(settingsRow.waitForExistence(timeout: 3))
        settingsRow.tap()
        let card = self.app.descendants(matching: .any)[lastCard]
        XCTAssertTrue(card.waitForExistence(timeout: 3))
        self.scrollToEnd()
        return self.tabBarTop - card.frame.maxY
    }

    private var tabBarTop: CGFloat {
        self.app.tabBars.firstMatch.frame.minY
    }

    private func scrollToEnd() {
        for _ in 0..<4 {
            self.app.swipeUp(velocity: .fast)
        }
    }
}
