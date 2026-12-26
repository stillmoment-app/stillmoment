//
//  TranscriptArchive.swift
//  Still Moment
//
//  Infrastructure - Was vom gesprochenen Text bekannt und gespeichert ist (ios-067)
//

import Combine
import Foundation

/// Der Bestand des gesprochenen Texts: was je Meditation erkannt oder gescheitert ist, im
/// Speicher fuer die Suche und in den Dateien (`TranscriptFiles`) fuer den naechsten Start.
///
/// Haelt beides deckungsgleich und veroeffentlicht jede Aenderung als `TranscriptSnapshot`.
/// Gelesen und geschrieben wird abseits des Main-Threads. Wird eine Meditation entfernt,
/// waehrend ihr Bestand noch geladen oder geschrieben wird, kommt nichts von ihr zurueck.
@MainActor
final class TranscriptArchive {
    // MARK: Lifecycle

    /// - Parameter baseDirectory: Ordner, in dem der Unterordner `Transcripts` liegt.
    init(baseDirectory: URL) {
        self.files = TranscriptFiles(baseDirectory: baseDirectory)
    }

    // MARK: Internal

    /// Liefert beim Abonnieren sofort den letzten Stand und danach jede Aenderung.
    var snapshotPublisher: AnyPublisher<TranscriptSnapshot, Never> {
        self.snapshotSubject.eraseToAnyPublisher()
    }

    /// Wie weit die Erkennung je Meditation ist — die Grundlage fuer die Planung.
    private(set) var states: [UUID: TranscriptionState] = [:]

    /// Laedt, was in frueheren Sitzungen gespeichert wurde, und veroeffentlicht es.
    func load() async {
        let files = self.files
        let stored = await Task.detached(priority: .utility) {
            StoredTranscripts(files.loadAll())
        }.value
        self.states = stored.states.filter { !self.removedWhileLoading.contains($0.key) }
        self.spokenTexts = stored.spokenTexts.filter { !self.removedWhileLoading.contains($0.key) }
        self.removedWhileLoading = []
        self.isLoaded = true
        self.publish()
    }

    /// Merkt sich einen erkannten Text — fuer die Suche und ueber den Neustart hinaus.
    func keep(_ transcript: MeditationTranscript, for id: UUID) async {
        let record = TranscriptRecord(.transcript(transcript))
        let spokenText = await self.write(record, id: id) {
            SpokenText(transcript.text)
        }
        guard let spokenText else {
            return
        }
        self.states[id] = TranscriptionPlan.state(of: record)
        self.spokenTexts[id] = spokenText
        self.publish()
    }

    /// Zaehlt einen Fehlversuch, damit das Aufgeben einen Neustart uebersteht.
    ///
    /// Ein Text in einem aelteren Format ist mehr wert als der Zaehler: er wird nie
    /// ueberschrieben, der Zaehler gilt dann nur fuer diese Sitzung.
    func countFailedAttempt(for id: UUID) async {
        let record = TranscriptionPlan.record(afterFailedAttemptIn: self.states[id])
        if self.spokenTexts[id] == nil {
            guard await self.write(record, id: id, then: {}) != nil else {
                return
            }
        }
        self.states[id] = TranscriptionPlan.state(of: record)
        self.publish()
    }

    /// Merkt sich fuer diese Sitzung, dass es keine Audiodatei gibt.
    func markSkipped(_ id: UUID) {
        self.states[id] = .skipped
        self.publish()
    }

    /// Loescht alles zu einer Meditation, im Speicher und in den Dateien.
    func remove(id: UUID) {
        if !self.isLoaded {
            self.removedWhileLoading.insert(id)
        }
        if self.writesInProgress.contains(id) {
            self.removedWhileWriting.insert(id)
        }
        self.states[id] = nil
        self.spokenTexts[id] = nil
        self.files.delete(id: id)
        self.publish()
    }

    // MARK: Private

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

    private let files: TranscriptFiles
    private let snapshotSubject = CurrentValueSubject<TranscriptSnapshot, Never>(.empty)
    private var spokenTexts: [UUID: SpokenText] = [:]

    private var isLoaded = false
    private var removedWhileLoading: Set<UUID> = []
    private var writesInProgress: Set<UUID> = []
    private var removedWhileWriting: Set<UUID> = []

    private func publish() {
        self.snapshotSubject.send(TranscriptSnapshot(spokenTexts: self.spokenTexts, states: self.states))
    }

    /// Writes a record off the main thread, together with whatever else is prepared there.
    ///
    /// - Returns: The prepared value, or `nil` if the meditation was removed meanwhile —
    ///   then the file just written is deleted again.
    private func write<Prepared: Sendable>(
        _ record: TranscriptRecord,
        id: UUID,
        then prepare: @escaping @Sendable () -> Prepared
    ) async -> Prepared? {
        self.writesInProgress.insert(id)
        let files = self.files
        let prepared = await Task.detached(priority: .utility) {
            files.store(record, id: id)
            return prepare()
        }.value
        self.writesInProgress.remove(id)
        guard self.removedWhileWriting.remove(id) == nil else {
            self.files.delete(id: id)
            return nil
        }
        return prepared
    }
}
