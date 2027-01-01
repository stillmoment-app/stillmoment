//
//  GuidedMeditationsListViewModelTests+Highlight.swift
//  Still Moment
//
//  Tests for highlighting a meditation that was just added (shared-152).
//

import XCTest
@testable import StillMoment

@MainActor
extension GuidedMeditationsListViewModelTests {
    func testAMeditationPickedFromTheFilesIsHighlighted() async throws {
        // Given
        await self.loadLibrary([self.makeBundledMeditation()])

        // When
        await self.sut.importMeditation(from: URL(fileURLWithPath: "/tmp/picked.mp3"))
        try self.confirmEditor()

        // Then
        XCTAssertEqual(self.highlightedFileName, "picked.mp3")
    }

    func testASharedMeditationIsHighlighted() async throws {
        // Given
        await self.loadLibrary([self.makeBundledMeditation()])

        // When
        self.shareMeditation()
        try self.confirmEditor()

        // Then
        XCTAssertEqual(self.highlightedFileName, "shared.mp3")
    }

    func testTheHighlightEndsByItself() async throws {
        // Given
        self.sut = self.makeViewModel(highlightDuration: 0.05)

        // When
        self.shareMeditation()
        try self.confirmEditor()
        XCTAssertNotNil(self.sut.highlightedMeditationId)
        await self.sut.highlightTask?.value

        // Then
        XCTAssertNil(self.sut.highlightedMeditationId)
    }

    func testOnlyTheLatestMeditationIsHighlightedAndKeepsItsFullTime() async throws {
        // Given
        self.shareMeditation(fileName: "first.mp3")
        try self.confirmEditor()
        let firstTask = self.sut.highlightTask

        // When
        self.shareMeditation(fileName: "second.mp3")
        XCTAssertEqual(self.highlightedFileName, "first.mp3", "A waiting file opens its editor right away")
        try self.confirmEditor()
        await firstTask?.value

        // Then
        XCTAssertEqual(self.highlightedFileName, "second.mp3")
    }

    func testAddingAMeditationEndsTheDurationFilterSoItCanBeSeen() async throws {
        // Given
        await self.loadLibrary([self.makeBundledMeditation(), self.makeLibraryMeditation()])
        self.sut.selectDurationFilter(.from5To15)
        XCTAssertTrue(self.sut.isFilterActive)

        // When
        self.shareMeditation()
        try self.confirmEditor()

        // Then
        XCTAssertFalse(self.sut.isFilterActive)
        XCTAssertEqual(self.highlightedFileName, "shared.mp3")
        XCTAssertTrue(self.sut.visibleMeditations.contains { $0.fileName == "shared.mp3" })
    }

    func testCancellingKeepsTheDurationFilter() async {
        // Given
        await self.loadLibrary([self.makeBundledMeditation(), self.makeLibraryMeditation()])
        self.sut.selectDurationFilter(.from5To15)

        // When
        self.shareMeditation()
        self.sut.cancelImport()

        // Then
        XCTAssertTrue(self.sut.isFilterActive)
    }

    func testDeletingTheHighlightedMeditationEndsTheHighlight() throws {
        // Given
        self.shareMeditation()
        try self.confirmEditor()
        let added = try XCTUnwrap(self.sut.meditations.first { $0.fileName == "shared.mp3" })

        // When
        self.sut.deleteMeditation(added)

        // Then
        XCTAssertNil(self.sut.highlightedMeditationId)
    }

    func testCancellingHighlightsNothing() {
        self.shareMeditation()
        self.sut.cancelImport()

        XCTAssertNil(self.sut.highlightedMeditationId)
    }

    func testFailingToAddHighlightsNothing() throws {
        // Given
        self.mockMeditationService.addShouldThrow = true
        self.shareMeditation()

        // When
        try self.confirmEditor()

        // Then
        XCTAssertNil(self.sut.highlightedMeditationId)
        XCTAssertNotNil(self.sut.errorMessage)
    }

    func testEditingAnExistingMeditationHighlightsNothing() async throws {
        // Given
        let own = self.makeLibraryMeditation()
        await self.loadLibrary([own])

        // When
        self.sut.showEditSheet(for: own)
        try self.confirmEditor()

        // Then
        XCTAssertNil(self.sut.highlightedMeditationId)
    }

    func testLoadingTheLibraryHighlightsNothing() async {
        await self.loadLibrary([self.makeBundledMeditation()])

        XCTAssertNil(self.sut.highlightedMeditationId)
    }

    // MARK: - Helpers

    private var highlightedFileName: String? {
        self.sut.meditations.first { $0.id == self.sut.highlightedMeditationId }?.fileName
    }

    private func confirmEditor() throws {
        try self.sut.handleEditSheetSave(XCTUnwrap(self.sut.meditationToEdit))
    }
}
