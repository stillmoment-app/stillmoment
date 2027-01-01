//
//  MeditationPlayButton.swift
//  Still Moment
//
//  Presentation Layer - Play button of a meditation in the library and among the search results
//

import SwiftUI

/// Tap opens the meditation, press and hold plays a preview; while that runs, a tap stops it.
/// VoiceOver offers the preview as an action of its own.
struct MeditationPlayButton: View {
    // MARK: Internal

    let isPreviewing: Bool
    let onOpen: () -> Void
    let onStartPreview: () -> Void
    let onStopPreview: () -> Void

    var body: some View {
        PlayButtonCircle(isPlaying: self.isPreviewing)
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
            .onTapGesture(perform: self.activate)
            .onLongPressGesture(minimumDuration: 0.5) {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                self.onStartPreview()
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(self.isPreviewing ? "accessibility.library.stop" : "accessibility.library.play")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { self.activate() }
            .accessibilityAction(named: Text("accessibility.library.preview")) {
                self.onStartPreview()
            }
    }

    // MARK: Private

    private func activate() {
        if self.isPreviewing {
            self.onStopPreview()
        } else {
            self.onOpen()
        }
    }
}
