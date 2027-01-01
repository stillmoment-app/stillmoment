//
//  LibraryContentStateTests.swift
//  Still Moment
//
//  Domain tests - what the library shows depends on its content alone (shared-152)
//

import XCTest
@testable import StillMoment

final class LibraryContentStateTests: XCTestCase {
    // MARK: Internal

    // MARK: - Only the meditation that ships with the app

    func testOnlyTheBundledMeditationShowsTheIntroAndAllThreePaths() {
        for fileName in ["German-Breath.mp3", "01_Breathing_Meditation.mp3"] {
            let state = LibraryContentState(meditations: [self.meditation(fileName: fileName)])

            XCTAssertEqual(state, .onlyBundledMeditation, fileName)
            XCTAssertTrue(state.showsIntro)
            XCTAssertEqual(state.paths, [.find, .own, .silent])
            XCTAssertFalse(state.showsSearchAndHelp)
        }
    }

    // MARK: - Empty

    func testTheEmptyLibraryShowsTwoPathsWithoutIntro() {
        let state = LibraryContentState(meditations: [])

        XCTAssertEqual(state, .empty)
        XCTAssertFalse(state.showsIntro)
        XCTAssertEqual(state.paths, [.find, .own])
        XCTAssertFalse(state.showsSearchAndHelp)
    }

    // MARK: - Own collection

    func testAnyOtherContentShowsTheUsualList() {
        let bundled = self.meditation(fileName: "German-Breath.mp3")
        let own = self.meditation(fileName: "own.mp3")

        for meditations in [[own], [bundled, own], [own, self.meditation(fileName: "other.mp3")]] {
            let state = LibraryContentState(meditations: meditations)

            XCTAssertEqual(state, .ownCollection)
            XCTAssertFalse(state.showsIntro)
            XCTAssertEqual(state.paths, [])
            XCTAssertTrue(state.showsSearchAndHelp)
        }
    }

    // MARK: Private

    private func meditation(fileName: String) -> GuidedMeditation {
        GuidedMeditation(localFilePath: "x.mp3", fileName: fileName, duration: 300, teacher: "T", name: "N")
    }
}
