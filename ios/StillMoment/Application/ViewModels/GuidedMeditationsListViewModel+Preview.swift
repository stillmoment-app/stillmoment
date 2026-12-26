//
//  GuidedMeditationsListViewModel+Preview.swift
//  Still Moment
//
//  Application Layer - Vorhoeren einer Meditation in der Bibliothek
//

import Foundation
import OSLog

extension GuidedMeditationsListViewModel {
    /// Starts audio preview for a meditation (press-and-hold)
    ///
    /// - Parameter meditation: Meditation to preview
    func startPreview(for meditation: GuidedMeditation) {
        guard let fileURL = meditationService.fileURL(for: meditation) else {
            Logger.guidedMeditation.warning(
                "Cannot preview meditation — file not found",
                metadata: ["id": meditation.id.uuidString]
            )
            return
        }

        do {
            try self.audioService.playMeditationPreview(fileURL: fileURL)
            self.previewingMeditationId = meditation.id
            Logger.guidedMeditation.info(
                "Started meditation preview",
                metadata: ["id": meditation.id.uuidString]
            )
        } catch {
            Logger.guidedMeditation.error("Failed to start meditation preview", error: error)
        }
    }

    /// Stops the currently playing meditation preview
    func stopPreview() {
        guard self.previewingMeditationId != nil else {
            return
        }
        self.audioService.stopMeditationPreview()
        self.previewingMeditationId = nil
    }

    /// Springt die laufende Vorhoer-Wiedergabe an eine neue Position.
    ///
    /// - Parameter time: Zielposition in Sekunden. Wird im Service auf die Audio-Laenge geklemmt.
    func seekPreview(to time: TimeInterval) {
        self.audioService.seekMeditationPreview(to: time)
    }
}
