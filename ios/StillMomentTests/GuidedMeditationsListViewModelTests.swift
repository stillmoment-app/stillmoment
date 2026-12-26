//
//  GuidedMeditationsListViewModelTests.swift
//  Still Moment
//

import Combine
import XCTest
@testable import StillMoment

// MARK: - GuidedMeditationsListViewModelTests

@MainActor
final class GuidedMeditationsListViewModelTests: XCTestCase {
    // MARK: Internal

    // swiftlint:disable:next implicitly_unwrapped_optional
    var sut: GuidedMeditationsListViewModel!
    // swiftlint:disable:next implicitly_unwrapped_optional
    var mockMeditationService: MockGuidedMeditationService!
    // swiftlint:disable:next implicitly_unwrapped_optional
    var mockMetadataService: MockAudioMetadataService!
    // swiftlint:disable:next implicitly_unwrapped_optional
    var mockAudioService: MockAudioService!
    // swiftlint:disable:next implicitly_unwrapped_optional
    var mockMeditationSourceRepository: MockMeditationSourceRepository!
    // swiftlint:disable:next implicitly_unwrapped_optional
    var mockWaveformProvider: MockWaveformProvider!
    // swiftlint:disable:next implicitly_unwrapped_optional
    var mockTranscriptProvider: MockMeditationTranscriptProvider!

    override func setUp() {
        super.setUp()
        self.mockMeditationService = MockGuidedMeditationService()
        self.mockMetadataService = MockAudioMetadataService()
        self.mockAudioService = MockAudioService()
        self.mockMeditationSourceRepository = MockMeditationSourceRepository()
        self.mockWaveformProvider = MockWaveformProvider()
        self.mockTranscriptProvider = MockMeditationTranscriptProvider()
        self.sut = GuidedMeditationsListViewModel(
            meditationService: self.mockMeditationService,
            metadataService: self.mockMetadataService,
            audioService: self.mockAudioService,
            meditationSourceRepository: self.mockMeditationSourceRepository,
            searchHistoryStore: MockSearchHistoryStore(),
            waveformProvider: self.mockWaveformProvider,
            transcriptProvider: self.mockTranscriptProvider
        )
    }

    override func tearDown() {
        self.sut = nil
        self.mockTranscriptProvider = nil
        self.mockWaveformProvider = nil
        self.mockMeditationSourceRepository = nil
        self.mockAudioService = nil
        self.mockMetadataService = nil
        self.mockMeditationService = nil
        super.tearDown()
    }

    // MARK: - Initialization Tests

    func testInitialization() {
        // Then
        XCTAssertTrue(self.sut.meditations.isEmpty)
        XCTAssertFalse(self.sut.isLoading)
        XCTAssertNil(self.sut.errorMessage)
        XCTAssertFalse(self.sut.showingDocumentPicker)
        XCTAssertFalse(self.sut.showingEditSheet)
        XCTAssertNil(self.sut.meditationToEdit)
    }

    // MARK: - Load Meditations Tests

    func testLoadMeditationsSuccess() async {
        // Given
        let meditation1 = self.createTestMeditation(teacher: "A", name: "Med1")
        let meditation2 = self.createTestMeditation(teacher: "B", name: "Med2")
        self.mockMeditationService.meditations = [meditation1, meditation2]

        // When
        await self.sut.loadMeditations()

        // Then
        XCTAssertEqual(self.sut.meditations.count, 2)
        XCTAssertNil(self.sut.errorMessage)
        XCTAssertFalse(self.sut.isLoading)
    }

    func testLoadMeditationsEmpty() async {
        // Given - No meditations
        self.mockMeditationService.meditations = []

        // When
        await self.sut.loadMeditations()

        // Then
        XCTAssertTrue(self.sut.meditations.isEmpty)
        XCTAssertNil(self.sut.errorMessage)
        XCTAssertFalse(self.sut.isLoading)
    }

    func testLoadMeditationsFailure() async {
        // Given
        self.mockMeditationService.loadShouldThrow = true

        // When
        await self.sut.loadMeditations()

        // Then
        XCTAssertTrue(self.sut.meditations.isEmpty)
        XCTAssertNotNil(self.sut.errorMessage)
        XCTAssertFalse(self.sut.isLoading)
    }

    // MARK: - Import Meditation Tests

    // Der Pending-Import-Flow (Prefill, Cancel, Save) ist in
    // GuidedMeditationsListViewModelTests+ImportFlow.swift ausgelagert.

    // MARK: - Delete Meditation Tests

    func testDeleteMeditationSuccess() async {
        // Given
        let meditation = self.createTestMeditation()
        self.mockMeditationService.meditations = [meditation]
        await self.sut.loadMeditations()
        XCTAssertEqual(self.sut.meditations.count, 1)

        // When
        self.sut.deleteMeditation(meditation)

        // Then
        XCTAssertTrue(self.sut.meditations.isEmpty)
        XCTAssertTrue(self.mockMeditationService.meditations.isEmpty)
        XCTAssertNil(self.sut.errorMessage)
        // The cached waveform is dropped alongside the audio file (shared-107).
        XCTAssertEqual(self.mockWaveformProvider.removedCachedIds, [meditation.id])
    }

    func testDeleteMeditationFailure() async {
        // Given
        let meditation = self.createTestMeditation()
        self.mockMeditationService.meditations = [meditation]
        await self.sut.loadMeditations()
        self.mockMeditationService.deleteShouldThrow = true

        // When
        self.sut.deleteMeditation(meditation)

        // Then
        XCTAssertNotNil(self.sut.errorMessage)
        // UI array should still have it since service failed
        XCTAssertEqual(self.sut.meditations.count, 1)
    }

    func testDeleteNonExistentMeditation() async {
        // Given
        let existingMeditation = self.createTestMeditation(name: "Existing")
        let nonExistentMeditation = self.createTestMeditation(name: "NonExistent")
        self.mockMeditationService.meditations = [existingMeditation]
        await self.sut.loadMeditations()

        // When
        self.sut.deleteMeditation(nonExistentMeditation)

        // Then
        // Should not fail, just remove from UI array
        XCTAssertEqual(self.sut.meditations.count, 1)
        XCTAssertNil(self.sut.errorMessage)
    }

    // MARK: - Update Meditation Tests

    func testUpdateMeditationSuccess() async {
        // Given
        let meditation = self.createTestMeditation()
        self.mockMeditationService.meditations = [meditation]
        await self.sut.loadMeditations()

        var updatedMeditation = meditation
        updatedMeditation.name = "Updated Name"

        // When
        self.sut.updateMeditation(updatedMeditation)

        // Then
        XCTAssertNil(self.sut.errorMessage)
        // Should reload from service
        XCTAssertEqual(self.sut.meditations.count, 1)
    }

    func testUpdateMeditationFailure() async {
        // Given
        let meditation = self.createTestMeditation()
        self.mockMeditationService.meditations = [meditation]
        await self.sut.loadMeditations()
        self.mockMeditationService.updateShouldThrow = true

        // When
        self.sut.updateMeditation(meditation)

        // Then
        XCTAssertNotNil(self.sut.errorMessage)
    }

    // MARK: - Show/Hide UI Tests

    func testShowDocumentPicker() {
        // When
        self.sut.showDocumentPicker()

        // Then
        XCTAssertTrue(self.sut.showingDocumentPicker)
    }

    func testShowEditSheet() {
        // Given
        let meditation = self.createTestMeditation()

        // When
        self.sut.showEditSheet(for: meditation)

        // Then
        XCTAssertTrue(self.sut.showingEditSheet)
        XCTAssertNotNil(self.sut.meditationToEdit)
        XCTAssertEqual(self.sut.meditationToEdit?.id, meditation.id)
    }

    // MARK: - Grouping Tests

    func testMeditationsByTeacherEmpty() {
        // Given - No meditations
        self.sut.meditations = []

        // When
        let grouped = self.sut.meditationsByTeacher()

        // Then
        XCTAssertTrue(grouped.isEmpty)
    }

    func testMeditationsByTeacherSingleTeacher() {
        // Given
        let med1 = self.createTestMeditation(teacher: "Alice", name: "Med1")
        let med2 = self.createTestMeditation(teacher: "Alice", name: "Med2")
        self.sut.meditations = [med1, med2]

        // When
        let grouped = self.sut.meditationsByTeacher()

        // Then
        XCTAssertEqual(grouped.count, 1)
        XCTAssertEqual(grouped[0].teacher, "Alice")
        XCTAssertEqual(grouped[0].meditations.count, 2)
    }

    func testMeditationsByTeacherMultipleTeachers() {
        // Given
        let med1 = self.createTestMeditation(teacher: "Bob", name: "Med1")
        let med2 = self.createTestMeditation(teacher: "Alice", name: "Med2")
        let med3 = self.createTestMeditation(teacher: "Charlie", name: "Med3")
        self.sut.meditations = [med1, med2, med3]

        // When
        let grouped = self.sut.meditationsByTeacher()

        // Then
        XCTAssertEqual(grouped.count, 3)

        // Should be sorted alphabetically
        XCTAssertEqual(grouped[0].teacher, "Alice")
        XCTAssertEqual(grouped[1].teacher, "Bob")
        XCTAssertEqual(grouped[2].teacher, "Charlie")

        // Each should have one meditation
        XCTAssertEqual(grouped[0].meditations.count, 1)
        XCTAssertEqual(grouped[1].meditations.count, 1)
        XCTAssertEqual(grouped[2].meditations.count, 1)
    }

    func testMeditationsByTeacherUsesTeacher() {
        // Given
        var meditation = self.createTestMeditation(teacher: "Original", name: "Original")
        meditation.teacher = "Updated Teacher"
        self.sut.meditations = [meditation]

        // When
        let grouped = self.sut.meditationsByTeacher()

        // Then
        XCTAssertEqual(grouped.count, 1)
        XCTAssertEqual(grouped[0].teacher, "Updated Teacher")
    }

    func testMeditationsByTeacherSorting() {
        // Given - Teachers in non-alphabetical order
        let med1 = self.createTestMeditation(teacher: "Zara", name: "Med1")
        let med2 = self.createTestMeditation(teacher: "Alice", name: "Med2")
        let med3 = self.createTestMeditation(teacher: "Bob", name: "Med3")
        self.sut.meditations = [med1, med2, med3]

        // When
        let grouped = self.sut.meditationsByTeacher()

        // Then - Should be sorted alphabetically
        XCTAssertEqual(grouped[0].teacher, "Alice")
        XCTAssertEqual(grouped[1].teacher, "Bob")
        XCTAssertEqual(grouped[2].teacher, "Zara")
    }

    func testMeditationsByTeacherCaseInsensitiveSorting() {
        // Given
        let med1 = self.createTestMeditation(teacher: "zara", name: "Med1")
        let med2 = self.createTestMeditation(teacher: "Alice", name: "Med2")
        let med3 = self.createTestMeditation(teacher: "BOB", name: "Med3")
        self.sut.meditations = [med1, med2, med3]

        // When
        let grouped = self.sut.meditationsByTeacher()

        // Then - Should be case-insensitive sorted
        XCTAssertEqual(grouped[0].teacher, "Alice")
        XCTAssertEqual(grouped[1].teacher, "BOB")
        XCTAssertEqual(grouped[2].teacher, "zara")
    }

    // MARK: - Unique Teachers Tests

    func testUniqueTeachersEmpty() {
        // Given - No meditations
        self.sut.meditations = []

        // When
        let teachers = self.sut.uniqueTeachers

        // Then
        XCTAssertTrue(teachers.isEmpty)
    }

    func testUniqueTeachersReturnsDistinct() {
        // Given - Multiple meditations with same teacher
        let med1 = self.createTestMeditation(teacher: "Alice", name: "Med1")
        let med2 = self.createTestMeditation(teacher: "Alice", name: "Med2")
        let med3 = self.createTestMeditation(teacher: "Bob", name: "Med3")
        self.sut.meditations = [med1, med2, med3]

        // When
        let teachers = self.sut.uniqueTeachers

        // Then - Should return only distinct teachers
        XCTAssertEqual(teachers.count, 2)
        XCTAssertTrue(teachers.contains("Alice"))
        XCTAssertTrue(teachers.contains("Bob"))
    }

    func testUniqueTeachersSortedAlphabetically() {
        // Given - Teachers in non-alphabetical order
        let med1 = self.createTestMeditation(teacher: "Zara", name: "Med1")
        let med2 = self.createTestMeditation(teacher: "Alice", name: "Med2")
        let med3 = self.createTestMeditation(teacher: "Bob", name: "Med3")
        self.sut.meditations = [med1, med2, med3]

        // When
        let teachers = self.sut.uniqueTeachers

        // Then - Should be sorted alphabetically
        XCTAssertEqual(teachers, ["Alice", "Bob", "Zara"])
    }

    func testUniqueTeachersReflectsCurrentTeacher() {
        // Given - Meditation whose teacher was edited
        var meditation = self.createTestMeditation(teacher: "Original", name: "Med1")
        meditation.teacher = "Updated"
        self.sut.meditations = [meditation]

        // When
        let teachers = self.sut.uniqueTeachers

        // Then
        XCTAssertEqual(teachers, ["Updated"])
        XCTAssertFalse(teachers.contains("Original"))
    }

    func testUniqueTeachersCaseInsensitiveSorting() {
        // Given - Teachers with different cases
        let med1 = self.createTestMeditation(teacher: "zara", name: "Med1")
        let med2 = self.createTestMeditation(teacher: "Alice", name: "Med2")
        let med3 = self.createTestMeditation(teacher: "BOB", name: "Med3")
        self.sut.meditations = [med1, med2, med3]

        // When
        let teachers = self.sut.uniqueTeachers

        // Then - Should be case-insensitive sorted
        XCTAssertEqual(teachers, ["Alice", "BOB", "zara"])
    }

    // MARK: - Loading State Tests

    func testLoadingStateDuringLoad() async {
        // Given
        self.mockMeditationService.meditations = []

        // When
        await self.sut.loadMeditations()

        // Then
        XCTAssertFalse(self.sut.isLoading) // Should be false after completion
    }

    // MARK: - Error Clearing Tests

    func testErrorMessageClearedOnNextOperation() async {
        // Given - Error from previous operation
        self.mockMeditationService.loadShouldThrow = true
        await self.sut.loadMeditations()
        XCTAssertNotNil(self.sut.errorMessage)

        // When - Perform successful operation
        self.mockMeditationService.loadShouldThrow = false
        await self.sut.loadMeditations()

        // Then - Error should be cleared
        XCTAssertNil(self.sut.errorMessage)
    }

    func testErrorMessageClearedOnImport() async {
        // Given - Error from previous operation
        self.mockMeditationService.loadShouldThrow = true
        await self.sut.loadMeditations()
        XCTAssertNotNil(self.sut.errorMessage)

        // When - Start import
        self.mockMeditationService.loadShouldThrow = false
        let url = URL(fileURLWithPath: "/tmp/test.mp3")
        await self.sut.importMeditation(from: url)

        // Then - Error should have been cleared at start
        XCTAssertNil(self.sut.errorMessage)
    }

    // MARK: - Import Opens Edit Sheet Tests

    func testImportMeditationOpensEditSheetWithDraft() async {
        // Given
        let url = URL(fileURLWithPath: "/tmp/test.mp3")

        // When
        await self.sut.importMeditation(from: url)

        // Then — Edit-Sheet zeigt den Draft (nicht eine persistierte Meditation).
        XCTAssertTrue(self.sut.showingEditSheet)
        XCTAssertNotNil(self.sut.meditationToEdit)
        XCTAssertNotNil(self.sut.pendingImport)
    }

    func testImportMeditationDoesNotOpenEditSheetOnError() async {
        // Given
        let url = URL(fileURLWithPath: "/tmp/test.mp3")
        self.mockMetadataService.extractShouldThrow = true

        // When
        await self.sut.importMeditation(from: url)

        // Then - Edit sheet should NOT be shown
        XCTAssertFalse(self.sut.showingEditSheet)
        XCTAssertNil(self.sut.meditationToEdit)
    }

    // MARK: - Preview Tests (AK-1: Long-Press starts preview)

    func testStartPreviewPlaysMeditationAudio() {
        // Given
        let meditation = self.createTestMeditation()

        // When
        self.sut.startPreview(for: meditation)

        // Then
        XCTAssertTrue(self.mockAudioService.playMeditationPreviewCalled)
        XCTAssertNotNil(self.mockAudioService.lastMeditationPreviewFileURL)
    }

    func testStartPreviewSetsPreviewingMeditationId() {
        // Given
        let meditation = self.createTestMeditation()

        // When
        self.sut.startPreview(for: meditation)

        // Then
        XCTAssertEqual(self.sut.previewingMeditationId, meditation.id)
    }

    func testStartPreviewWithPlaybackErrorDoesNotSetPreviewingId() {
        // Given
        let meditation = self.createTestMeditation()
        self.mockAudioService.shouldThrowOnPlay = true

        // When
        self.sut.startPreview(for: meditation)

        // Then
        XCTAssertNil(self.sut.previewingMeditationId)
    }

    func testStartPreviewWithMissingFileDoesNotPlay() {
        // Given
        let meditation = self.createTestMeditation()
        self.mockMeditationService.mockFileExists = false

        // When
        self.sut.startPreview(for: meditation)

        // Then
        XCTAssertFalse(self.mockAudioService.playMeditationPreviewCalled)
        XCTAssertNil(self.sut.previewingMeditationId)
    }

    // MARK: - Preview Tests (AK-2: Release stops preview with fade-out)

    func testStopPreviewStopsAudioPlayback() {
        // Given — preview is active
        let meditation = self.createTestMeditation()
        self.sut.startPreview(for: meditation)

        // When
        self.sut.stopPreview()

        // Then
        XCTAssertTrue(self.mockAudioService.stopMeditationPreviewCalled)
        XCTAssertNil(self.sut.previewingMeditationId)
    }

    func testStopPreviewDoesNothingWhenNoPreviewActive() {
        // When — no preview active
        self.sut.stopPreview()

        // Then
        XCTAssertFalse(self.mockAudioService.stopMeditationPreviewCalled)
    }

    // MARK: - Preview Tests (AK-4: Only one preview at a time)

    func testStartNewPreviewReplacesExistingPreview() {
        // Given — preview A is active
        let meditationA = self.createTestMeditation(name: "A")
        let meditationB = self.createTestMeditation(name: "B")
        self.sut.startPreview(for: meditationA)

        // When — start preview B
        self.sut.startPreview(for: meditationB)

        // Then — previewing meditation is B
        XCTAssertEqual(self.sut.previewingMeditationId, meditationB.id)
    }

    // MARK: Private

    // MARK: - Helper Methods

    private func createTestMeditation(teacher: String = "Teacher", name: String = "Meditation") -> GuidedMeditation {
        GuidedMeditation(
            localFilePath: "test.mp3",
            fileName: "test.mp3",
            duration: 600,
            teacher: teacher,
            name: name
        )
    }
}
