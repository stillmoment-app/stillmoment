//
//  GuidedMeditationsListViewModel+Import.swift
//  Still Moment
//
//  Application Layer - Adding a file: one at a time, from reading it to its editor
//

import Foundation
import OSLog

extension GuidedMeditationsListViewModel {
    /// Startet einen Import via DocumentPicker.
    ///
    /// Extrahiert Metadaten und uebergibt an `beginImport` — die Persistenz erfolgt
    /// erst beim Save im Edit-Sheet (`handleEditSheetSave`).
    func importMeditation(from url: URL) async {
        self.libraryError = nil
        guard !self.hasOpenImport else {
            Logger.guidedMeditation.info("Picked file ignored — another import is open")
            return
        }
        self.isImportingFile = true
        defer { self.isImportingFile = false }

        Logger.guidedMeditation.info("Importing meditation", metadata: ["file": url.lastPathComponent])

        let didStartAccessing = url.startAccessingSecurityScopedResource()

        do {
            let metadata = try await metadataService.extractMetadata(from: url)
            Logger.guidedMeditation.debug(
                "Extracted metadata",
                metadata: [
                    "artist": metadata.artist ?? "none",
                    "title": metadata.title ?? "none",
                    "duration": metadata.duration
                ]
            )
            self.isImportingFile = false
            self.beginImport(url: url, metadata: metadata, didStartAccessing: didStartAccessing)
        } catch {
            if didStartAccessing {
                url.stopAccessingSecurityScopedResource()
            }
            Logger.guidedMeditation.error("Failed to import meditation", error: error)
            self.libraryError = .importFailed
        }
    }

    /// The text of the message that stands.
    var errorMessage: String? {
        self.libraryError?.errorDescription
    }

    /// "OK" in the message
    func dismissError() {
        self.libraryError = nil
    }

    /// `errorMessage` once the editor has left the screen. Shown earlier, it would interrupt the
    /// way back and the editor would stay (iOS 26).
    var shownErrorMessage: String? {
        self.isEditorOnScreen ? nil : self.errorMessage
    }

    /// Whether an import the library has begun is still open: a file is being read, an editor is
    /// to be seen, or a message stands. Until then the next file waits; every editor counts, and
    /// it counts until it has left the screen: a page opened during its way back is lost.
    var hasOpenImport: Bool {
        self.isImportingFile
            || self.showingEditSheet
            || self.isEditorOnScreen
            || self.pendingImport != nil
            || self.libraryError != nil
    }

    /// Whether the editor of an arriving file can open now. It needs the meditations that are
    /// already there: the teacher is suggested from them (ios-060).
    var canOpenArrivingFile: Bool {
        self.hasLoaded && !self.isMigrating && !self.hasOpenImport
    }

    /// Oeffnet das Edit-Sheet mit einem Draft fuer einen ausstehenden Import.
    ///
    /// Wird sowohl vom DocumentPicker-Pfad (`importMeditation(from:)`) als auch vom
    /// FileOpenHandler-Pfad (Share/Open-in) aufgerufen. Ist noch ein Import offen, bleibt es bei
    /// diesem; die Aufrufer warten `hasOpenImport` ab.
    func beginImport(url: URL, metadata: AudioMetadata, didStartAccessing: Bool) {
        guard !self.hasOpenImport else {
            Logger.guidedMeditation.error("Import rejected — another one is open")
            if didStartAccessing {
                url.stopAccessingSecurityScopedResource()
            }
            return
        }
        let prefill = ImportPrefill.compute(
            metadata: metadata,
            fileName: url.lastPathComponent,
            knownTeachers: Array(Set(self.meditations.map(\.teacher)))
        )
        let draft = GuidedMeditation(
            localFilePath: "",
            fileName: url.lastPathComponent,
            duration: metadata.duration,
            teacher: prefill.teacher ?? "",
            name: prefill.name ?? ""
        )
        self.pendingImport = PendingImport(
            url: url,
            didStartAccessing: didStartAccessing,
            draftId: draft.id
        )
        self.meditationToEdit = draft
        self.showingEditSheet = true
    }
}
