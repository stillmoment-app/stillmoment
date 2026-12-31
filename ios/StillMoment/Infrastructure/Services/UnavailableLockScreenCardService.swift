//
//  UnavailableLockScreenCardService.swift
//  Still Moment
//
//  Infrastructure - Lock Screen card where the system offers none (ios-074)
//

import Foundation

/// Below iOS 18 there is no card; the meditation runs without it.
final class UnavailableLockScreenCardService: LockScreenCardServiceProtocol {
    func show(_: LockScreenCard) {}

    func markFinished() {}

    func remove() {}
}
