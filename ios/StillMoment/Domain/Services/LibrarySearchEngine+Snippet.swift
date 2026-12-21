//
//  LibrarySearchEngine+Snippet.swift
//  Still Moment
//
//  Domain Service - Ausschnitt aus dem gesprochenen Text fuer einen Suchtreffer (ios-067)
//

import Foundation

extension LibrarySearchEngine {
    /// Woerter vor dem Wort mit der Fundstelle.
    static let snippetWordsBefore = 4
    /// Woerter nach dem Wort mit der Fundstelle — mehr als davor, weil die Zeile hinten abschneidet.
    static let snippetWordsAfter = 8

    /// Wenige Woerter um die erste Fundstelle des Begriffs im gesprochenen Text.
    ///
    /// Gesucht wird nach derselben Regel wie in der Suchfassung (`SpokenText.fold`): Satzzeichen
    /// trennen Woerter, im Begriff wie im Text. So hat jeder Treffer im gesprochenen Text einen
    /// Ausschnitt, auch wenn die Eingabe anders geschrieben ist als das Gesprochene.
    ///
    /// - Das Wort mit der Fundstelle, `snippetWordsBefore` Woerter davor, `snippetWordsAfter` danach.
    /// - Leerraum und Zeilenumbrueche werden zu einzelnen Leerzeichen.
    /// - „…" steht dort, wo Text weggelassen wurde.
    /// - `nil`, wenn der Begriff im Original nicht zu finden ist.
    static func snippet(around term: SpokenSearchTerm, in spoken: SpokenText) -> String? {
        guard let match = self.firstOccurrence(of: term, in: spoken) else {
            return nil
        }
        let spokenText = spoken.original
        let start = self.wordStart(wordsBack: self.snippetWordsBefore, from: match.lowerBound, in: spokenText)
        let end = self.wordEnd(wordsAhead: self.snippetWordsAfter, from: match.lowerBound, in: spokenText)

        var snippet = spokenText[start..<end]
            .split(whereSeparator: \.isWhitespace)
            .joined(separator: " ")
        if spokenText[..<start].contains(where: { !$0.isWhitespace }) {
            snippet = "… " + snippet
        }
        if spokenText[end...].contains(where: { !$0.isWhitespace }) {
            snippet += " …"
        }
        return snippet
    }

    /// Die Stellen eines Ausschnitts, die zu den Suchbegriffen gehoeren — zum Hervorheben.
    ///
    /// Folgt derselben Regel wie die Suche im gesprochenen Text: „felsen," hebt „Felsen" hervor,
    /// „don't" auch „don’t". Mehrere Vorkommen inklusive, ueberlappende Stellen zusammengefasst.
    static func snippetHighlightRanges(in snippet: String, query: String) -> [Range<String.Index>] {
        var collected: [Range<String.Index>] = []
        for token in self.tokens(from: query) {
            let words = SpokenSearchTerm(token).words
            var position = snippet.startIndex
            while let range = self.range(ofPhrase: words, in: snippet, from: position) {
                collected.append(range)
                position = range.upperBound
            }
        }
        return self.mergeOverlapping(collected, in: snippet)
    }

    // MARK: - Private

    private static let foldingOptions: String.CompareOptions = [.caseInsensitive, .diacriticInsensitive]

    /// Die erste Stelle, an der der Begriff im Original steht.
    ///
    /// Die Suchfassung nennt das Wort, bei dem die Suche beginnt (`SpokenText.startOfWord`);
    /// nur wenn das nicht aufgeht, wird das ganze Original durchsucht. Folgen die Woerter des
    /// Begriffs nirgends aufeinander, zaehlt die erste Stelle seines ersten Worts.
    private static func firstOccurrence(of term: SpokenSearchTerm, in spoken: SpokenText) -> Range<String.Index>? {
        let text = spoken.original
        if let wordStart = spoken.startOfWord(containingFirst: term),
           let phrase = self.range(ofPhrase: term.words, in: text, from: wordStart) {
            return phrase
        }
        if let phrase = self.range(ofPhrase: term.words, in: text, from: text.startIndex) {
            return phrase
        }
        guard let firstWord = term.words.first else {
            return nil
        }
        return text.range(of: firstWord, options: self.foldingOptions)
    }

    /// Die naechste Stelle, an der die Woerter aufeinander folgen, getrennt nur durch Zeichen,
    /// die weder Buchstabe noch Ziffer sind — das Gegenstueck zur Suche in der Suchfassung,
    /// ohne den Text zu falten.
    private static func range(
        ofPhrase words: [String],
        in text: String,
        from start: String.Index
    ) -> Range<String.Index>? {
        guard let firstWord = words.first else {
            return nil
        }
        var searchRange = start..<text.endIndex
        while let match = text.range(of: firstWord, options: self.foldingOptions, range: searchRange),
              !match.isEmpty {
            if let end = self.end(ofWords: words.dropFirst(), after: match.upperBound, in: text) {
                return match.lowerBound..<end
            }
            searchRange = match.upperBound..<text.endIndex
        }
        return nil
    }

    /// Wo die uebrigen Woerter enden, wenn sie ab `index` der Reihe nach folgen — sonst `nil`.
    private static func end(
        ofWords words: ArraySlice<String>,
        after index: String.Index,
        in text: String
    ) -> String.Index? {
        var position = index
        for word in words {
            let wordStart = self.skipForward(from: position, in: text) { !Self.isPartOfWord($0) }
            guard
                wordStart > position,
                let match = text.range(
                    of: word,
                    options: self.foldingOptions.union(.anchored),
                    range: wordStart..<text.endIndex
                )
            else {
                return nil
            }
            position = match.upperBound
        }
        return position
    }

    /// Buchstaben und Ziffern bilden Woerter, alles andere trennt sie (wie `SpokenText.fold`).
    private static func isPartOfWord(_ character: Character) -> Bool {
        character.unicodeScalars.contains { CharacterSet.alphanumerics.contains($0) }
    }

    /// Anfang des Worts, das `count` Woerter vor dem Wort an `index` liegt (oder Textanfang).
    private static func wordStart(wordsBack count: Int, from index: String.Index, in text: String) -> String.Index {
        var position = self.skipBackward(from: index, in: text) { !$0.isWhitespace }
        for _ in 0..<count {
            let gap = self.skipBackward(from: position, in: text) { $0.isWhitespace }
            guard gap > text.startIndex else {
                break
            }
            position = self.skipBackward(from: gap, in: text) { !$0.isWhitespace }
        }
        return position
    }

    /// Ende des Worts, das `count` Woerter nach dem Wort an `index` liegt (oder Textende).
    private static func wordEnd(wordsAhead count: Int, from index: String.Index, in text: String) -> String.Index {
        var position = self.skipForward(from: index, in: text) { !$0.isWhitespace }
        for _ in 0..<count {
            let gap = self.skipForward(from: position, in: text) { $0.isWhitespace }
            guard gap < text.endIndex else {
                break
            }
            position = self.skipForward(from: gap, in: text) { !$0.isWhitespace }
        }
        return position
    }

    private static func skipBackward(
        from index: String.Index,
        in text: String,
        while matches: (Character) -> Bool
    ) -> String.Index {
        var position = index
        while position > text.startIndex {
            let previous = text.index(before: position)
            guard matches(text[previous]) else {
                break
            }
            position = previous
        }
        return position
    }

    private static func skipForward(
        from index: String.Index,
        in text: String,
        while matches: (Character) -> Bool
    ) -> String.Index {
        var position = index
        while position < text.endIndex, matches(text[position]) {
            position = text.index(after: position)
        }
        return position
    }
}
