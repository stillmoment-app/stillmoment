//
//  MockLockScreenCardService.swift
//  Still Moment
//

@testable import StillMoment

/// Records what the app asks of the Lock Screen card, in order. Shows nothing, like the real
/// service when the user has switched Live Activities off.
final class MockLockScreenCardService: LockScreenCardServiceProtocol {
    enum Call: Equatable {
        case show(LockScreenCard)
        case markFinished
        case remove
    }

    private(set) var calls: [Call] = []

    func show(_ card: LockScreenCard) {
        self.calls.append(.show(card))
    }

    func markFinished() {
        self.calls.append(.markFinished)
    }

    func remove() {
        self.calls.append(.remove)
    }
}
