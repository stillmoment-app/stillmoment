//
//  LibraryRouteTests.swift
//  Still Moment
//
//  Domain tests - what lies on the stack of the library (shared-152)
//

import XCTest
@testable import StillMoment

final class LibraryRouteTests: XCTestCase {
    // MARK: Internal

    func testEditorLiesDirectlyOnTheLibrary() {
        XCTAssertEqual([LibraryRoute]().openingEditor(), [.editor])
    }

    /// An arriving meditation ends the player; after the editor there is nothing to come back to.
    func testEditorTakesThePlaceOfThePlayer() {
        XCTAssertEqual([LibraryRoute.player(self.meditation)].openingEditor(), [.editor])
    }

    /// A meditation arrives while the user reads how to get one.
    func testEditorTakesThePlaceOfTheHelpPages() {
        let pages: [LibraryRoute] = [.help, .addRecordings, .guide(.website)]
        XCTAssertEqual(pages.openingEditor(), [.editor])
    }

    func testAnOpenEditorIsNotOpenedTwice() {
        XCTAssertEqual([LibraryRoute.editor].openingEditor(), [.editor])
    }

    func testClosingThePlayerLeavesAnOpenEditorAlone() {
        XCTAssertEqual([LibraryRoute.player(self.meditation)].closingPlayer(), [])
        XCTAssertEqual([LibraryRoute.editor].closingPlayer(), [.editor])
    }

    func testClosingTheEditorLeadsBackToTheLibrary() {
        XCTAssertEqual([LibraryRoute.editor].closingEditor(), [])
    }

    func testClosingAnEditorThatIsNotOpenLeavesThePlayerAlone() {
        let player = LibraryRoute.player(self.meditation)
        XCTAssertEqual([player].closingEditor(), [player])
    }

    // MARK: - Where the paths lead

    func testEachPathLeadsToItsPage() {
        XCTAssertEqual(LibraryPath.find.route, .recommendations)
        XCTAssertEqual(LibraryPath.own.route, .addRecordings)
        XCTAssertNil(LibraryPath.silent.route, "The timer is not a page of the library")
    }

    // MARK: Private

    private let meditation = GuidedMeditation(
        localFilePath: "x.mp3",
        fileName: "x.mp3",
        duration: 300,
        teacher: "T",
        name: "N"
    )
}
