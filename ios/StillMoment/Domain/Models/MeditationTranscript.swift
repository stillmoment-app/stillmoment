//
//  MeditationTranscript.swift
//  Still Moment
//
//  Domain Model - Der erkannte gesprochene Text einer Meditation (ios-067)
//

import Foundation

/// Die Sprachen, in denen gesprochener Text erkannt wird.
enum TranscriptLanguage: String, Codable, CaseIterable, Equatable {
    case german = "de"
    case english = "en"

    // MARK: Lifecycle

    /// Die Sprache, in der die App gerade laeuft: Deutsch bei deutscher Oberflaeche, sonst Englisch.
    ///
    /// - Parameter appLocalization: Sprachcode der aktiven Lokalisierung (`"de"`, `"en"`, …).
    init(appLocalization: String?) {
        self = appLocalization?.lowercased().hasPrefix(Self.german.rawValue) == true ? .german : .english
    }

    // MARK: Internal

    /// Beide Sprachen, die Sprache der App zuerst — in dieser Reihenfolge wird angetestet.
    static func candidates(appLanguageFirst appLanguage: TranscriptLanguage) -> [TranscriptLanguage] {
        [appLanguage] + allCases.filter { $0 != appLanguage }
    }
}

/// Wie sicher eine Sprache beim Antesten erkannt wurde (0 = gar nicht, 1 = voellig sicher).
struct TranscriptProbe: Codable, Equatable {
    let language: TranscriptLanguage
    let confidence: Double
}

/// Ein Abschnitt des gesprochenen Texts mit seiner Startzeit in der Audiodatei.
struct TranscriptSegment: Codable, Equatable {
    /// Sekunden ab Beginn der Datei.
    let start: TimeInterval
    let text: String
}

/// Der erkannte gesprochene Text einer Meditation: immer vollstaendig, mit gewaehlter
/// Sprache, der Sicherheit je angetesteter Sprache und den Abschnitten.
///
/// Eine Aufnahme ohne Sprache hat einen Text ohne Abschnitte. Was gespeichert wird, wenn die
/// Erkennung bisher nur gescheitert ist, steht in `TranscriptRecord`.
struct MeditationTranscript: Codable, Equatable {
    /// Die gewaehlte Sprache.
    let language: TranscriptLanguage
    /// Sicherheit je angetesteter Sprache, die Sprache der App zuerst.
    let probes: [TranscriptProbe]
    let segments: [TranscriptSegment]

    /// Der ganze gesprochene Text am Stueck.
    var text: String {
        self.segments
            .map { $0.text.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
}
