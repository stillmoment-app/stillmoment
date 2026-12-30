//
//  TimerEffect.swift
//  Still Moment
//
//  Domain Model - Timer Effects (Side Effects)
//

import Foundation

/// Effects that the timer reducer can produce
///
/// Includes both side effects (audio, persistence) and state transitions.
/// The ViewModel's effect handler executes them sequentially, keeping the reducer pure.
enum TimerEffect: Equatable {
    // MARK: - Audio Session Effects

    /// Activate the timer session (audio session + always-on keep-alive)
    case activateTimerSession

    /// Deactivate the timer session (stop keep-alive + release audio session)
    case deactivateTimerSession

    /// Start background audio with the given sound ID and volume
    case startBackgroundAudio(soundId: String, volume: Float)

    /// Stop background audio playback (with fade out)
    case stopBackgroundAudio

    // MARK: - Sound Effects

    /// Play the start gong (meditation begins)
    case playStartGong

    /// Play an interval gong with the specified sound and volume
    case playIntervalGong(soundId: String, volume: Float)

    /// Play the completion sound (meditation ends)
    case playCompletionSound

    // MARK: - Timer Service Effects

    /// Start the timer with given duration
    case startTimer(durationMinutes: Int)

    /// Reset the timer
    case resetTimer

    /// Transition timer to running state (startGong → running)
    case beginRunningPhase

    // MARK: - Lock Screen Card Effects

    /// Show the Lock Screen card for a session of this length, preparation included
    case showLockScreenCard(sessionSeconds: Int)

    /// Let the Lock Screen card say that the meditation is over
    case finishLockScreenCard

    /// Take the Lock Screen card away
    case removeLockScreenCard

    // MARK: - State Transition Effects

    /// Transition timer to completed state (endGong → completed)
    case transitionToCompleted

    /// Clear the timer, returning to idle (timer = nil)
    case clearTimer
}
