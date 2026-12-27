//
//  GuidedMeditationPlayerViewModel+TimeDisplay.swift
//  Still Moment
//
//  Application Layer - Times, progress and window geometry shown by the player
//

import Foundation

extension GuidedMeditationPlayerViewModel {
    // MARK: - Times and Progress

    /// Formatted current time string (MM:SS or HH:MM:SS)
    var formattedCurrentTime: String {
        self.formatTime(self.currentTime)
    }

    /// Progress within the effective (trimmed) range as a value between 0 and 1
    var progress: Double {
        self.playedShare(at: self.currentTime)
    }

    /// Played share shown by the progress line (0…1). Follows the live drag while scrubbing
    /// the waveform, like `displayTime`.
    var displayProgress: Double {
        self.playedShare(at: self.displayTime)
    }

    // MARK: Window geometry inputs

    /// Playable range (absolute file time) the scrub is clamped to: the trimmed range,
    /// or the whole file when no trim is set.
    var scrubBounds: ClosedRange<TimeInterval> {
        let lower = self.meditation.effectiveStart
        let upper = max(self.meditation.effectiveEnd, lower)
        return lower...upper
    }

    /// The absolute time the window is centered on: the live drag position while scrubbing,
    /// otherwise the real audio position (source of truth for clean background recovery).
    var displayTime: TimeInterval {
        self.isDragging ? self.dragPosition : self.currentTime
    }

    /// Current position relative to the trim start (`mm:ss`). Follows the live drag while
    /// scrubbing and the audio position otherwise — used for the live readout and the
    /// scrub slider's accessibility value.
    var formattedPosition: String {
        let relative = max(self.displayTime - self.meditation.effectiveStart, 0)
        return self.formatTime(relative)
    }

    /// Total playable length (trimmed), shown as `position / total` while dragging (`mm:ss`).
    var formattedEffectiveDuration: String {
        self.formatTime(self.meditation.effectiveDuration)
    }

    /// State of the remaining-time line, playing or paused. While dragging the view shows the live
    /// position instead.
    var remainingLineState: RemainingLineState {
        guard !self.isCompleted, let remaining = RemainingTimeInWords(remaining: self.remainingTime) else {
            return .finished
        }
        return .remaining(remaining)
    }

    /// Share of the playable range that lies before `time`, clamped to 0…1
    private func playedShare(at time: TimeInterval) -> Double {
        let effectiveDuration = self.meditation.effectiveDuration
        guard effectiveDuration > 0 else {
            return 0
        }
        let elapsed = time - self.meditation.effectiveStart
        return min(max(elapsed / effectiveDuration, 0), 1)
    }

    /// Seconds left until the end of the playable range
    private var remainingTime: TimeInterval {
        max(self.meditation.effectiveEnd - self.currentTime, 0)
    }

    /// Formats a time as `M:SS` or `H:MM:SS`
    func formatTime(_ time: TimeInterval) -> String {
        let hours = Int(time) / 3600
        let minutes = (Int(time) % 3600) / 60
        let seconds = Int(time) % 60

        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%d:%02d", minutes, seconds)
        }
    }
}
