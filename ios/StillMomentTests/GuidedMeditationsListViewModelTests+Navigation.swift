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
