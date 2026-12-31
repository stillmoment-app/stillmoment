//
//  LockScreenCardServiceProtocol.swift
//  Still Moment
//
//  Domain Service - Lock Screen card of the silent meditation (ios-074)
//

import Foundation

/// The card on the Lock Screen during a silent meditation.
///
/// Whether the device can show one, and whether the user allows it, stays behind this protocol:
/// where no card is possible, the calls do nothing. Calls take effect in the order they are made.
@MainActor
protocol LockScreenCardServiceProtocol {
    /// Shows the card, in place of any card that is still there
    func show(_ card: LockScreenCard)

    /// Lets the card say that the meditation is over; it goes away at its `removalDate`
    func markFinished()

    /// Takes every card of the app away at once, also one from an earlier run of the app
    func remove()
}
