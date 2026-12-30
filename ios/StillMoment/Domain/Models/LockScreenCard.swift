//
//  LockScreenCard.swift
//  Still Moment
//
//  Domain Model - Lock Screen card of the silent meditation (ios-074)
//

import Foundation

/// The times the card on the Lock Screen follows during a silent meditation.
///
/// All of them are known at the start, because the timer has no pause. The card shows the
/// planned course; it does not prove that the app is still working.
struct LockScreenCard: Equatable {
    // MARK: Lifecycle

    /// - Parameters:
    ///   - startDate: When the user started the meditation
    ///   - sessionSeconds: Preparation and meditation together
    init(startDate: Date, sessionSeconds: Int) {
        self.startDate = startDate
        self.sessionEnd = startDate.addingTimeInterval(TimeInterval(sessionSeconds))
        self.countdownEnd = self.sessionEnd.addingTimeInterval(Self.roundingShift)
        self.removalDate = self.sessionEnd.addingTimeInterval(Self.finishedDuration)
    }

    // MARK: Internal

    let startDate: Date

    /// When the meditation is over and the card says so
    let sessionEnd: Date

    /// Where the minutes count down to. The system rounds down to whole minutes; one minute
    /// more makes the display round up and keeps it from reading "0" during the meditation.
    let countdownEnd: Date

    /// When the finished card goes away if the user has not opened the app before
    let removalDate: Date

    // MARK: Private

    private static let roundingShift: TimeInterval = 60
    private static let finishedDuration: TimeInterval = 30 * 60
}
