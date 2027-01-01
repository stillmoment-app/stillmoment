//
//  GuidedMeditationsListViewModel+Highlight.swift
//  Still Moment
//
//  Application Layer - Shows where a newly added meditation went (shared-152)
//

import Foundation

extension GuidedMeditationsListViewModel {
    var highlightedMeditation: GuidedMeditation? {
        self.meditations.first { $0.id == self.highlightedMeditationId }
    }

    /// Highlights a meditation for `highlightDuration`. The time runs here and not in the view:
    /// SwiftUI does not promise when a row appears after the editor closes.
    func highlight(_ meditation: GuidedMeditation) {
        self.endHighlight()
        self.highlightedMeditationId = meditation.id
        self.highlightTask = Task { [weak self, highlightDuration] in
            try? await Task.sleep(nanoseconds: UInt64(highlightDuration * 1_000_000_000))
            guard !Task.isCancelled else {
                return
            }
            self?.highlightedMeditationId = nil
        }
    }

    func endHighlight() {
        self.highlightTask?.cancel()
        self.highlightTask = nil
        self.highlightedMeditationId = nil
    }
}
