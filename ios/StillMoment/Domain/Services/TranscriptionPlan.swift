//
//  TranscriptionPlan.swift
//  Still Moment
//
//  Domain Service - Welche Meditation als Naechstes erkannt wird (ios-067)
//

import Foundation

/// Entscheidet, welche Meditation als Naechstes erkannt wird und wann die App aufgibt.
enum TranscriptionPlan {
    // MARK: Internal

    /// Nach so vielen Fehlversuchen gibt die App fuer eine Meditation auf.
    static let maxFailedAttempts = 3

    /// Der Zustand, der sich aus dem Gespeicherten ergibt.
    ///
    /// Nichts gespeichert oder ein aelteres Format heisst offen, ohne Fehlversuche —
    /// ein neues Format bekommt alle Versuche neu.
    static func state(
        of stored: TranscriptRecord?,
        currentFormatVersion: Int = TranscriptRecord.currentFormatVersion
    ) -> TranscriptionState {
        guard let stored, stored.formatVersion >= currentFormatVersion else {
            return .open(attempts: 0)
        }
        switch stored.content {
        case let .transcript(transcript):
            return .done(language: transcript.language, probes: transcript.probes)
        case let .failedAttempts(attempts):
            return attempts >= self.maxFailedAttempts ? .failed : .open(attempts: attempts)
        }
    }

    /// Was nach einem weiteren Fehlversuch festgehalten wird: ein Fehlversuch mehr als bisher.
    ///
    /// - Parameter state: Der Zustand der Meditation vor dem Versuch; `nil`, wenn sie noch
    ///   nicht angefasst wurde.
    static func record(afterFailedAttemptIn state: TranscriptionState?) -> TranscriptRecord {
        var attempts = 1
        if case let .open(earlier) = state {
            attempts += earlier
        }
        return TranscriptRecord(.failedAttempts(attempts))
    }

    /// Die Meditation, die als Naechstes erkannt wird — `nil`, wenn nichts offen ist.
    ///
    /// Geplant wird nur, was in der Bibliothek steht. Die zuletzt hinzugefuegte offene
    /// Meditation kommt zuerst, damit ein Import nicht hinter dem ganzen Bestand wartet.
    /// Eine unterbrochene Meditation stellt sich hinten an: sonst hielte eine einzige lange
    /// Aufnahme, die nie am Stueck durchlaeuft, den ganzen Bestand auf.
    ///
    /// - Parameters:
    ///   - failedThisSession: Meditationen, deren Erkennung seit dem Start der App
    ///     gescheitert ist. Sie warten auf den naechsten Start — sonst verbrauchte eine
    ///     voruebergehende Stoerung alle Versuche binnen Sekunden.
    ///   - interruptedThisSession: Meditationen, deren Erkennung seit dem Start der App
    ///     abgebrochen wurde, die am laengsten zurueckliegende Unterbrechung zuerst. Sie kommen
    ///     erst wieder dran, wenn sonst nichts offen ist, und dann in dieser Reihenfolge.
    static func next(
        in library: [GuidedMeditation],
        states: [UUID: TranscriptionState],
        failedThisSession: Set<UUID> = [],
        interruptedThisSession: [UUID] = []
    ) -> GuidedMeditation? {
        let open = library.filter { Self.isOpen(states[$0.id]) && !failedThisSession.contains($0.id) }
        let uninterrupted = open.filter { !interruptedThisSession.contains($0.id) }
        if let newest = uninterrupted.max(by: { $0.dateAdded < $1.dateAdded }) {
            return newest
        }
        for id in interruptedThisSession {
            if let waiting = open.first(where: { $0.id == id }) {
                return waiting
            }
        }
        return nil
    }

    // MARK: Private

    private static func isOpen(_ state: TranscriptionState?) -> Bool {
        switch state {
        case .none,
             .open:
            true
        case .done,
             .failed,
             .skipped:
            false
        }
    }
}
