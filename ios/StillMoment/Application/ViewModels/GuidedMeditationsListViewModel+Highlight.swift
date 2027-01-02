//
//  GuidedMeditationsListViewModel+Highlight.swift
//  Still Moment
//
//  Application Layer - Shows where a newly added meditation went (shared-152)
//

import Foundation

extension GuidedMeditationsListViewModel {
    /// A meditation that was just added. Its name is kept as it was then, so renaming the
    /// meditation is no second arrival.
    struct Arrival: Equatable {
        let id: UUID
        let name: String

        /// What VoiceOver says, the spoken counterpart of the highlight
        var announcement: String {
            String(
                format: NSLocalizedString("accessibility.library.added", comment: "VoiceOver: %@ is the meditation"),
                self.name
            )
        }
    }

    var highlightedMeditationId: UUID? {
        self.arrival?.id
    }

    /// Highlights a meditation for `highlightDuration`. The time runs here and not in the view:
    /// SwiftUI does not promise when a row appears after the editor closes.
    func highlight(_ meditation: GuidedMeditation) {
        self.endHighlight()
        self.arrival = Arrival(id: meditation.id, name: meditation.name)
        self.highlightTask = Task { [weak self, highlightDuration] in
            try? await Task.sleep(nanoseconds: UInt64(highlightDuration * 1_000_000_000))
            guard !Task.isCancelled else {
                return
            }
            self?.arrival = nil
        }
    }

    func endHighlight() {
        self.highlightTask?.cancel()
        self.highlightTask = nil
        self.arrival = nil
    }
}
