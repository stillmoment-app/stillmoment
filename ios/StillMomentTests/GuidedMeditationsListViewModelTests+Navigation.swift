//
//  GuidedMeditationsListViewModelTests+Navigation.swift
//  Still Moment
//
//  Tests for the stack of the library (shared-152).
//

import XCTest
@testable import StillMoment

@MainActor
extension GuidedMeditationsListViewModelTests {
    // MARK: - Player and editor

    func testPlayingAMeditationOpensThePlayer() {
        // Given
        let meditation = self.makeLibraryMeditation()

        // When
        self.sut.openPlayer(for: meditation)

        // Then
        XCTAssertEqual(self.sut.path, [.player(meditation)])
        XCTAssertFalse(self.sut.showingEditSheet)
    }

    func testEditingAMeditationOpensTheEditor() {
        // When
        self.sut.showEditSheet(for: self.makeLibraryMeditation())

        // Then
        XCTAssertEqual(self.sut.path, [.editor])
    }

    func testLeavingTheEditorLeadsBackToTheLibrary() {
        // Given
        self.sut.showEditSheet(for: self.makeLibraryMeditation())

        // When
        self.sut.showingEditSheet = false

        // Then
        XCTAssertEqual(self.sut.path, [])
    }

    /// For example because the recording is already in the library.
    func testAFileThatIsNotAddedStillClosesThePlayerItEnded() {
        // Given
        self.sut.openPlayer(for: self.makeLibraryMeditation())

        // When
        self.sut.closePlayer()

        // Then
        XCTAssertEqual(self.sut.path, [])
    }

    func testASharedMeditationTakesThePlaceOfThePlayer() {
        // Given
        self.sut.openPlayer(for: self.makeLibraryMeditation())

        // When
        self.shareMeditation()

        // Then
        XCTAssertEqual(self.sut.path, [.editor])
        XCTAssertNotNil(self.sut.pendingImport)
    }

    // MARK: - Help pages

    func testFollowingAPathOpensItsPageFromTheLibraryAndFromHelp() {
        for start in [[], [LibraryRoute.help]] {
            for (path, page) in [(LibraryPath.find, LibraryRoute.recommendations), (.own, .addRecordings)] {
                self.sut.path = start

                self.sut.follow(path)

                XCTAssertEqual(self.sut.path, start + [page])
            }
        }
    }

    func testTappingTwiceOpensAPageOnce() {
        self.sut.open(.addRecordings)
        self.sut.open(.addRecordings)

        XCTAssertEqual(self.sut.path, [.addRecordings])
    }

    func testOpeningASourceLeavesTheLibraryOnTop() {
        // Given
        self.sut.path = [.help, .recommendations, .guide(.podcast)]

        // When
        self.sut.returnToLibrary()

        // Then
        XCTAssertEqual(self.sut.path, [])
    }

    func testAPickedFileReplacesTheGuideWithTheEditor() async {
        // Given
        self.sut.path = [.addRecordings, .guide(.files)]

        // When
        await self.sut.importMeditation(from: URL(fileURLWithPath: "/tmp/picked.mp3"))

        // Then
        XCTAssertEqual(self.sut.path, [.editor])
    }

    func testAnUnreadableFileLeavesTheGuideOpenBelowTheMessage() async {
        // Given
        self.sut.path = [.addRecordings, .guide(.files)]
        self.mockMetadataService.extractShouldThrow = true

        // When
        await self.sut.importMeditation(from: URL(fileURLWithPath: "/tmp/broken.mp3"))

        // Then
        XCTAssertEqual(self.sut.path, [.addRecordings, .guide(.files)])
        XCTAssertNotNil(self.sut.errorMessage)
    }

    func testASharedMeditationTakesThePlaceOfTheHelpPages() {
        // Given
        self.sut.path = [.help, .recommendations, .guide(.website)]

        // When
        self.shareMeditation()

        // Then
        XCTAssertEqual(self.sut.path, [.editor])
    }

    func testTheLibraryIsOnTopAfterAddingOrCancellingASharedMeditation() throws {
        for adds in [true, false] {
            // Given
            self.sut.path = [.help, .addRecordings]
            self.shareMeditation()
            let draft = try XCTUnwrap(self.sut.meditationToEdit)

            // When
            if adds {
                self.sut.handleEditSheetSave(draft)
            } else {
                self.sut.cancelImport()
            }

            // Then
            XCTAssertEqual(self.sut.path, [], "adds: \(adds)")
        }
    }

    /// Leaving the tab ends the session. A closed player that stayed on the stack would come back
    /// together with the editor of an arriving file and take it away again.
    func testAnotherTabClosesThePlayerButKeepsTheHelpPages() {
        self.sut.openPlayer(for: self.makeLibraryMeditation())
        self.sut.leaveTab()
        XCTAssertEqual(self.sut.path, [])

        self.sut.path = [.help, .recommendations]
        self.sut.leaveTab()
        XCTAssertEqual(self.sut.path, [.help, .recommendations])
    }

    /// An arriving file opens its editor only on a stack that can be seen.
    func testAnotherTabTakesTheLibraryOffTheScreen() {
        self.showLibrary()
        XCTAssertTrue(self.sut.isOnScreen)

        self.sut.openPlayer(for: self.makeLibraryMeditation())
        self.sut.leaveTab()
        self.sut.pageAppeared() // The list below the closed player, still in the hidden tab
        XCTAssertFalse(self.sut.isOnScreen)
    }

    func testTheLibraryIsOnScreenOnlyOnceItsTabIsSelectedAndAPageHasAppeared() {
        self.showLibrary()
        self.sut.leaveTab()

        self.sut.enterTab()
        XCTAssertFalse(self.sut.isOnScreen, "The tab is selected, its stack has yet to appear")

        self.sut.pageAppeared()
        XCTAssertTrue(self.sut.isOnScreen)
    }

    func testAnotherTabEndsSearchAndFilter() async {
        await self.loadLibrary([self.makeBundledMeditation(), self.makeLibraryMeditation()])
        self.sut.searchQuery = "Abend"
        self.sut.selectDurationFilter(.from5To15)

        self.sut.leaveTab()

        XCTAssertEqual(self.sut.searchQuery, "")
        XCTAssertFalse(self.sut.isFilterActive)
    }

    // MARK: - Helpers (shared with the other extensions)

    func showLibrary() {
        self.sut.enterTab()
        self.sut.pageAppeared()
    }

    func makeLibraryMeditation(
        fileName: String = "own.mp3",
        name: String = "Meditation",
        teacher: String = "Teacher"
    ) -> GuidedMeditation {
        GuidedMeditation(localFilePath: fileName, fileName: fileName, duration: 600, teacher: teacher, name: name)
    }

    /// A recording shared from the browser or Apple Podcasts, as the library takes it over.
    func shareMeditation(fileName: String = "shared.mp3") {
        self.sut.beginImport(
            url: URL(fileURLWithPath: "/tmp/\(fileName)"),
            metadata: AudioMetadata(artist: "Teacher", title: "Shared", duration: 600),
            didStartAccessing: false
        )
    }
}
