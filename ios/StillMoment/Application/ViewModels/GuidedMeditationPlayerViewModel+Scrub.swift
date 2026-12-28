//
//  GuidedMeditationPlayerViewModel+Scrub.swift
//  Still Moment
//
//  Application Layer - Waveform window and scrubbing of the player
//

import Foundation
import OSLog

// MARK: - Waveform Window & Scrub (shared-109)

extension GuidedMeditationPlayerViewModel {
    // MARK: Waveform loading (AK-1, AK-8)

    /// Shows the waveform of a meditation that has been opened before, right away.
    ///
    /// Called before the first frame: the waveform then stands together with title and
    /// pause button (ios-071). Without a cached waveform nothing happens here —
    /// `loadWaveform()` generates it and the window shows the baseline until then.
    func showCachedWaveform() {
        guard let cached = self.waveformProvider.cachedWaveform(for: self.meditation) else {
            return
        }
        self.waveform = cached
        self.waveformLoadFailed = false
    }

    /// Loads the waveform for the scrolling window, unless it is already shown.
    ///
    /// Runs independently of `loadAudio()` so a cold cache (first open, on-demand
    /// generation) never blocks playback. On failure the window falls back to a plain
    /// baseline — scrub, times and the progress line stay fully functional.
    func loadWaveform() async {
        guard self.waveform == nil else {
            return
        }
        do {
            let loaded = try await self.waveformProvider.waveform(for: self.meditation)
            self.waveform = loaded
            self.waveformLoadFailed = false
        } catch {
            Logger.audioPlayer.error("Failed to load waveform", error: error)
            self.waveform = nil
            self.waveformLoadFailed = true
        }
    }

    // MARK: Scrub intents (AK-2, AK-3)

    /// Begins a scrub: grabbing the wave pauses playback and anchors the drag at the
    /// current position (clamped into the trim range). Ignored before the meditation audio
    /// begins — there is nothing to scrub yet (shared-143).
    func beginScrub() {
        guard self.canMovePosition else {
            return
        }
        let anchored = self.clampToScrubBounds(self.currentTime)
        self.dragStartTime = anchored
        self.dragPosition = anchored
        self.dragWasPlaying = self.isPlaying
        self.isDragging = true
        if self.isPlaying {
            self.playerService.pause()
            Logger.audioPlayer.debug("Scrub began — paused playback")
        }
    }

    /// Updates the live drag position to an absolute file time, clamped to the trim range.
    func scrub(to time: TimeInterval) {
        self.dragPosition = self.clampToScrubBounds(time)
    }

    /// Ends a scrub: seeks to the live position and resumes playback if it was running
    /// before the grab. Released at the very end, playing completes the meditation.
    func endScrub() {
        guard self.isDragging else {
            return
        }
        // Jump first: once the drag is over, the current position is shown
        self.seek(to: self.dragPosition)
        self.isDragging = false
        self.resumeAfterScrub()
    }

    private func resumeAfterScrub() {
        if self.dragWasPlaying {
            do {
                try self.playerService.play()
                Logger.audioPlayer.debug("Scrub ended — resumed playback")
            } catch {
                Logger.audioPlayer.error("Failed to resume after scrub", error: error)
                self.errorMessage = NSLocalizedString("error.playbackFailed", comment: "Playback error")
            }
        }
        self.dragWasPlaying = false
    }

    /// Drags the position to a fraction (0…1) of the playable range — the pearl of the progress
    /// line. Starts the scrub if none is running; the seek follows with `endScrub()`.
    func scrub(toFraction fraction: Double) {
        if !self.isDragging {
            self.beginScrub()
        }
        self.scrub(to: self.time(atFraction: fraction))
    }

    /// The drag was interrupted: back to the position before the grab, without a seek.
    func cancelScrub() {
        guard self.isDragging else {
            return
        }
        self.isDragging = false
        self.resumeAfterScrub()
    }

    /// Seeks to a fraction (0…1) of the trimmed track — a tap on the progress line.
    ///
    /// Position `p` maps to `effectiveStart + p · effectiveDuration`, so a tap always lands
    /// inside the playable range regardless of trim (AK-5).
    func seek(toFraction fraction: Double) {
        self.seek(to: self.time(atFraction: fraction))
    }

    private func time(atFraction fraction: Double) -> TimeInterval {
        guard fraction < 1 else {
            // Exactly the end; start + length can miss it by a rounding error
            return self.meditation.effectiveEnd
        }
        let clamped = max(fraction, 0)
        return self.meditation.effectiveStart + clamped * self.meditation.effectiveDuration
    }

    /// Clamps an absolute file time into the playable (trimmed) range.
    private func clampToScrubBounds(_ time: TimeInterval) -> TimeInterval {
        min(max(time, self.scrubBounds.lowerBound), self.scrubBounds.upperBound)
    }
}
