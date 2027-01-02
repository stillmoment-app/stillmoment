//
//  GuidedMeditationsListViewModelTests+ContentState.swift
//  Still Moment
//
//  Tests for the three states of the library (shared-152).
//

import XCTest
@testable import StillMoment

@MainActor
extension GuidedMeditationsListViewModelTests {
    func testDeletingEverythingButTheBundledMeditationBringsIntroAndPathsBack() async {
        // Given
        let own = [self.makeLibraryMeditation(name: "A"), self.makeLibraryMeditation(name: "B")]
        await self.loadLibrary([self.makeBundledMeditation()] + own)
        XCTAssertEqual(self.sut.contentState, .ownCollection)

        // When
        own.forEach { self.sut.deleteMeditation($0) }

        // Then
        XCTAssertEqual(self.sut.contentState, .onlyBundledMeditation)
    }

    func testDeletingTheLastMeditationShowsTheEmptyLibrary() async {
        // Given
        let bundled = self.makeBundledMeditation()
        await self.loadLibrary([bundled])

        // When
        self.sut.deleteMeditation(bundled)

        // Then
        XCTAssertEqual(self.sut.contentState, .empty)
    }

    func testAddingAMeditationShowsTheUsualList() async throws {
        // Given
        await self.loadLibrary([self.makeBundledMeditation()])

        // When
        self.shareMeditation()
        try self.sut.handleEditSheetSave(XCTUnwrap(self.sut.meditationToEdit))

        // Then
        XCTAssertEqual(self.sut.contentState, .ownCollection)
    }

    /// Search and filter are out of reach in that state; they must not hide the last meditation.
    func testSearchAndFilterEndTogetherWithTheOwnCollection() async {
        // Given
        let own = self.makeLibraryMeditation(name: "Abend")
        await self.loadLibrary([self.makeBundledMeditation(), own])
        self.sut.searchQuery = "Abend"
        self.sut.isSearching = true
        self.sut.selectDurationFilter(.from5To15)
        XCTAssertTrue(self.sut.isFilterActive)

        // When
        self.sut.deleteMeditation(own)

        // Then
        XCTAssertEqual(self.sut.searchQuery, "")
        XCTAssertFalse(self.sut.isSearching)
        XCTAssertFalse(self.sut.isFilterActive)
        XCTAssertEqual(self.sut.searchState, .idle)
        XCTAssertEqual(self.sut.visibleMeditations.map(\.name), ["Atem-Meditation"])
    }

    func testSearchAndFilterStayWhileTheOwnCollectionRemains() async {
        // Given
        let own = [self.makeLibraryMeditation(name: "Abend"), self.makeLibraryMeditation(name: "Morgen")]
        await self.loadLibrary([self.makeBundledMeditation()] + own)
        self.sut.searchQuery = "Abend"
        self.sut.selectDurationFilter(.from5To15)

        // When
        self.sut.deleteMeditation(own[1])

        // Then
        XCTAssertEqual(self.sut.searchQuery, "Abend")
        XCTAssertTrue(self.sut.isFilterActive)
    }

    // MARK: - Helpers

    func makeBundledMeditation() -> GuidedMeditation {
        self.makeLibraryMeditation(fileName: "German-Breath.mp3", name: "Atem-Meditation")
    }

    func loadLibrary(_ meditations: [GuidedMeditation]) async {
        self.mockMeditationService.meditations = meditations
        await self.sut.loadMeditations()
    }
}
