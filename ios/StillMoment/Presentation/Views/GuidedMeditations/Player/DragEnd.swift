//
//  DragEnd.swift
//  Still Moment
//
//  Presentation Layer - Tells a lifted finger from a touch the system took away (ios-068).
//

/// How one touch ends, decided from what SwiftUI reports.
///
/// SwiftUI resets a `@GestureState` when a touch ends in either way, and calls `onEnded` only for a
/// lifted finger. Which of the two comes first is not documented. So a reset alone means "over, reason
/// unknown", and only `settle()` some time later calls it an interruption, if no end has arrived.
struct DragEnd: Equatable {
    // MARK: Internal

    mutating func moved() {
        self.phase = .following
    }

    /// - Returns: Whether to report the end; not if the touch already counts as interrupted.
    mutating func lifted() -> Bool {
        defer { self.phase = .resting }
        return self.phase != .interrupted
    }

    /// The gesture state was reset.
    ///
    /// - Returns: Whether the reason is still open and `settle()` has to follow.
    mutating func reset() -> Bool {
        guard self.phase == .following else {
            return false
        }
        self.phase = .open
        return true
    }

    /// - Returns: Whether to report an interruption.
    mutating func settle() -> Bool {
        guard self.phase == .open else {
            return false
        }
        self.phase = .interrupted
        return true
    }

    // MARK: Private

    private enum Phase {
        case resting
        case following
        case open
        case interrupted
    }

    private var phase = Phase.resting
}
