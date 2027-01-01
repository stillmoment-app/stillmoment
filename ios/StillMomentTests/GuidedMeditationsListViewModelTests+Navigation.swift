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

    func testMeditatingInSilenceOpensNoPage() {
        self.sut.follow(.silent)

        XCTAssertEqual(self.sut.path, [])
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

    // MARK: - Helpers (shared with the other extensions)

    func makeLibraryMeditation(fileName: String = "own.mp3", name: String = "Meditation") -> GuidedMeditation {
        GuidedMeditation(localFilePath: fileName, fileName: fileName, duration: 600, teacher: "Teacher", name: name)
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
