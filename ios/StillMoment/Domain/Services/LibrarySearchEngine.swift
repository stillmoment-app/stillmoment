//
//  LibrarySearchEngine.swift
//  Still Moment
//
//  Domain Service - Pure Search-Engine fuer die Library-Suche
//

import Foundation

/// Pure Such-Funktionen fuer die Volltext-Suche in der Library.
///
/// - Multi-Token-Split (Whitespace), UND-Verknuepfung.
/// - Case- und diakritika-insensitiver Substring-Match.
/// - Ranking nach 4 Buckets:
///   1. Wortanfang im Titel
///   2. Wortanfang im Lehrer
///   3. Substring im Titel
///   4. Substring im Lehrer
/// - Bei mehreren Tokens gewinnt der beste Bucket (best-match-wins).
/// - Tiebreaker: neueres `dateAdded` zuerst.
enum LibrarySearchEngine {
    /// Zerlegt die Eingabe in Tokens (Whitespace-getrennt).
    static func tokens(from query: String) -> [String] {
        query
            .split { $0.isWhitespace }
            .map(String.init)
    }

    /// Liefert alle Vorkommen jedes Tokens im Text als Ranges. Mehrfach-Matches inklusive.
    ///
    /// - Wird zum Highlighten in der UI verwendet.
    /// - Case- und diakritika-insensitiv.
    /// - Ueberlappende Ranges werden zusammengefasst.
    static func highlightRanges(in text: String, query: String) -> [Range<String.Index>] {
        let queryTokens = self.tokens(from: query)
        guard !queryTokens.isEmpty else {
            return []
        }

        var collected: [Range<String.Index>] = []
        for token in queryTokens {
            collected.append(contentsOf: self.ranges(of: token, in: text))
        }
        return self.mergeOverlapping(collected, in: text)
    }

    /// Filtert und sortiert Meditationen nach Relevanz — die Regel der vier Raenge ueber
    /// Titel und Lehrer, gemeinsamer Kern mit Android.
    static func search(meditations: [GuidedMeditation], query: String) -> [GuidedMeditation] {
        self.search(meditations: meditations, query: query, transcripts: .empty).map(\.meditation)
    }

    /// Filtert und sortiert Meditationen nach Relevanz, auch ueber ihren gesprochenen Text.
    ///
    /// Jeder Suchbegriff darf in Titel, Lehrer oder gesprochenem Text stehen. Braucht eine
    /// Meditation den gesprochenen Text, steht sie unter allen Treffern in Titel und Lehrer.
    static func search(
        meditations: [GuidedMeditation],
        query: String,
        transcripts: TranscriptSnapshot
    ) -> [LibrarySearchHit] {
        let queryTokens = self.tokens(from: query)
        guard !queryTokens.isEmpty else {
            return []
        }
        let terms = queryTokens.map { SearchTerm(token: $0, spoken: SpokenSearchTerm($0)) }

        return meditations
            .compactMap { self.rank($0, terms: terms, spokenText: transcripts.spokenTexts[$0.id]) }
            .sorted { lhs, rhs in
                if lhs.bucket != rhs.bucket {
                    return lhs.bucket < rhs.bucket
                }
                return lhs.meditation.dateAdded > rhs.meditation.dateAdded
            }
            .map { ranked in
                LibrarySearchHit(
                    meditation: ranked.meditation,
                    snippet: self.snippet(for: ranked, spokenText: transcripts.spokenTexts[ranked.meditation.id])
                )
            }
    }

    // MARK: - Private

    /// Ein Suchbegriff: fuer Titel und Lehrer wie eingegeben, fuer den gesprochenen Text vorgefaltet.
    private struct SearchTerm {
        let token: String
        let spoken: SpokenSearchTerm
    }

    private struct RankedMeditation {
        let meditation: GuidedMeditation
        let bucket: MatchBucket
        /// Der erste Suchbegriff, der nur im gesprochenen Text steht — um ihn entsteht der Ausschnitt.
        let spokenOnlyTerm: SpokenSearchTerm?
    }

    private static func snippet(for ranked: RankedMeditation, spokenText: SpokenText?) -> String? {
        guard let term = ranked.spokenOnlyTerm, let spokenText else {
            return nil
        }
        return self.snippet(around: term, in: spokenText)
    }

    /// Rang einer Meditation, oder `nil` wenn nicht alle Begriffe zutreffen (UND).
    ///
    /// Treffen alle Begriffe in Titel oder Lehrer, gewinnt der beste Rang (best-match-wins).
    /// Sobald ein Begriff nur im gesprochenen Text steht, zaehlt allein dessen Rang.
    private static func rank(
        _ meditation: GuidedMeditation,
        terms: [SearchTerm],
        spokenText: SpokenText?
    ) -> RankedMeditation? {
        var metadataBuckets: [MatchBucket] = []
        var spokenBuckets: [MatchBucket] = []
        var spokenOnlyTerm: SpokenSearchTerm?
        for term in terms {
            if let bucket = self.bestBucket(for: term.token, in: meditation) {
                metadataBuckets.append(bucket)
            } else if let spokenText, let bucket = self.spokenBucket(for: term.spoken, in: spokenText) {
                spokenBuckets.append(bucket)
                spokenOnlyTerm = spokenOnlyTerm ?? term.spoken
            } else {
                return nil
            }
        }
        guard let bucket = spokenBuckets.min() ?? metadataBuckets.min() else {
            return nil
        }
        return RankedMeditation(meditation: meditation, bucket: bucket, spokenOnlyTerm: spokenOnlyTerm)
    }

    private static func spokenBucket(for term: SpokenSearchTerm, in spokenText: SpokenText) -> MatchBucket? {
        // Erst die guenstige Frage "ueberhaupt?" — die meisten Texte scheiden hier aus.
        guard spokenText.contains(term) else {
            return nil
        }
        return spokenText.containsWord(startingWith: term) ? .wordStartInSpokenText : .substringInSpokenText
    }

    /// Bucket des besten Treffers fuer ein einzelnes Token in Titel und Lehrer.
    private static func bestBucket(for token: String, in meditation: GuidedMeditation) -> MatchBucket? {
        let title = meditation.name
        let teacher = meditation.teacher

        if self.hasWordStartMatch(of: token, in: title) {
            return .wordStartInTitle
        }
        if self.hasWordStartMatch(of: token, in: teacher) {
            return .wordStartInTeacher
        }
        if self.hasSubstring(token, in: title) {
            return .substringInTitle
        }
        if self.hasSubstring(token, in: teacher) {
            return .substringInTeacher
        }
        return nil
    }

    private static func hasSubstring(_ token: String, in text: String) -> Bool {
        text.range(of: token, options: [.caseInsensitive, .diacriticInsensitive]) != nil
    }

    private static func hasWordStartMatch(of token: String, in text: String) -> Bool {
        var searchRange = text.startIndex..<text.endIndex
        while let range = text.range(
            of: token,
            options: [.caseInsensitive, .diacriticInsensitive],
            range: searchRange
        ) {
            if self.isWordStart(at: range.lowerBound, in: text) {
                return true
            }
            searchRange = range.upperBound..<text.endIndex
        }
        return false
    }

    private static func isWordStart(at index: String.Index, in text: String) -> Bool {
        if index == text.startIndex {
            return true
        }
        let previous = text[text.index(before: index)]
        return previous.isWhitespace || previous.isPunctuation || previous.isSymbol
    }

    private static func ranges(of substring: String, in text: String) -> [Range<String.Index>] {
        guard !substring.isEmpty else {
            return []
        }
        var result: [Range<String.Index>] = []
        var searchRange = text.startIndex..<text.endIndex
        while let range = text.range(
            of: substring,
            options: [.caseInsensitive, .diacriticInsensitive],
            range: searchRange
        ) {
            result.append(range)
            // Verhindert Endlosschleife wenn substring leer waere; substring ist hier garantiert nicht-leer.
            searchRange = range.upperBound..<text.endIndex
        }
        return result
    }

    /// Fasst ueberlappende oder beruehrende Ranges zusammen.
    static func mergeOverlapping(
        _ ranges: [Range<String.Index>],
        in text: String
    ) -> [Range<String.Index>] {
        guard !ranges.isEmpty else {
            return []
        }
        let sorted = ranges.sorted { $0.lowerBound < $1.lowerBound }
        var merged: [Range<String.Index>] = [sorted[0]]
        for range in sorted.dropFirst() {
            // swiftlint:disable:next force_unwrapping
            let last = merged.last!
            if range.lowerBound <= last.upperBound {
                let upper = range.upperBound > last.upperBound ? range.upperBound : last.upperBound
                merged[merged.count - 1] = last.lowerBound..<upper
            } else {
                merged.append(range)
            }
        }
        return merged
    }

    private enum MatchBucket: Int, Comparable {
        case wordStartInTitle = 0
        case wordStartInTeacher = 1
        case substringInTitle = 2
        case substringInTeacher = 3
        case wordStartInSpokenText = 4
        case substringInSpokenText = 5

        static func < (lhs: MatchBucket, rhs: MatchBucket) -> Bool {
            lhs.rawValue < rhs.rawValue
        }
    }
}
