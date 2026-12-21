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
/// Hinter der kleinen Schnittstelle liegt alles Uebrige: immer nur ein Auftrag zur Zeit,
/// die Ablage je Meditation (`TranscriptFiles`) samt Zaehler der Fehlversuche und das Laden
/// des Gespeicherten abseits des Main-Threads. Gearbeitet wird erst ab der ersten Nutzung,
/// nie beim Aufbau des Objektgraphen.
@MainActor
final class MeditationTranscriptProvider: MeditationTranscriptProviderProtocol {
    // MARK: Lifecycle

    /// - Parameters:
    ///   - transcriptionService: Erkennt eine Audiodatei in einer Sprache.
    ///   - conditionsProvider: Meldet, ob das Geraet gerade erkennen darf.
    ///   - meditationService: Loest eine Meditation zu ihrer Audiodatei auf (`fileURL(for:)`).
    ///   - baseDirectory: Ordner, in dem der Unterordner `Transcripts` liegt.
    ///   - appLanguage: Die Sprache der App — sie wird zuerst angetestet und gewinnt bei Gleichstand.
    init(
        transcriptionService: TranscriptionServiceProtocol,
        conditionsProvider: DeviceConditionsProviderProtocol,
        meditationService: GuidedMeditationServiceProtocol,
        baseDirectory: URL,
        appLanguage: TranscriptLanguage
    ) {
        self.transcriptionService = transcriptionService
        self.conditionsProvider = conditionsProvider
        self.meditationService = meditationService
        self.files = TranscriptFiles(baseDirectory: baseDirectory)
        self.appLanguage = appLanguage
    }

    // MARK: Internal

    var snapshotPublisher: AnyPublisher<TranscriptSnapshot, Never> {
        self.startIfNeeded()
        return self.snapshotSubject.eraseToAnyPublisher()
    }

    func keepTranscribed(_ library: [GuidedMeditation]) {
        self.startIfNeeded()
        self.library = library
        self.startNextJob()
    }

    func remove(id: UUID) {
        self.startIfNeeded()
        if !self.isLoaded {
            self.removedWhileLoading.insert(id)
        }
        if self.jobMeditationID == id {
            // The running job belongs to the removed meditation: its result is discarded
            self.job?.cancel()
            self.jobMeditationID = nil
        }
        self.library.removeAll { $0.id == id }
        self.failedThisSession.remove(id)
        self.interruptedThisSession.removeAll { $0 == id }
        self.states[id] = nil
        self.spokenTexts[id] = nil
        self.files.delete(id: id)
        self.publish()
    }

    // MARK: Private

    /// What a job ended with.
    private enum JobOutcome {
        case recognized(MeditationTranscript)
        case failed
        case skipped
        /// Nothing can be recognized right now — wait for the next occasion
        case notNow
        case cancelled
    }

    /// What was stored in earlier sessions, prepared for the search off the main thread.
    private struct StoredTranscripts {
        // MARK: Lifecycle

        init(_ records: [UUID: TranscriptRecord]) {
            self.states = records.mapValues { TranscriptionPlan.state(of: $0) }
            // A text in an older format stays searchable until it is recognized again
            self.spokenTexts = records.compactMapValues(\.transcript).mapValues { SpokenText($0.text) }
        }

        // MARK: Internal

        let states: [UUID: TranscriptionState]
        let spokenTexts: [UUID: SpokenText]
    }

    private let transcriptionService: TranscriptionServiceProtocol
    private let conditionsProvider: DeviceConditionsProviderProtocol
    private let meditationService: GuidedMeditationServiceProtocol
    private let files: TranscriptFiles
    private let appLanguage: TranscriptLanguage

    private let snapshotSubject = CurrentValueSubject<TranscriptSnapshot, Never>(.empty)
    private var states: [UUID: TranscriptionState] = [:]
    private var spokenTexts: [UUID: SpokenText] = [:]
    /// The library as last reported. Only says what to recognize — never what to delete.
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
    private var removedWhileLoading: Set<UUID> = []

    /// The one job in progress; stays set until the job has ended completely.
    private var job: Task<Void, Never>?
    /// The meditation the job works on; `nil` once it was removed meanwhile.
    private var jobMeditationID: UUID?
    /// An occasion to plan came up while a job was still ending — it is made up for afterwards.
    private var plansAgainAfterJob = false

    /// How much of a file is recognized to probe a language: three minutes from the first
    /// spoken word (`TranscriptionTimeLimit`), so intro music does not use up the probe.
    /// Short enough that a job, which starts over after every interruption, still gets through.
    private static let probeDuration: TimeInterval = 180

    private func publish() {
        self.snapshotSubject.send(TranscriptSnapshot(spokenTexts: self.spokenTexts, states: self.states))
    }

    // MARK: - Start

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
        let files = self.files
        Task { [weak self] in
            let stored = await Task.detached(priority: .utility) {
                StoredTranscripts(files.loadAll())
            }.value
            self?.finishLoading(stored)
        }
    }

    private func finishLoading(_ stored: StoredTranscripts) {
        self.states = stored.states.filter { !self.removedWhileLoading.contains($0.key) }
        self.spokenTexts = stored.spokenTexts.filter { !self.removedWhileLoading.contains($0.key) }
        self.removedWhileLoading = []
        self.isLoaded = true
        self.publish()
        self.startNextJob()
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
            states: self.states,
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
        let outcome = await self.attempt(meditation)
        Logger.infrastructure.info(
            "Transcription job ended",
            metadata: ["name": meditation.name, "outcome": Self.label(of: outcome)]
        )
        let continues = await self.conclude(outcome, for: meditation.id)
        self.job = nil
        self.jobMeditationID = nil
        if continues || self.plansAgainAfterJob {
            self.startNextJob()
        }
    }

    private func attempt(_ meditation: GuidedMeditation) async -> JobOutcome {
        // Asked again before every job: what the device can recognize may change at any time
        var availabilities: [TranscriptLanguage: TranscriptionAvailability] = [:]
        for language in TranscriptLanguage.candidates(appLanguageFirst: self.appLanguage) {
            availabilities[language] = await self.transcriptionService.availability(for: language)
        }
        let languages = TranscriptLanguageChoice.probeOrder(
            appLanguage: self.appLanguage,
            availabilities: availabilities
        )
        Logger.infrastructure.info("Transcription languages", metadata: [
            "availabilities": availabilities.map { "\($0.key.rawValue)=\($0.value)" }.sorted().joined(separator: ","),
            "probeOrder": languages.map(\.rawValue).joined(separator: ",")
        ])
        guard !languages.isEmpty else {
            return .notNow
        }
        guard let fileURL = self.meditationService.fileURL(for: meditation) else {
            return .skipped
        }
        do {
            return try await .recognized(self.recognize(fileURL, in: languages))
        } catch {
            return Self.outcome(of: error, for: meditation.id)
        }
    }

    private static func label(of outcome: JobOutcome) -> String {
        switch outcome {
        case .recognized: "recognized"
        case .failed: "failed"
        case .skipped: "skipped"
        case .notNow: "notNow"
        case .cancelled: "cancelled"
        }
    }

    /// Tells a failed attempt from "not now": a cancelled job and a missing language model
    /// never count against the meditation.
    private static func outcome(of error: Error, for id: UUID) -> JobOutcome {
        if Task.isCancelled {
            return .cancelled
        }
        if error is CancellationError || error as? TranscriptionError == .languageModelUnavailable {
            return .notNow
        }
        Logger.infrastructure.error("Transcription failed", error: error, metadata: ["id": id.uuidString])
        return .failed
    }

    /// Recognizes the file in the language that fits best.
    ///
    /// With two languages both are probed on the first minutes of speech, in the order given,
    /// then the whole file is recognized once, in the winner. A single language is taken
    /// without probing. A file without speech is done after the first probe.
    private func recognize(
        _ fileURL: URL,
        in languages: [TranscriptLanguage]
    ) async throws -> MeditationTranscript {
        var probes: [TranscriptProbe] = []
        if languages.count > 1 {
            for language in languages {
                try Task.checkCancellation()
                let probe = try await self.transcriptionService.transcribe(
                    fileURL: fileURL,
                    language: language,
                    upTo: Self.probeDuration
                )
                probes.append(TranscriptProbe(language: language, confidence: probe.meanConfidence))
                Logger.infrastructure.info("Transcription probe done", metadata: [
                    "language": language.rawValue,
                    "confidence": probe.meanConfidence,
                    "segments": probe.segments.count
                ])
                if probes.count == 1, probe.segments.isEmpty {
                    // A probe counts from the first spoken word, so one without any segment has
                    // been through the whole file: there is no speech, and nothing more to find
                    return MeditationTranscript(
                        language: languages.contains(self.appLanguage) ? self.appLanguage : language,
                        probes: probes,
                        segments: []
                    )
                }
            }
        }
        let chosen = TranscriptLanguageChoice.language(for: probes, appLanguage: self.appLanguage)
        guard let language = chosen ?? languages.first else {
            throw TranscriptionError.languageModelUnavailable
        }
        try Task.checkCancellation()
        let result = try await self.transcriptionService.transcribe(fileURL: fileURL, language: language, upTo: nil)
        if probes.isEmpty {
            probes = [TranscriptProbe(language: language, confidence: result.meanConfidence)]
        }
        return MeditationTranscript(
            language: language,
            probes: self.inStoredOrder(probes),
            segments: result.segments
        )
    }

    /// The probes as they are stored: app language first, whatever order they were run in.
    private func inStoredOrder(_ probes: [TranscriptProbe]) -> [TranscriptProbe] {
        TranscriptLanguage.candidates(appLanguageFirst: self.appLanguage).compactMap { language in
            probes.first { $0.language == language }
        }
    }

    /// Records what the job ended with.
    ///
    /// - Returns: Whether the next job may start right away.
    private func conclude(_ outcome: JobOutcome, for id: UUID) async -> Bool {
        guard self.jobMeditationID == id else {
            return true
        }
        self.interruptedThisSession.removeAll { $0 == id }
        switch outcome {
        case let .recognized(transcript):
            await self.keep(transcript, for: id)
            return true
        case .failed:
            self.failedThisSession.insert(id)
            await self.countFailedAttempt(for: id)
            return true
        case .skipped:
            self.states[id] = .skipped
            self.publish()
            return true
        case .cancelled:
            self.interruptedThisSession.append(id)
            return true
        case .notNow:
            return false
        }
    }

    /// Stores and publishes what the domain notes after a failed attempt, so that giving up
    /// survives a restart.
    private func countFailedAttempt(for id: UUID) async {
        let record = TranscriptionPlan.record(afterFailedAttemptIn: self.states[id])
        // A text in an older format is worth more than the count: it is never overwritten
        if self.spokenTexts[id] == nil {
            let files = self.files
            await Task.detached(priority: .utility) {
                files.store(record, id: id)
            }.value
            guard self.jobMeditationID == id else {
                // Removed while the count was being written
                self.files.delete(id: id)
                return
            }
        }
        self.states[id] = TranscriptionPlan.state(of: record)
        self.publish()
    }

    private func keep(_ transcript: MeditationTranscript, for id: UUID) async {
        let record = TranscriptRecord(.transcript(transcript))
        let files = self.files
        let spokenText = await Task.detached(priority: .utility) {
            files.store(record, id: id)
            return SpokenText(transcript.text)
        }.value
        guard self.jobMeditationID == id else {
            // Removed while the text was being written
            self.files.delete(id: id)
            return
        }
        self.states[id] = TranscriptionPlan.state(of: record)
        self.spokenTexts[id] = spokenText
        self.publish()
    }
}
