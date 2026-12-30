//
//  LiveActivityLockScreenCardService.swift
//  Still Moment
//
//  Infrastructure - Lock Screen card as a Live Activity (ios-074)
//

import ActivityKit
import Foundation
import OSLog

/// Shows the Lock Screen card as a Live Activity of the StillMomentTimerActivity extension.
///
/// The card gets everything it needs when it is shown; from then on the system counts the
/// minutes and switches to "finished" at the stale date. Ending a card is asynchronous, starting
/// one is not — so all calls run one after the other, in the order they were made.
@available(iOS 18.0, *)
final class LiveActivityLockScreenCardService: LockScreenCardServiceProtocol {
    // MARK: Internal

    func show(_ card: LockScreenCard) {
        self.enqueue {
            await Self.removeAll()
            self.shownCard = Self.request(card) ? card : nil
        }
    }

    func markFinished() {
        self.enqueue {
            guard let card = self.shownCard else {
                return
            }
            self.shownCard = nil
            let content = ActivityContent(state: State(isFinished: true), staleDate: nil)
            for activity in Activity<TimerActivityAttributes>.activities {
                await activity.end(content, dismissalPolicy: .after(card.removalDate))
            }
            Logger.timer.info("Lock Screen card marked as finished")
        }
    }

    func remove() {
        self.enqueue {
            self.shownCard = nil
            await Self.removeAll()
        }
    }

    // MARK: Private

    private typealias State = TimerActivityAttributes.ContentState

    /// The card of the current meditation, until it is finished or removed
    private var shownCard: LockScreenCard?

    /// The last call; the next one waits for it
    private var lastCall: Task<Void, Never>?

    /// The service lives as long as the app and every call is short, so the task may hold it.
    private func enqueue(_ call: @escaping @MainActor () async -> Void) {
        let previous = self.lastCall
        self.lastCall = Task { @MainActor in
            await previous?.value
            await call()
        }
    }

    /// - Returns: Whether the system shows the card
    private static func request(_ card: LockScreenCard) -> Bool {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            Logger.timer.info("No Lock Screen card: Live Activities are switched off")
            return false
        }
        do {
            _ = try Activity.request(
                attributes: TimerActivityAttributes(startDate: card.startDate, countdownEnd: card.countdownEnd),
                content: ActivityContent(state: State(isFinished: false), staleDate: card.sessionEnd),
                pushType: nil
            )
            Logger.timer.info("Lock Screen card shown")
            return true
        } catch {
            Logger.timer.error("Failed to show the Lock Screen card", error: error)
            return false
        }
    }

    /// Asks the system instead of remembering a card, so it also finds cards from earlier runs.
    private static func removeAll() async {
        for activity in Activity<TimerActivityAttributes>.activities {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }
}
