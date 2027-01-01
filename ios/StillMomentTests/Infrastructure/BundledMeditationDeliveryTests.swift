//
//  BundledMeditationDeliveryTests.swift
//  Still Moment
//
//  Infrastructure tests - the breathing meditation that ships with the app (shared-151).
//  They run on a real library and with the real recordings from the app.
//

import CryptoKit
import XCTest
@testable import StillMoment

final class BundledMeditationDeliveryTests: XCTestCase {
    // MARK: Internal

    // swiftlint:disable:next implicitly_unwrapped_optional
    var storage: TestStorage!

    override func setUpWithError() throws {
        try super.setUpWithError()
        self.storage = try TestStorage()
    }

    override func tearDown() {
        self.storage?.remove()
        self.storage = nil
        super.tearDown()
    }

    // MARK: - New installation

    func testNewInstallationHasExactlyOneMeditationByUCLAMindful() throws {
        // When
        let library = self.launchApp()

        // Then
        let meditations = try library.loadMeditations()
        XCTAssertEqual(meditations.map(\.teacher), ["UCLA Mindful"])
        XCTAssertEqual(meditations.map(\.name), ["Breathing Meditation"])
        XCTAssertEqual(meditations.map(\.formattedDuration), ["5:31"])
    }

    func testGermanInstallationHasTheGermanRecording() throws {
        // When
        let library = self.launchApp(localization: "de")

        // Then
        let meditations = try library.loadMeditations()
        XCTAssertEqual(meditations.map(\.teacher), ["UCLA Mindful"])
        XCTAssertEqual(meditations.map(\.name), ["Atem-Meditation"])
        XCTAssertEqual(meditations.map(\.formattedDuration), ["5:35"])
    }

    func testFurtherLaunchesAddNothing() throws {
        // Given
        self.launchApp()

        // When
        self.launchApp()
        let library = self.launchApp()

        // Then
        XCTAssertEqual(try library.loadMeditations().count, 1)
    }

    // MARK: - Without internet

    func testRecordingLiesInTheLibraryUnchanged() throws {
        // SHA-256 of the files as UCLA offers them: the license allows no changes
        let originals = [
            "en": "a0323c1ee8f1233d287de1b4a167390713a9cd1ee3f12ef9cba74a421a76a2f7", // pragma: allowlist secret
            "de": "d31cb374939d7f49fcd08f68a959d6c696a7f8e059ff61cb09c7118e89bd727e" // pragma: allowlist secret
        ]
        for (localization, original) in originals {
            // Given
            let storage = try TestStorage()
            self.storage = storage
            let library = self.launchApp(localization: localization)

            // When
            let meditation = try XCTUnwrap(library.loadMeditations().first)
            let file = try XCTUnwrap(library.fileURL(for: meditation))

            // Then
            XCTAssertEqual(
                file.deletingLastPathComponent().standardizedFileURL.path,
                library.getMeditationsDirectory().standardizedFileURL.path
            )
            XCTAssertEqual(try self.sha256(of: file), original, localization)
        }
    }

    func testStatedDurationIsTheOneAnImportDetermines() async throws {
        for localization in ["en", "de"] {
            let recording = BundledMeditation.recording(appLocalization: localization)
            let file = try XCTUnwrap(BundledMeditationDelivery.fileURL(for: recording, in: .main))

            let metadata = try await AudioMetadataService().extractMetadata(from: file)

            XCTAssertEqual(recording.duration, metadata.duration, accuracy: 0.5, recording.fileName)
        }
    }

    // MARK: - No marking

    func testEntryLooksLikeTheSameFileImportedByHand() throws {
        // Given
        let library = self.launchApp()
        let delivered = try XCTUnwrap(library.loadMeditations().first)
        let file = try XCTUnwrap(library.fileURL(for: delivered))

        // When
        let imported = try library.addMeditation(from: file, draft: GuidedMeditation(
            localFilePath: "",
            fileName: delivered.fileName,
            duration: delivered.duration,
            teacher: delivered.teacher,
            name: delivered.name
        ))

        // Then: everything that is stored is the same, apart from what differs for every entry
        XCTAssertEqual(try self.storedValues(of: delivered), try self.storedValues(of: imported))
    }

    // MARK: - Editing and deleting

    func testEditedValuesStayAfterARestart() throws {
        // Given
        let library = self.launchApp()
        var meditation = try XCTUnwrap(library.loadMeditations().first)

        // When
        meditation.name = "Morning breath"
        meditation.teacher = "Diana Winston"
        meditation.startGongEnabled = true
        meditation.endGongEnabled = true
        try library.updateMeditation(meditation)

        // Then
        XCTAssertEqual(try self.launchApp().loadMeditations(), [meditation])
    }

    func testDeletingRemovesEntryAndAudioFileButNotTheFileInTheApp() throws {
        // Given
        let library = self.launchApp()
        let meditation = try XCTUnwrap(library.loadMeditations().first)
        let file = try XCTUnwrap(library.fileURL(for: meditation))

        // When
        try library.deleteMeditation(id: meditation.id)

        // Then
        XCTAssertEqual(try library.loadMeditations(), [])
        XCTAssertFalse(FileManager.default.fileExists(atPath: file.path))
        XCTAssertNotNil(BundledMeditationDelivery.fileURL(for: .recording(appLocalization: "en"), in: .main))
    }

    // MARK: - Deleted stays deleted

    func testDeletedMeditationDoesNotComeBack() throws {
        // Given
        try self.deleteAll(in: self.launchApp())

        // When
        let library = self.launchApp()

        // Then
        XCTAssertEqual(try library.loadMeditations(), [])
    }

    func testDeletedMeditationDoesNotComeBackAfterOwnMeditationsCameAndWent() throws {
        // Given
        let library = self.launchApp()
        try self.deleteAll(in: library)
        try self.importOwnMeditation(into: library)
        try self.deleteAll(in: library)

        // When
        let restarted = self.launchApp()

        // Then
        XCTAssertEqual(try restarted.loadMeditations(), [])
    }

    // MARK: - Update

    func testUpdateWithEmptyLibraryGetsTheMeditation() throws {
        // Given: an earlier version left an empty library list
        try self.library().saveMeditations([])

        // When
        let library = self.launchApp()

        // Then
        XCTAssertEqual(try library.loadMeditations().map(\.teacher), ["UCLA Mindful"])
    }

    func testUpdateWithMeditationsGetsNothing() throws {
        // Given
        try self.library().saveMeditations([UpgradeTestData.meditation])

        // When
        let library = self.launchApp()

        // Then
        XCTAssertEqual(try library.loadMeditations(), [UpgradeTestData.meditation])
    }

    func testUpdateWithMeditationsStaysEmptyAfterTheUserClearsTheLibrary() throws {
        // Given
        try self.library().saveMeditations([UpgradeTestData.meditation])
        try self.deleteAll(in: self.launchApp())

        // When
        let library = self.launchApp()

        // Then
        XCTAssertEqual(try library.loadMeditations(), [])
    }

    func testLibraryFromBeforeTheFileCopiesGetsNothingAndIsStillMigratedLater() throws {
        // Given: entries that still point to files outside the app
        let old = GuidedMeditation(
            fileBookmark: Data([1, 2, 3]),
            fileName: "old.mp3",
            duration: 600,
            teacher: "Tara Brach",
            name: "Old"
        )
        try self.library().saveMeditations([old])
        let stored = self.storedLibrary

        // When
        let library = self.launchApp()

        // Then
        XCTAssertTrue(library.needsMigration())
        XCTAssertEqual(self.storedLibrary, stored)
        XCTAssertEqual(self.audioFiles(of: library), [])
    }

    // MARK: - Failures

    func testFailedCopyIsMadeUpForAtTheNextLaunch() throws {
        // Given: no folder can be created where the recording should go
        let folder = self.library().getMeditationsDirectory()
        try Data().write(to: folder)

        // When / Then
        XCTAssertEqual(try self.launchApp().loadMeditations(), [])

        // When / Then
        try FileManager.default.removeItem(at: folder)
        XCTAssertEqual(try self.launchApp().loadMeditations().map(\.teacher), ["UCLA Mindful"])
    }

    func testAppEndingBeforeTheDecisionIsRememberedDoesNotAddASecondMeditation() throws {
        // Given: the meditation was stored, but the app ended before it remembered the decision
        let before = try self.launchApp().loadMeditations()
        self.storage.userDefaults.removeObject(forKey: BundledMeditationDelivery.markerKey)

        // When / Then
        XCTAssertEqual(try self.launchApp().loadMeditations(), before)
        XCTAssertEqual(before.count, 1)

        // When / Then: this start remembered it, so even a cleared library stays empty
        try self.deleteAll(in: self.library())
        XCTAssertEqual(try self.launchApp().loadMeditations(), [])
    }

    func testUnreadableLibraryIsLeftAlone() {
        // Given
        let unreadable = Data("not a library".utf8)
        self.storage.userDefaults.set(unreadable, forKey: Self.libraryKey)

        // When
        let library = self.launchApp()

        // Then: nothing overwrites what a later version may still be able to read
        XCTAssertEqual(self.storedLibrary, unreadable)
        XCTAssertEqual(self.audioFiles(of: library), [])
    }

    // MARK: - Change of language

    func testChangeOfLanguageKeepsTheRecording() throws {
        // Given
        let before = try self.launchApp(localization: "de").loadMeditations()

        // When
        let after = try self.launchApp(localization: "en").loadMeditations()

        // Then
        XCTAssertEqual(after.map(\.name), ["Atem-Meditation"])
        XCTAssertEqual(after, before)
    }

    func testChangeOfLanguageDoesNotBringADeletedMeditationBack() throws {
        // Given
        try self.deleteAll(in: self.launchApp(localization: "de"))

        // When
        let library = self.launchApp(localization: "en")

        // Then
        XCTAssertEqual(try library.loadMeditations(), [])
    }

    // MARK: Private

    private static let libraryKey = "guidedMeditationsLibrary"

    private var storedLibrary: Data? {
        self.storage.userDefaults.data(forKey: Self.libraryKey)
    }

    /// The library as a newly started app sees it
    private func library() -> GuidedMeditationService {
        GuidedMeditationService(userDefaults: self.storage.userDefaults, baseDirectory: self.storage.baseDirectory)
    }

    /// Every call is a new start of the app on the same storage.
    @discardableResult
    private func launchApp(localization: String = "en") -> GuidedMeditationService {
        let library = self.library()
        _ = BundledMeditationDelivery.deliverIfNeeded(
            userDefaults: self.storage.userDefaults,
            meditationService: library,
            appLocalization: localization
        )
        return library
    }

    private func deleteAll(in library: GuidedMeditationService) throws {
        let meditations = try library.loadMeditations()
        XCTAssertFalse(meditations.isEmpty, "Nothing to delete")
        for meditation in meditations {
            try library.deleteMeditation(id: meditation.id)
        }
    }

    private func importOwnMeditation(into library: GuidedMeditationService) throws {
        let file = self.storage.baseDirectory.appendingPathComponent("own.mp3")
        try Data("own".utf8).write(to: file)
        _ = try library.addMeditation(from: file, draft: GuidedMeditation(
            localFilePath: "",
            fileName: "own.mp3",
            duration: 60,
            teacher: "Me",
            name: "Own"
        ))
    }

    private func audioFiles(of library: GuidedMeditationService) -> [String] {
        (try? FileManager.default.contentsOfDirectory(atPath: library.getMeditationsDirectory().path)) ?? []
    }

    private func sha256(of file: URL) throws -> String {
        try SHA256.hash(data: Data(contentsOf: file)).map { String(format: "%02x", $0) }.joined()
    }

    /// What the library stores about an entry, without id, path and date.
    private func storedValues(of meditation: GuidedMeditation) throws -> NSDictionary {
        let json = try JSONSerialization.jsonObject(with: JSONEncoder().encode(meditation))
        var values = try XCTUnwrap(json as? [String: Any])
        for key in ["id", "localFilePath", "dateAdded"] {
            XCTAssertNotNil(values.removeValue(forKey: key), key)
        }
        return values as NSDictionary
    }
}
