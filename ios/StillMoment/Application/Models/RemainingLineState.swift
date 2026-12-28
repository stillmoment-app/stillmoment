//
//  RemainingLineState.swift
//  Still Moment
//
//  Application Layer - Remaining-time line of the player
//

import Foundation

/// State of the remaining-time line of the player (shared-109).
///
/// `remaining` carries the time left until the end of the playable range, also while paused: the
/// button shows the pause. `finished` stands when nothing is left to hear. The view turns both
/// into words.
enum RemainingLineState: Equatable {
    case remaining(RemainingTimeInWords)
    case finished
}
