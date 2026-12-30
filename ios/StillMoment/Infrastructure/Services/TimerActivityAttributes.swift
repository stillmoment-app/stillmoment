//
//  TimerActivityAttributes.swift
//  Still Moment
//
//  Infrastructure - What the app hands to the Lock Screen card (ios-074).
//  Member of the app and of the StillMomentTimerActivity extension.
//

import ActivityKit
import Foundation

/// The data of the Lock Screen card. Everything the card needs until the end is fixed at the
/// start: while the phone is locked, the system does not show changes from the app.
@available(iOS 18.0, *)
struct TimerActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        let isFinished: Bool
    }

    let startDate: Date

    /// Where the minutes count down to: already shifted so that they read rounded up
    /// (see `LockScreenCard.countdownEnd`)
    let countdownEnd: Date
}
