//
//  RemainingTimeInWords.swift
//  Still Moment
//
//  Domain - Remaining time of a guided meditation as one calm number (ios-068)
//

import Foundation

/// The remaining time as whole minutes or, in the last minute, whole seconds.
///
/// Rounds down, so "1 minute" stands for a full minute instead of a single moment.
/// Never reports zero: as long as something is left to hear, one second is left; at the end there
/// is no value.
enum RemainingTimeInWords: Equatable {
    case minutes(Int)
    case seconds(Int)

    /// - Parameter remaining: Remaining time in seconds. Values below one second count as one.
    /// - Returns: `nil` when nothing is left to hear.
    init?(remaining: TimeInterval) {
        guard remaining >= Self.shortestAudible else {
            return nil
        }
        let wholeSeconds = max(Int(remaining), 1)
        if wholeSeconds >= Self.secondsPerMinute {
            self = .minutes(wholeSeconds / Self.secondsPerMinute)
        } else {
            self = .seconds(wholeSeconds)
        }
    }

    private static let secondsPerMinute = 60

    /// Shorter remainders are rounding of the position, not sound
    private static let shortestAudible: TimeInterval = 0.01
}
