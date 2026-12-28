//
//  PlaybackStart.swift
//  Still Moment
//
//  Domain Model - Where the pre-roll and the loading of the audio meet
//

import Foundation

/// Why the audio of a guided meditation could not be loaded.
enum AudioLoadFailure: Equatable {
    /// The file of the meditation is gone.
    case fileMissing
    /// The file is there but cannot be played.
    case unreadable
}

/// Decides when the audio of a guided meditation begins (ios-071).
///
/// When the player opens, two things run side by side: the pre-roll (preparation, start gong,
/// breath pause) and the loading of the audio file. The audio begins once both are done —
/// whichever comes first. It begins at most once per request, never without one, never after
/// loading failed and never after the player was closed.
///
/// Immutable: `reduce` returns the next value and what has to be done now.
struct PlaybackStart: Equatable {
    /// How far the audio file is.
    enum Audio: Equatable {
        /// Not loaded yet. `isRequested`: it should already play — the start waits for it.
        case pending(isRequested: Bool)
        /// Loaded and set up; it can begin.
        case ready
        case failed(AudioLoadFailure)
        /// The player was closed. Nothing has an effect anymore.
        case closed
    }

    enum Event: Equatable {
        /// Loading begins (again); an earlier outcome no longer counts.
        case loadingStarted
        /// The audio file is loaded and everything shown with it (cover, end gong) is set up.
        case audioReady
        case loadFailed(AudioLoadFailure)
        /// The audio should begin now: the pre-roll is over, or there is none.
        case audioRequested
        /// An interruption aborted the pre-roll; it will ask again when it has run anew.
        case requestWithdrawn
        case closed
    }

    enum Effect: Equatable {
        case beginPlayback
        case reportLoadFailure(AudioLoadFailure)
    }

    struct Transition: Equatable {
        let next: PlaybackStart
        let effect: Effect?
    }

    let audio: Audio

    init() {
        self.init(audio: .pending(isRequested: false))
    }

    private init(audio: Audio) {
        self.audio = audio
    }

    /// True while the audio was requested but is not loaded yet.
    var isAwaitingAudio: Bool {
        self.audio == .pending(isRequested: true)
    }

    var isClosed: Bool {
        self.audio == .closed
    }

    /// Why loading failed; nil if it did not (or has started again).
    var loadFailure: AudioLoadFailure? {
        if case let .failed(failure) = self.audio {
            return failure
        }
        return nil
    }

    func reduce(_ event: Event) -> Transition {
        switch (self.audio, event) {
        case (.closed, _):
            self.staying()
        case (_, .closed):
            self.moving(to: .closed)
        case (_, .loadingStarted):
            // A request that already waits keeps waiting for the new load
            self.moving(to: .pending(isRequested: self.isAwaitingAudio))
        case (_, .audioReady):
            self.moving(to: .ready, effect: self.isAwaitingAudio ? .beginPlayback : nil)
        case let (_, .loadFailed(failure)):
            self.moving(to: .failed(failure), effect: .reportLoadFailure(failure))
        case (.pending, .audioRequested):
            self.moving(to: .pending(isRequested: true))
        case (.ready, .audioRequested):
            self.staying(effect: .beginPlayback)
        case let (.failed(failure), .audioRequested):
            self.staying(effect: .reportLoadFailure(failure))
        case (.pending, .requestWithdrawn):
            self.moving(to: .pending(isRequested: false))
        case (.ready, .requestWithdrawn),
             (.failed, .requestWithdrawn):
            self.staying()
        }
    }

    private func staying(effect: Effect? = nil) -> Transition {
        Transition(next: self, effect: effect)
    }

    private func moving(to audio: Audio, effect: Effect? = nil) -> Transition {
        Transition(next: PlaybackStart(audio: audio), effect: effect)
    }
}
