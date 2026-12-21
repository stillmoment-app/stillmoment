//
//  SpokenText.swift
//  Still Moment
//
//  Domain Model - Gesprochener Text und Suchbegriff in der Suchfassung (ios-067)
//

import Foundation

/// Der gesprochene Text einer Meditation: das Original fuer den Ausschnitt und eine
/// einmal vorgefaltete Fassung, in der die Suche laeuft.
///
/// Gefaltet wird beim Erzeugen — also dort, wo der Text geladen wird, abseits des
/// Main-Threads. Die Suche selbst faltet nie.
struct SpokenText: Equatable {
    // MARK: Lifecycle

    init(_ original: String) {
        self.original = original
        self.folded = Array(Self.fold(original).utf8)
        self.foldedMarks = Self.marks(inFolded: self.folded)
        self.originalMarks = Self.marks(inOriginal: original)
    }

    // MARK: Internal

    /// Der erkannte Text, wie er gesprochen wurde.
    let original: String

    /// Suchfassung als UTF-8: klein geschrieben, ohne Diakritika, jedes Wort von genau
    /// einem Leerzeichen angefuehrt (auch das erste). Satzzeichen zaehlen als Leerraum.
    let folded: [UInt8]

    /// Ob der Begriff irgendwo im gesprochenen Text vorkommt, auch mitten im Wort.
    func contains(_ term: SpokenSearchTerm) -> Bool {
        Self.offset(of: term.anywhere, in: self.folded) != nil
    }

    /// Ob ein Wort des gesprochenen Texts mit dem Begriff beginnt.
    func containsWord(startingWith term: SpokenSearchTerm) -> Bool {
        Self.offset(of: term.atWordStart, in: self.folded) != nil
    }

    /// Der Anfang des Worts im Original, in dem der Begriff zum ersten Mal vorkommt.
    ///
    /// Die Stelle kommt aus der Suchfassung: das wievielte Wort dort trifft, dasselbe Wort wird
    /// im Original abgezaehlt — ab der naechsten Wegmarke davor, nicht ab dem Textanfang. Das
    /// Original wird dafuer weder gefaltet noch durchsucht; bei vielen Treffern in langen Texten
    /// bleibt die Suche so fluessig.
    ///
    /// - Returns: `nil`, wenn der Begriff nicht vorkommt oder sich das Wort nicht abzaehlen laesst.
    func startOfWord(containingFirst term: SpokenSearchTerm) -> String.Index? {
        guard
            let offset = Self.offset(of: term.anywhere, in: self.folded),
            let mark = self.foldedMarks.lastIndex(where: { $0 <= offset }),
            mark < self.originalMarks.count
        else {
            return nil
        }
        // Jedes Wort der Suchfassung wird von genau einem Leerzeichen angefuehrt
        let wordsFromMark = self.folded[self.foldedMarks[mark]..<offset].count { $0 == Self.space }
        guard wordsFromMark > 0 else {
            return nil
        }
        return Self.startOfWord(number: wordsFromMark - 1, from: self.originalMarks[mark], in: self.original)
    }

    /// Bringt Text und Suchbegriff in dieselbe Suchfassung.
    ///
    /// Klein geschrieben, ohne Diakritika; alles ausser Buchstaben und Ziffern trennt
    /// Woerter. Jedes Wort bekommt ein Leerzeichen vorangestellt, damit „Wortanfang"
    /// eine einfache Teilzeichenkette ist.
    static func fold(_ text: String) -> String {
        let plain = text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
        var result = String.UnicodeScalarView()
        var needsSeparator = true
        for scalar in plain.unicodeScalars {
            if CharacterSet.alphanumerics.contains(scalar) {
                if needsSeparator {
                    result.append(" ")
                    needsSeparator = false
                }
                result.append(scalar)
            } else {
                needsSeparator = true
            }
        }
        return String(result)
    }

    // MARK: Private

    private static let space = UInt8(ascii: " ")
    /// Abstand der Wegmarken in Woertern: klein genug, dass das Abzaehlen ab einer Marke
    /// nichts kostet, gross genug, dass die Marken neben dem Text nicht ins Gewicht fallen.
    private static let wordsPerMark = 32

    /// Wegmarken fuer den Weg von einer Fundstelle der Suchfassung ins Original: dieselben
    /// Woerter, einmal als Stelle in `folded`, einmal als UTF-8-Stelle in `original`.
    private let foldedMarks: [Int]
    private let originalMarks: [Int]

    /// Bytegenaue Suche. Die Fassung ist vorgefaltet, deshalb genuegt ein schlichter
    /// Vergleich — das haelt die Suche ueber eine grosse Bibliothek fluessig.
    ///
    /// - Returns: Die Stelle des ersten Vorkommens, oder `nil`.
    private static func offset(of needle: [UInt8], in haystack: [UInt8]) -> Int? {
        guard !needle.isEmpty, needle.count <= haystack.count else {
            return nil
        }
        return haystack.withUnsafeBytes { hay in
            needle.withUnsafeBytes { ndl in
                guard let match = memmem(hay.baseAddress, hay.count, ndl.baseAddress, ndl.count),
                      let start = hay.baseAddress
                else {
                    return nil
                }
                return start.distance(to: UnsafeRawPointer(match))
            }
        }
    }

    /// Die Stelle jedes `wordsPerMark`-ten Worts der Suchfassung (das Leerzeichen, das es anfuehrt).
    private static func marks(inFolded folded: [UInt8]) -> [Int] {
        var marks: [Int] = []
        var word = 0
        for (index, byte) in folded.enumerated() where byte == Self.space {
            if word.isMultiple(of: Self.wordsPerMark) {
                marks.append(index)
            }
            word += 1
        }
        return marks
    }

    /// Die Stelle (UTF-8) jedes `wordsPerMark`-ten Worts im Original — Woerter wie in `fold`:
    /// Buchstaben und Ziffern, alles andere trennt.
    private static func marks(inOriginal text: String) -> [Int] {
        var marks: [Int] = []
        var word = 0
        Self.forEachWordStart(in: text, from: 0) { index in
            if word.isMultiple(of: Self.wordsPerMark) {
                marks.append(index)
            }
            word += 1
            return true
        }
        return marks
    }

    /// Der Anfang des Worts mit dieser Nummer (ab 0), gezaehlt ab einem Wortanfang im Original.
    private static func startOfWord(number: Int, from start: Int, in text: String) -> String.Index? {
        var word = 0
        var found: Int?
        Self.forEachWordStart(in: text, from: start) { index in
            if word == number {
                found = index
                return false
            }
            word += 1
            return true
        }
        guard let found else {
            return nil
        }
        let utf8 = text.utf8
        return utf8.index(utf8.startIndex, offsetBy: found).samePosition(in: text)
    }

    /// Geht die Wortanfaenge des Originals ab der UTF-8-Stelle `start` durch, bis `visit`
    /// `false` meldet.
    private static func forEachWordStart(in text: String, from start: Int, _ visit: (Int) -> Bool) {
        text.utf8.withContiguousStorageIfAvailable { bytes in
            var index = start
            var isInsideWord = false
            while index < bytes.count {
                let (isWordCharacter, length) = Self.classify(bytes, at: index)
                if isWordCharacter, !isInsideWord, !visit(index) {
                    return
                }
                isInsideWord = isWordCharacter
                index += length
            }
        }
    }

    /// Ob an dieser Stelle ein Buchstabe oder eine Ziffer steht, und wie viele Bytes das Zeichen hat.
    private static func classify(_ bytes: UnsafeBufferPointer<UInt8>, at index: Int) -> (Bool, Int) {
        let lead = bytes[index]
        if lead < 0x80 {
            let isLetter = (lead | 0x20) >= UInt8(ascii: "a") && (lead | 0x20) <= UInt8(ascii: "z")
            let isDigit = lead >= UInt8(ascii: "0") && lead <= UInt8(ascii: "9")
            return (isLetter || isDigit, 1)
        }
        let length = lead >= 0xF0 ? 4 : (lead >= 0xE0 ? 3 : 2)
        guard index + length <= bytes.count else {
            return (false, 1)
        }
        var value = UInt32(lead) & (0xFF >> UInt32(length + 1))
        for continuation in 1..<length {
            value = (value << 6) | UInt32(bytes[index + continuation] & 0x3F)
        }
        let isWordCharacter = Unicode.Scalar(value).map { CharacterSet.alphanumerics.contains($0) } ?? false
        return (isWordCharacter, length)
    }
}

/// Ein Suchbegriff in der Suchfassung des gesprochenen Texts — einmal je Eingabe gefaltet.
struct SpokenSearchTerm: Equatable {
    // MARK: Lifecycle

    init(_ token: String) {
        let folded = SpokenText.fold(token)
        self.words = folded.split(separator: " ").map(String.init)
        self.atWordStart = Array(folded.utf8)
        self.anywhere = Array(self.atWordStart.dropFirst())
    }

    // MARK: Internal

    /// Der Begriff mit fuehrendem Leerzeichen: trifft nur am Wortanfang.
    let atWordStart: [UInt8]
    /// Der Begriff ohne fuehrendes Leerzeichen: trifft auch mitten im Wort.
    let anywhere: [UInt8]
    /// Die Woerter des Begriffs in der Suchfassung. Mehr als eines, wenn die Eingabe
    /// Satzzeichen enthaelt ("atem-übung", "don't") — sie trennen Woerter wie im Text.
    let words: [String]
}
