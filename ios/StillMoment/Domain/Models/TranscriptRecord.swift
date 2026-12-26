//
//  TranscriptRecord.swift
//  Still Moment
//
//  Domain Model - Was je Meditation zum gesprochenen Text gespeichert ist (ios-067)
//

import Foundation

/// Was die App je Meditation zum gesprochenen Text festhaelt: entweder den erkannten Text
/// oder, solange die Erkennung nur gescheitert ist, die Zahl der Fehlversuche.
///
/// Gespeichert als kleine JSON-Datei mit `formatVersion` und genau einem der Felder
/// `transcript` oder `failedAttempts`.
struct TranscriptRecord: Equatable {
    // MARK: Lifecycle

    init(_ content: Content, formatVersion: Int = TranscriptRecord.currentFormatVersion) {
        self.content = content
        self.formatVersion = formatVersion
    }

    // MARK: Internal

    enum Content: Equatable {
        /// Der erkannte Text.
        case transcript(MeditationTranscript)
        /// Bisher nur gescheitert, so oft.
        case failedAttempts(Int)
    }

    /// Steigt, sobald frueher erkannte Texte neu erkannt werden sollen.
    static let currentFormatVersion = 1

    let formatVersion: Int
    let content: Content

    /// Der erkannte Text — `nil`, solange die Erkennung nur gescheitert ist.
    var transcript: MeditationTranscript? {
        switch self.content {
        case let .transcript(transcript): transcript
        case .failedAttempts: nil
        }
    }
}

extension TranscriptRecord: Codable {
    // MARK: Lifecycle

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.formatVersion = try container.decode(Int.self, forKey: .formatVersion)
        let transcript = try container.decodeIfPresent(MeditationTranscript.self, forKey: .transcript)
        let failedAttempts = try container.decodeIfPresent(Int.self, forKey: .failedAttempts)
        switch (transcript, failedAttempts) {
        case let (transcript?, nil):
            self.content = .transcript(transcript)
        case let (nil, failedAttempts?):
            self.content = .failedAttempts(failedAttempts)
        default:
            throw DecodingError.dataCorrupted(DecodingError.Context(
                codingPath: container.codingPath,
                debugDescription: "Expected exactly one of transcript and failedAttempts"
            ))
        }
    }

    // MARK: Internal

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.formatVersion, forKey: .formatVersion)
        switch self.content {
        case let .transcript(transcript):
            try container.encode(transcript, forKey: .transcript)
        case let .failedAttempts(failedAttempts):
            try container.encode(failedAttempts, forKey: .failedAttempts)
        }
    }

    // MARK: Private

    private enum CodingKeys: String, CodingKey {
        case formatVersion
        case transcript
        case failedAttempts
    }
}
