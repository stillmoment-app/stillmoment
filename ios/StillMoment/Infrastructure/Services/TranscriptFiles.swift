//
//  TranscriptFiles.swift
//  Still Moment
//
//  Infrastructure - Ablage des gesprochenen Texts (JSON je Meditation, ios-067)
//

import Foundation
import OSLog

/// Die Dateien, in denen der gesprochene Text liegt: eine JSON-Datei je Meditation unter
/// `<baseDirectory>/Transcripts/{id}.json` (in der App: Application Support, also im Backup).
///
/// Reiner Dateizugriff ohne eigenen Zustand — von jedem Thread aus nutzbar.
struct TranscriptFiles {
    // MARK: Lifecycle

    /// - Parameter baseDirectory: Ordner, in dem der Unterordner `Transcripts` liegt.
    init(baseDirectory: URL) {
        self.directory = baseDirectory.appendingPathComponent("Transcripts")
    }

    // MARK: Internal

    /// Alles Gespeicherte. Eine nicht lesbare Datei zaehlt als nicht vorhanden und bleibt liegen.
    func loadAll() -> [UUID: TranscriptRecord] {
        let fileManager = FileManager.default
        guard let files = try? fileManager.contentsOfDirectory(at: self.directory, includingPropertiesForKeys: nil)
        else {
            return [:]
        }
        var records: [UUID: TranscriptRecord] = [:]
        for file in files where file.pathExtension == Self.fileExtension {
            guard let id = UUID(uuidString: file.deletingPathExtension().lastPathComponent) else {
                continue
            }
            do {
                let data = try Data(contentsOf: file)
                records[id] = try JSONDecoder().decode(TranscriptRecord.self, from: data)
            } catch {
                Logger.infrastructure.error(
                    "Failed to load stored transcript",
                    error: error,
                    metadata: ["id": id.uuidString]
                )
            }
        }
        return records
    }

    /// Speichert, was zu einer Meditation festgehalten wird. Ein Schreibfehler wird nur
    /// protokolliert: der Text bleibt in dieser Sitzung durchsuchbar und wird spaeter neu erkannt.
    func store(_ record: TranscriptRecord, id: UUID) {
        do {
            let fileManager = FileManager.default
            if !fileManager.fileExists(atPath: self.directory.path) {
                try fileManager.createDirectory(at: self.directory, withIntermediateDirectories: true)
            }
            let data = try JSONEncoder().encode(record)
            try data.write(to: self.fileURL(for: id), options: .atomic)
        } catch {
            Logger.infrastructure.error(
                "Failed to store transcript",
                error: error,
                metadata: ["id": id.uuidString]
            )
        }
    }

    func delete(id: UUID) {
        let url = self.fileURL(for: id)
        guard FileManager.default.fileExists(atPath: url.path) else {
            return
        }
        do {
            try FileManager.default.removeItem(at: url)
        } catch {
            Logger.infrastructure.error(
                "Failed to delete stored transcript",
                error: error,
                metadata: ["id": id.uuidString]
            )
        }
    }

    // MARK: Private

    private static let fileExtension = "json"

    private let directory: URL

    private func fileURL(for id: UUID) -> URL {
        self.directory.appendingPathComponent("\(id.uuidString).\(Self.fileExtension)")
    }
}
