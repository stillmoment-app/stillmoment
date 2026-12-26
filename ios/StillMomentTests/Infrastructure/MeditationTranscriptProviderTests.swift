//
//  MeditationTranscriptProviderTests.swift
//  Still Moment
//
//  ios-067: Was der Provider des gesprochenen Texts zusagt — mit gesteuerter Erkennung,
//  gesteuerten Geraetebedingungen und einem echten Verzeichnis.
//

import Combine
import XCTest
@testable import StillMoment

@MainActor
final class MeditationTranscriptProviderTests: XCTestCase {
    // MARK: Internal

    // swiftlint:disable implicitly_unwrapped_optional
    var storage: TestStorage!
    var engine: MockTranscriptionService!
    var conditions: MockDeviceConditionsProvider!
    var meditationService: MockGuidedMeditationService!
    var sut: MeditationTranscriptProvider!
    // swiftlint:enable implicitly_unwrapped_optional

    /// The latest snapshot the provider under test published
    var snapshot = TranscriptSnapshot.empty

    override func setUpWithError() throws {
        try super.setUpWithError()
        self.storage = try TestStorage()
        self.engine = MockTranscriptionService()
        self.conditions = MockDeviceConditionsProvider()
        self.meditationService = MockGuidedMeditationService()
        self.engine.activity
            .sink { [weak self] in self?.events.send() }
            .store(in: &self.cancellables)
        self.startProvider()
    }

    override func tearDown() {
        self.engine.cancelAllRuns()
        self.cancellables.removeAll()
        self.snapshotSubscription = nil
        self.sut = nil
        self.engine = nil
        self.conditions = nil
        self.meditationService = nil
        self.storage.remove()
        self.storage = nil
        super.tearDown()
    }

    // MARK: - Erkennen und merken

    func testImportedMeditationBecomesFindableByItsSpokenText() async {
        // Given
        let meditation = self.makeMeditation("felsen.mp3")

        // When — the import is stored and the engine recognizes the file
        self.changeLibrary([meditation])
        await self.waitForRun(1)
        self.engine.finish(text: "Ein Felsen am Meer", confidence: 0.8)

        // Then — the spoken text is published for the search
        await self.waitUntil("spoken text published") { self.snapshot.spokenTexts[meditation.id] != nil }
        XCTAssertEqual(self.snapshot.spokenTexts[meditation.id]?.original, "Ein Felsen am Meer")
        XCTAssertEqual(
            self.snapshot.states[meditation.id],
            .done(language: .german, probes: [TranscriptProbe(language: .german, confidence: 0.8)])
        )
        XCTAssertEqual(self.engine.calls, [.init(fileName: "felsen.mp3", language: .german, timeLimit: nil)])
    }

    func testRecognizedTextIsStillThereAfterRestart() async {
        // Given — a meditation was recognized
        let meditation = self.makeMeditation()
        await self.recognize(meditation, text: "Atme ruhig ein")

        // When — the app starts again on the same storage
        self.startProvider()

        // Then — the text is published without recognizing anything again
        await self.waitUntil("stored text published") { self.snapshot.spokenTexts[meditation.id] != nil }
        XCTAssertEqual(self.snapshot.spokenTexts[meditation.id]?.original, "Atme ruhig ein")
        XCTAssertEqual(
            self.snapshot.states[meditation.id],
            .done(language: .german, probes: [TranscriptProbe(language: .german, confidence: 0.9)])
        )
        XCTAssertEqual(self.engine.calls.count, 1)
    }

    func testMeditationsAreRecognizedOneAtATime() async {
        // Given — a library that was there before the update
        let library = [self.makeMeditation("a.mp3"), self.makeMeditation("b.mp3"), self.makeMeditation("c.mp3")]

        // When — all of them are caught up
        self.changeLibrary(library)
        for run in 1...3 {
            await self.waitForRun(run)
            XCTAssertEqual(self.engine.runsInProgress, 1)
            self.engine.finish()
        }

        // Then — each one was recognized, never two at the same time
        await self.waitUntil("all recognized") { self.snapshot.spokenTexts.count == 3 }
        XCTAssertEqual(Set(self.engine.calls.map(\.fileName)), ["a.mp3", "b.mp3", "c.mp3"])
        XCTAssertEqual(self.engine.maxRunsInProgress, 1)
    }

    // MARK: - Loeschen

    func testRemovingAMeditationDeletesItsStoredText() async {
        // Given
        let meditation = self.makeMeditation()
        await self.recognize(meditation)
        XCTAssertTrue(self.hasStoredFile(for: meditation))

        // When
        self.sut.remove(id: meditation.id)

        // Then — gone from the search and from the storage
        XCTAssertNil(self.snapshot.spokenTexts[meditation.id])
        XCTAssertNil(self.snapshot.states[meditation.id])
        XCTAssertFalse(self.hasStoredFile(for: meditation))
    }

    func testAnEmptyLibraryDeletesNoStoredText() async {
        // Given — a recognized meditation
        let meditation = self.makeMeditation()
        await self.recognize(meditation, text: "Stille")

        // When — the stored library is empty (say, everything was deleted elsewhere),
        // and afterwards another meditation is recognized
        self.changeLibrary([])
        await self.recognize(self.makeMeditation("other.mp3"))

        // Then — the stored text is untouched
        XCTAssertEqual(self.snapshot.spokenTexts[meditation.id]?.original, "Stille")
        XCTAssertTrue(self.hasStoredFile(for: meditation))
    }

    // MARK: - Helpers

    /// Starts a provider on the test storage — a second call is an app restart.
    func startProvider() {
        self.snapshot = .empty
        self.sut = MeditationTranscriptProvider(
            transcriptionService: self.engine,
            conditionsProvider: self.conditions,
            meditationService: self.meditationService,
            baseDirectory: self.storage.baseDirectory,
            appLanguage: .german
        )
        self.snapshotSubscription = self.sut.snapshotPublisher.sink { [weak self] snapshot in
            self?.snapshot = snapshot
            self?.events.send()
        }
    }

    func makeMeditation(_ fileName: String = "meditation.mp3", addedAt seconds: TimeInterval = 0) -> GuidedMeditation {
        GuidedMeditation(
            localFilePath: fileName,
            fileName: fileName,
            duration: 1800,
            teacher: "Teacher",
            name: fileName,
            dateAdded: Date(timeIntervalSince1970: seconds)
        )
    }

    /// Stores a library, as an import or edit would, and lets the provider catch up on it.
    func changeLibrary(_ library: [GuidedMeditation]) {
        self.meditationService.meditations = library
        self.sut.catchUp()
    }

    /// Lets the provider recognize one meditation from start to finish (one language available).
    func recognize(_ meditation: GuidedMeditation, text: String = "spoken text") async {
        let runsBefore = self.engine.calls.count
        self.changeLibrary([meditation])
        await self.waitForRun(runsBefore + 1)
        self.engine.finish(text: text)
        await self.waitUntil("\(meditation.fileName) recognized") { self.snapshot.spokenTexts[meditation.id] != nil }
    }

    /// Waits until the engine works on its n-th recognition run.
    func waitForRun(_ number: Int, file: StaticString = #filePath, line: UInt = #line) async {
        await self.waitUntil("recognition run \(number) started", file: file, line: line) {
            self.engine.calls.count == number && self.engine.runsInProgress == 1
        }
    }

    /// Waits for something the provider or the engine does — event-driven, no polling.
    func waitUntil(
        _ description: String,
        file: StaticString = #filePath,
        line: UInt = #line,
        _ condition: @escaping @MainActor () -> Bool
    ) async {
        await self.waitUntil(description, on: self.events, file: file, line: line, condition)
    }

    func hasStoredFile(for meditation: GuidedMeditation) -> Bool {
        let file = self.storage.baseDirectory
            .appendingPathComponent("Transcripts")
            .appendingPathComponent("\(meditation.id.uuidString).json")
        return FileManager.default.fileExists(atPath: file.path)
    }

    // MARK: Private

    private let events = PassthroughSubject<Void, Never>()
    private var cancellables = Set<AnyCancellable>()
    private var snapshotSubscription: AnyCancellable?
}
