//
//  SystemDeviceConditionsProviderTests.swift
//  Still Moment
//
//  ios-067: Was die App ueber den Zustand des Geraets meldet. Stromsparmodus und Waerme
//  lassen sich nur am Geraet pruefen.
//

import Combine
import UIKit
import XCTest
@testable import StillMoment

@MainActor
final class SystemDeviceConditionsProviderTests: XCTestCase {
    // MARK: Internal

    override func setUp() {
        super.setUp()
        self.coordinator = MockAudioSessionCoordinator()
        self.notificationCenter = NotificationCenter()
        self.startProvider(launchState: .active)
    }

    override func tearDown() {
        self.subscription = nil
        self.sut = nil
        self.coordinator = nil
        self.notificationCenter = nil
        super.tearDown()
    }

    func testTheCurrentConditionsAreReportedRightAway() {
        // Then — a subscriber does not have to wait for the first change
        XCTAssertEqual(self.reported.count, 1)
        XCTAssertEqual(self.reported.last?.isAudioSessionActive, false)
    }

    func testARunningTimerMeditationOrPreviewIsReported() async throws {
        // When — a timer takes the audio session
        _ = try self.coordinator.requestAudioSession(for: .timer)

        // Then
        await self.waitUntil("audio session reported") { self.reported.last?.isAudioSessionActive == true }

        // When — it gives the session back
        self.coordinator.activeSource.send(nil)

        // Then
        await self.waitUntil("audio session released") { self.reported.last?.isAudioSessionActive == false }
    }

    func testGoingToTheBackgroundAndReturningIsReported() async {
        // When — the user switches to another app or locks the screen
        self.notificationCenter.post(name: UIApplication.willResignActiveNotification, object: nil)
        self.notificationCenter.post(name: UIApplication.didEnterBackgroundNotification, object: nil)

        // Then
        await self.waitUntil("background reported") { self.reported.last?.isAppInForeground == false }

        // When — the user comes back
        self.notificationCenter.post(name: UIApplication.willEnterForegroundNotification, object: nil)
        self.notificationCenter.post(name: UIApplication.didBecomeActiveNotification, object: nil)

        // Then
        await self.waitUntil("foreground reported") { self.reported.last?.isAppInForeground == true }
    }

    func testOpeningControlCenterOrASystemAlertKeepsTheAppInTheForeground() async throws {
        // When — Control Center, the notification shade or a system alert covers the app for a moment
        self.notificationCenter.post(name: UIApplication.willResignActiveNotification, object: nil)
        _ = try self.coordinator.requestAudioSession(for: .timer)
        await self.waitUntil("later change reported") { self.reported.last?.isAudioSessionActive == true }
        self.notificationCenter.post(name: UIApplication.didBecomeActiveNotification, object: nil)
        self.coordinator.activeSource.send(nil)
        await self.waitUntil("session released") { self.reported.last?.isAudioSessionActive == false }

        // Then — the app counted as in the foreground the whole time
        XCTAssertTrue(self.reported.allSatisfy(\.isAppInForeground))
    }

    func testANormalLaunchCountsAsForegroundBeforeTheAppIsActive() {
        // When — the first subscriber arrives while the app is still launching
        self.startProvider(launchState: .inactive)

        // Then
        XCTAssertEqual(self.reported.last?.isAppInForeground, true)
    }

    func testALaunchIntoTheBackgroundIsHeldBackUntilTheAppComesForward() async {
        // When — the system launches the app in the background
        self.startProvider(launchState: .background)

        // Then
        XCTAssertEqual(self.reported.last?.isAppInForeground, false)

        // When — the user opens it
        self.notificationCenter.post(name: UIApplication.willEnterForegroundNotification, object: nil)

        // Then
        await self.waitUntil("foreground reported") { self.reported.last?.isAppInForeground == true }
    }

    // MARK: Private

    // swiftlint:disable implicitly_unwrapped_optional
    private var sut: SystemDeviceConditionsProvider!
    private var coordinator: MockAudioSessionCoordinator!
    private var notificationCenter: NotificationCenter!
    // swiftlint:enable implicitly_unwrapped_optional

    private var reported: [DeviceConditions] = []
    private let events = PassthroughSubject<Void, Never>()
    private var subscription: AnyCancellable?

    private func startProvider(launchState: UIApplication.State) {
        self.subscription = nil
        self.reported = []
        self.sut = SystemDeviceConditionsProvider(
            coordinator: self.coordinator,
            notificationCenter: self.notificationCenter
        ) { launchState }
        self.subscription = self.sut.conditionsPublisher.sink { [weak self] conditions in
            self?.reported.append(conditions)
            self?.events.send()
        }
    }

    private func waitUntil(
        _ description: String,
        file: StaticString = #filePath,
        line: UInt = #line,
        _ condition: @escaping @MainActor () -> Bool
    ) async {
        await self.waitUntil(description, on: self.events, file: file, line: line, condition)
    }
}
