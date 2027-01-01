//
//  GuidedMeditationsListViewModelTests+OpenImport.swift
//  Still Moment
//
//  Tests for one import at a time: what the library has begun, it finishes (shared-152).
//

import XCTest
@testable import StillMoment

@MainActor
extension GuidedMeditationsListViewModelTests {
    func testAPickedFileIsShownAsLoadingUntilItsEditorOpens() async {
        // Given
        var loading: [Bool] = []
        self.mockMetadataService.duringExtraction = { [weak self] in
            loading.append(self?.sut.isImportingFile ?? false)
            loading.append(self?.sut.hasOpenImport ?? false)
        }

        // When
        await self.sut.importMeditation(from: URL(fileURLWithPath: "/tmp/picked.mp3"))

        // Then
        XCTAssertEqual(loading, [true, true], "A shared file has to wait meanwhile")
        XCTAssertFalse(self.sut.isImportingFile)
        XCTAssertTrue(self.sut.hasOpenImport, "Now the editor is open")
    }

    func testAnotherFileDoesNotReplaceTheOneThatIsLoading() async {
        // Given
        self.mockMetadataService.duringExtraction = { [weak self] in
            self?.mockMetadataService.duringExtraction = nil
            await self?.sut.importMeditation(from: URL(fileURLWithPath: "/tmp/second.mp3"))
            self?.shareMeditation(fileName: "shared.mp3")
        }

        // When
        await self.sut.importMeditation(from: URL(fileURLWithPath: "/tmp/first.mp3"))

        // Then
        XCTAssertEqual(self.sut.meditationToEdit?.fileName, "first.mp3")
        XCTAssertEqual(self.sut.pendingImport?.draftId, self.sut.meditationToEdit?.id)
    }

    func testAnotherFileDoesNotReplaceTheOneInTheEditor() async throws {
        // Given
        self.shareMeditation(fileName: "first.mp3")

        // When
        self.shareMeditation(fileName: "second.mp3")
        await self.sut.importMeditation(from: URL(fileURLWithPath: "/tmp/third.mp3"))

        // Then
        XCTAssertEqual(self.sut.meditationToEdit?.fileName, "first.mp3")
        try self.sut.handleEditSheetSave(XCTUnwrap(self.sut.meditationToEdit))
        XCTAssertEqual(self.sut.meditations.map(\.fileName), ["first.mp3"])
        XCTAssertFalse(self.sut.hasOpenImport, "The next file can start")
    }

    func testAnArrivingFileWaitsUntilTheLibraryIsShownAndTheLastEditorHasLeft() throws {
        XCTAssertFalse(self.sut.canOpenArrivingFile, "Another tab is shown")

        self.sut.isOnScreen = true
        XCTAssertTrue(self.sut.canOpenArrivingFile)

        self.shareMeditation()
        self.sut.isEditorOnScreen = true
        XCTAssertFalse(self.sut.canOpenArrivingFile)

        try self.sut.handleEditSheetSave(XCTUnwrap(self.sut.meditationToEdit))
        XCTAssertFalse(self.sut.canOpenArrivingFile, "The editor is still on its way out")

        self.sut.isEditorOnScreen = false
        XCTAssertTrue(self.sut.canOpenArrivingFile)
    }

    /// A message on top of a page that is just leaving would keep the page there (iOS 26).
    func testTheMessageAboutAFailedImportWaitsUntilTheEditorHasLeftTheScreen() throws {
        // Given
        self.mockMeditationService.addShouldThrow = true
        self.shareMeditation()
        self.sut.isEditorOnScreen = true

        // When
        try self.sut.handleEditSheetSave(XCTUnwrap(self.sut.meditationToEdit))

        // Then
        XCTAssertNil(self.sut.shownErrorMessage)

        // When
        self.sut.isEditorOnScreen = false

        // Then
        XCTAssertNotNil(self.sut.shownErrorMessage)
    }

    /// The library reloads as soon as the editor is gone.
    func testTheMessageAboutAFailedImportStaysWhenTheLibraryReloads() async throws {
        // Given
        self.mockMeditationService.addShouldThrow = true
        self.shareMeditation()
        try self.sut.handleEditSheetSave(XCTUnwrap(self.sut.meditationToEdit))

        // When
        await self.sut.loadMeditations()

        // Then
        XCTAssertNotNil(self.sut.errorMessage)
        XCTAssertTrue(self.sut.hasOpenImport, "A waiting file must not open behind the message")

        // When
        self.sut.errorMessage = nil

        // Then
        XCTAssertFalse(self.sut.hasOpenImport)
    }
}
