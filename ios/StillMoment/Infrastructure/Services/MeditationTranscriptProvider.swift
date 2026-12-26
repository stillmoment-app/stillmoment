//
//  MeditationTranscriptProvider.swift
//  Still Moment
//
//  Infrastructure - Gesprochener Text der Bibliothek (ios-067)
//

import Combine
import Foundation
import OSLog

/// Haelt den gesprochenen Text der Bibliothek bereit und laesst ihn nach und nach entstehen.
///
/// Hier liegt die Planung: welche Meditation als naechste dran ist (`TranscriptionPlan`),
/// immer nur ein Auftrag zur Zeit, Abbrechen und Wiederaufnehmen nach den Geraetebedingungen.
/// Die Bibliothek liest der Provider selbst aus dem gespeicherten Bestand. Eine Datei erkennt
/// `TranscriptRecognizer`, was bekannt und gespeichert ist, haelt `TranscriptArchive`.
/// Gearbeitet wird erst ab der ersten Nutzung, nie beim Aufbau des Objektgraphen.
@MainActor
final class MeditationTranscriptProvider: MeditationTranscriptProviderProtocol {
    // MARK: Lifecycle

    /// - Parameters:
    ///   - transcriptionService: Erkennt eine Audiodatei in einer Sprache.
    ///   - conditionsProvider: Meldet, ob das Geraet gerade erkennen darf.
    ///   - meditationService: Die gespeicherte Bibliothek und die Audiodatei je Meditation.
    ///   - baseDirectory: Ordner, in dem der Unterordner `Transcripts` liegt.
    ///   - appLanguage: Die Sprache der App — sie wird zuerst angetestet und gewinnt bei Gleichstand.
    init(
        transcriptionService: TranscriptionServiceProtocol,
        conditionsProvider: DeviceConditionsProviderProtocol,
        meditationService: GuidedMeditationServiceProtocol,
        baseDirectory: URL,
        appLanguage: TranscriptLanguage
    ) {
        self.recognizer = TranscriptRecognizer(transcriptionService: transcriptionService, appLanguage: appLanguage)
        self.conditionsProvider = conditionsProvider
        self.meditationService = meditationService
        self.archive = TranscriptArchive(baseDirectory: baseDirectory)
    }

    // MARK: Internal

    var snapshotPublisher: AnyPublisher<TranscriptSnapshot, Never> {
        self.startIfNeeded()
        return self.archive.snapshotPublisher
    }

    func catchUp() {
        self.startIfNeeded()
        guard self.isLoaded else {
            // The library is read as soon as the stored texts are loaded
            return
        }
        self.readLibrary()
        self.startNextJob()
    }

    func remove(id: UUID) {
        self.startIfNeeded()
        if self.jobMeditationID == id {
            // The running job belongs to the removed meditation: its result is discarded
            self.job?.cancel()
            self.jobMeditationID = nil
        }
        self.library.removeAll { $0.id == id }
        self.failedThisSession.remove(id)
        self.interruptedThisSession.removeAll { $0 == id }
        self.archive.remove(id: id)
    }

    // MARK: Private

    private let recognizer: TranscriptRecognizer
    private let conditionsProvider: DeviceConditionsProviderProtocol
    private let meditationService: GuidedMeditationServiceProtocol
    private let archive: TranscriptArchive

    /// The stored library as last read. Only says what to recognize — never what to delete.
    private var library: [GuidedMeditation] = []

    /// Meditations whose recognition failed since this provider was created. They are not
    /// attempted again before the next app start, so a passing problem costs one attempt only.
    private var failedThisSession: Set<UUID> = []

    /// Meditations whose recognition was cancelled since this provider was created, the one
    /// interrupted longest ago first. They go to the back of the line (`TranscriptionPlan`).
    private var interruptedThisSession: [UUID] = []

    /// The device conditions as last reported; `nil` until the first report.
    private var conditions: DeviceConditions?
    private var conditionsSubscription: AnyCancellable?

    private var isStarted = false
    private var isLoaded = false

    /// The one job in progress; stays set until the job has ended completely.
    private var job: Task<Void, Never>?
    /// The meditation the job works on; `nil` once it was removed meanwhile.
    private var jobMeditationID: UUID?
    /// An occasion to plan came up while a job was still ending — it is made up for afterwards.
    private var plansAgainAfterJob = false

    // MARK: - Start

    /// Once started, the provider follows the stored library: whatever starts it, catching up
    /// begins as soon as the stored texts are loaded.
    private func startIfNeeded() {
        guard !self.isStarted else {
            return
        }
        self.isStarted = true
        self.conditionsSubscription = self.conditionsProvider.conditionsPublisher
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] conditions in
                self?.conditionsChanged(to: conditions)
            }
        Task { [weak self] in
            await self?.archive.load()
            self?.finishLoading()
        }
    }

    private func finishLoading() {
        self.isLoaded = true
        self.readLibrary()
        self.startNextJob()
    }

    /// Reads the stored library. Read on the main actor like the library screen does — it is a
    /// small decode, and the service is not safe to share across threads.
    ///
    /// A library that cannot be read is not an empty one: what is known stays, until the next
    /// `catchUp()`. A library still waiting for its migration is left to the library screen,
    /// which shows the migration and calls `catchUp()` afterwards.
    private func readLibrary() {
        guard !self.meditationService.needsMigration() else {
            Logger.infrastructure.info("Transcription waits for the library migration")
            return
        }
        do {
            self.library = try self.meditationService.loadMeditations()
            Logger.infrastructure.info("Transcription read the library", metadata: ["library": self.library.count])
        } catch {
            Logger.infrastructure.error("Transcription could not read the library", error: error)
        }
    }

    /// Unfavourable conditions cancel the running job (it starts over later); favourable
    /// ones are the occasion to plan again.
    private func conditionsChanged(to conditions: DeviceConditions) {
        self.conditions = conditions
        Logger.infrastructure.info("Transcription conditions changed", metadata: [
            "allowed": conditions.allowsTranscription,
            "foreground": conditions.isAppInForeground,
            "audioSession": conditions.isAudioSessionActive,
            "lowPower": conditions.isLowPowerModeEnabled,
            "thermal": "\(conditions.thermalState)"
        ])
        if conditions.allowsTranscription {
            self.startNextJob()
        } else {
            self.job?.cancel()
        }
    }

    // MARK: - Jobs

    private func startNextJob() {
        guard self.job == nil else {
            self.plansAgainAfterJob = true
            return
        }
        guard self.isLoaded, self.conditions?.allowsTranscription == true else {
            return
        }
        let next = TranscriptionPlan.next(
            in: self.library,
            states: self.archive.states,
            failedThisSession: self.failedThisSession,
            interruptedThisSession: self.interruptedThisSession
        )
        guard let meditation = next else {
            Logger.infrastructure.debug("Transcription has nothing open", metadata: ["library": self.library.count])
            return
        }
        Logger.infrastructure.info("Transcription job starts", metadata: ["name": meditation.name])
        self.plansAgainAfterJob = false
        self.jobMeditationID = meditation.id
        self.job = Task(priority: .utility) { [weak self] in
            await self?.run(meditation)
        }
    }

    private func run(_ meditation: GuidedMeditation) async {
        let fileURL = self.meditationService.fileURL(for: meditation)
        let outcome = await self.recognizer.recognize(fileURL, id: meditation.id)
        Logger.infrastructure.info(
            "Transcription job ended",
            metadata: ["name": meditation.name, "outcome": outcome.label]
        )
        let continues = await self.conclude(outcome, for: meditation.id)
        self.job = nil
        self.jobMeditationID = nil
        if continues || self.plansAgainAfterJob {
            self.startNextJob()
        }
    }

    /// Records what the job ended with.
    ///
    /// - Returns: Whether the next job may start right away.
    private func conclude(_ outcome: TranscriptRecognizer.Outcome, for id: UUID) async -> Bool {
        guard self.jobMeditationID == id else {
            // Removed while it was recognized
            return true
        }
        self.interruptedThisSession.removeAll { $0 == id }
        switch outcome {
        case let .recognized(transcript):
            await self.archive.keep(transcript, for: id)
            return true
        case .failed:
            self.failedThisSession.insert(id)
            await self.archive.countFailedAttempt(for: id)
            return true
        case .skipped:
            self.archive.markSkipped(id)
            return true
        case .cancelled:
            self.interruptedThisSession.append(id)
            return true
        case .notNow:
            return false
        }
    }
}
