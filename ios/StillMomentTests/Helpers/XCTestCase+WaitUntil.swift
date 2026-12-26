//
//  XCTestCase+WaitUntil.swift
//  Still Moment
//
//  Test helper: wait for a condition, driven by events instead of polling or sleeping.
//

import Combine
import XCTest

extension XCTestCase {
    /// Waits until `condition` holds. It is checked right away and again whenever `events`
    /// fires — the test feeds `events` from everything that can change the condition.
    @MainActor
    func waitUntil(
        _ description: String,
        on events: some Publisher<Void, Never>,
        timeout: TimeInterval = 5,
        file: StaticString = #filePath,
        line: UInt = #line,
        _ condition: @escaping @MainActor () -> Bool
    ) async {
        guard !condition() else {
            return
        }
        let reached = XCTestExpectation(description: description)
        var isReached = false
        let subscription = events.sink {
            guard !isReached, condition() else {
                return
            }
            isReached = true
            reached.fulfill()
        }
        let result = await XCTWaiter.fulfillment(of: [reached], timeout: timeout)
        subscription.cancel()
        if result != .completed {
            XCTFail("Timed out waiting for: \(description)", file: file, line: line)
        }
    }
}
