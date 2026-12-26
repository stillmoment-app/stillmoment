//
//  LibrarySpokenTextSearchViewModelTests.swift
//  Still Moment
//
//  Tests fuer die Suche im gesprochenen Text im Library-ViewModel (ios-067).
//

import XCTest
@testable import StillMoment

@MainActor
final class LibrarySpokenTextSearchViewModelTests: XCTestCase {
    // swiftlint:disable:next implicitly_unwrapped_optional
    var sut: GuidedMeditationsListViewModel!
    // swiftlint:disable:next implicitly_unwrapped_optional
    var mockMeditationService: MockGuidedMeditationService!
    // swiftlint:disable:next implicitly_unwrapped_optional
    var mockTranscriptProvider: MockMeditationTranscriptProvider!

    override func setUp() {
        super.setUp()
        self.mockMeditationService = MockGuidedMeditationService()
        self.mockTranscriptProvider = MockMeditationTranscriptProvider()
        self.sut = GuidedMeditationsListViewModel(
            meditationService: self.mockMeditationService,
            metadataService: MockAudioMetadataService(),
            audioService: MockAudioService(),
            meditationSourceRepository: MockMeditationSourceRepository(),
            searchHistoryStore: MockSearchHistoryStore(),
            waveformProvider: MockWaveformProvider(),
            transcriptProvider: self.mockTranscriptProvider
        )
    }

    override func tearDown() {
        self.sut = nil
        self.mockTranscriptProvider = nil
        self.mockMeditationService = nil
        super.tearDown()
    }

    // MARK: - Treffer ueber den gesprochenen Text

    func testSearchFindsMeditationByItsSpokenTextAndShowsSnippet() async {
        // Given
        let spoken = self.makeMeditation(name: "Abendruhe", teacher: "Tara Brach")
        let other = self.makeMeditation(name: "Body Scan", teacher: "Jon Kabat-Zinn")
        self.sut.meditations = [spoken, other]
        self.mockTranscriptProvider.publish(self.snapshot(spoken, "Stell dir einen Felsen am Meer vor"))
        await self.nextMainQueueTurn()

        // When
        self.sut.searchQuery = "felsen"

        // Then
        XCTAssertEqual(self.sut.visibleMeditations.map(\.id), [spoken.id])
        XCTAssertEqual(self.sut.searchSnippets, [spoken.id: "Stell dir einen Felsen am Meer vor"])
        XCTAssertEqual(self.sut.searchState, .results)
    }

    func testSpokenTextArrivingDuringSearchUpdatesTheResults() async {
        // Given — die Suche steht schon, der Text ist noch nicht erkannt
        let spoken = self.makeMeditation(name: "Abendruhe", teacher: "Tara Brach")
        self.sut.meditations = [spoken]
        self.sut.searchQuery = "felsen"
        XCTAssertEqual(self.sut.searchState, .empty)

        // When
        self.mockTranscriptProvider.publish(self.snapshot(spoken, "Stell dir einen Felsen am Meer vor"))
        await self.nextMainQueueTurn()

        // Then
        XCTAssertEqual(self.sut.visibleMeditations.map(\.id), [spoken.id])
    }

    func testHitInTitleShowsNoSnippet() async {
        // Given
        let meditation = self.makeMeditation(name: "Der Felsen", teacher: "Tara Brach")
        self.sut.meditations = [meditation]
        self.mockTranscriptProvider.publish(self.snapshot(meditation, "Stell dir einen Felsen am Meer vor"))
        await self.nextMainQueueTurn()

        // When
        self.sut.searchQuery = "felsen"

        // Then
        XCTAssertEqual(self.sut.visibleMeditations.map(\.id), [meditation.id])
        XCTAssertTrue(self.sut.searchSnippets.isEmpty)
    }

    // MARK: - Erkennung anstossen und aufraeumen

    func testAMigratedLibraryIsCaughtUpOnceItIsStored() async {
        // Given — a library waiting for its migration (the provider leaves it alone meanwhile)
        let meditation = self.makeMeditation(name: "Abendruhe", teacher: "Tara Brach")
        self.mockMeditationService.meditations = [meditation]
        self.mockMeditationService.mockNeedsMigration = true

        // When
        await self.sut.loadMeditations()

        // Then
        XCTAssertEqual(self.mockTranscriptProvider.catchUpCount, 1)
    }

    func testALibraryThatFailsToLoadAfterItsMigrationIsNotCaughtUp() async {
        // Given
        self.mockMeditationService.mockNeedsMigration = true
        self.mockMeditationService.loadShouldThrow = true

        // When
        await self.sut.loadMeditations()

        // Then
        XCTAssertEqual(self.mockTranscriptProvider.catchUpCount, 0)
    }

    func testFinishedImportIsCaughtUpOnceTheNewMeditationIsStored() async {
        // Given
        let existing = self.makeMeditation(name: "Abendruhe", teacher: "Tara Brach")
        self.mockMeditationService.meditations = [existing]
        await self.sut.importMeditation(from: URL(fileURLWithPath: "/tmp/test.mp3"))
        guard let draft = self.sut.meditationToEdit else {
            XCTFail("Edit-Sheet sollte mit Draft geoeffnet sein")
            return
        }
        var storedAtCatchUp: [UUID] = []
        let service = self.mockMeditationService
        self.mockTranscriptProvider.onCatchUp = { storedAtCatchUp = service?.meditations.map(\.id) ?? [] }

        // When
        self.sut.handleEditSheetSave(draft)

        // Then — the provider reads the stored library, so the import must be stored first
        XCTAssertEqual(self.mockTranscriptProvider.catchUpCount, 1)
        XCTAssertEqual(storedAtCatchUp, [existing.id, draft.id])
    }

    func testAnEditedMeditationIsCaughtUpOnceTheChangeIsStored() {
        // Given
        let meditation = self.makeMeditation(name: "Abendruhe", teacher: "Tara Brach")
        self.mockMeditationService.meditations = [meditation]
        var storedNames: [String] = []
        let service = self.mockMeditationService
        self.mockTranscriptProvider.onCatchUp = { storedNames = service?.meditations.map(\.name) ?? [] }

        // When
        let edited = GuidedMeditation(
            id: meditation.id,
            localFilePath: meditation.localFilePath ?? "",
            fileName: meditation.fileName,
            duration: meditation.duration,
            teacher: meditation.teacher,
            name: "Morgenruhe",
            dateAdded: meditation.dateAdded
        )
        self.sut.updateMeditation(edited)

        // Then
        XCTAssertEqual(self.mockTranscriptProvider.catchUpCount, 1)
        XCTAssertEqual(storedNames, ["Morgenruhe"])
    }

    func testDeletingAMeditationRemovesItsSpokenText() {
        // Given
        let meditation = self.makeMeditation(name: "Abendruhe", teacher: "Tara Brach")
        self.mockMeditationService.meditations = [meditation]
        self.sut.meditations = [meditation]

        // When
        self.sut.deleteMeditation(meditation)

        // Then
        XCTAssertEqual(self.mockTranscriptProvider.removedIds, [meditation.id])
    }

    func testMeditationThatCouldNotBeDeletedKeepsItsSpokenText() {
        // Given
        let meditation = self.makeMeditation(name: "Abendruhe", teacher: "Tara Brach")
        self.sut.meditations = [meditation]
        self.mockMeditationService.deleteShouldThrow = true

        // When
        self.sut.deleteMeditation(meditation)

        // Then
        XCTAssertTrue(self.mockTranscriptProvider.removedIds.isEmpty)
    }

    // MARK: - Helpers

    private func snapshot(_ meditation: GuidedMeditation, _ spokenText: String) -> TranscriptSnapshot {
        TranscriptSnapshot(spokenTexts: [meditation.id: SpokenText(spokenText)])
    }

    /// The snapshot reaches the ViewModel on the main queue — wait for that hop.
    private func nextMainQueueTurn() async {
        await withCheckedContinuation { continuation in
            DispatchQueue.main.async {
                continuation.resume()
            }
        }
    }

    private func makeMeditation(name: String, teacher: String) -> GuidedMeditation {
        GuidedMeditation(
            localFilePath: "test.mp3",
            fileName: "test.mp3",
            duration: 600,
            teacher: teacher,
            name: name
        )
    }
}
