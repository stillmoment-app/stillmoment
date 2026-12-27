//
//  ThemeRootViewTests.swift
//  Still Moment
//
//  A change between light and dark recolors the app; it never ends what is running in it
//  (ios-070).
//

import Combine
import SwiftUI
import XCTest
@testable import StillMoment

@MainActor
final class ThemeRootViewTests: XCTestCase {
    // swiftlint:disable:next implicitly_unwrapped_optional
    private var storage: TestStorage!
    // swiftlint:disable:next implicitly_unwrapped_optional
    private var themeManager: ThemeManager!
    // swiftlint:disable:next implicitly_unwrapped_optional
    private var log: SessionLog!
    private var window: UIWindow?

    override func setUpWithError() throws {
        try super.setUpWithError()
        self.storage = try TestStorage()
        self.themeManager = ThemeManager(store: self.storage.userDefaults)
        self.log = SessionLog()
    }

    override func tearDown() {
        self.window?.isHidden = true
        self.window = nil
        self.log = nil
        self.themeManager = nil
        self.storage.remove()
        self.storage = nil
        super.tearDown()
    }

    // MARK: - Running session

    func testDeviceSwitchingBetweenLightAndDarkKeepsRunningSession() async throws {
        // Given: appearance "System", device in light mode, a session is running
        self.themeManager.appearanceMode = .system
        let window = try self.show(SessionScreen(log: self.log), deviceStyle: .light)
        await self.waitForColors(.light)

        // When: what iOS reports on the way to the background (one app switcher picture each)
        window.overrideUserInterfaceStyle = .dark
        await self.waitForColors(.dark)
        window.overrideUserInterfaceStyle = .light
        await self.waitForColors(.light)

        // Then: the same session goes on
        XCTAssertEqual(self.log.startedSessions, 1)
        XCTAssertEqual(self.log.endedSessions, 0)
    }

    func testChoosingAnotherAppearanceKeepsRunningSession() async throws {
        // Given
        self.themeManager.appearanceMode = .dark
        try self.show(SessionScreen(log: self.log), deviceStyle: .unspecified)
        await self.waitForColors(.dark)

        // When: the user goes through the choices in the settings
        self.themeManager.appearanceMode = .light
        await self.waitForColors(.light)
        self.themeManager.appearanceMode = .dark
        await self.waitForColors(.dark)

        // Then
        XCTAssertEqual(self.log.startedSessions, 1)
        XCTAssertEqual(self.log.endedSessions, 0)
    }

    func testReturningToSystemAppearanceKeepsRunningSession() async throws {
        // Given: the app is set to dark, the device is in light mode
        self.themeManager.appearanceMode = .dark
        try self.show(SessionScreen(log: self.log), deviceStyle: .light)
        await self.waitForColors(.dark)

        // When
        self.themeManager.appearanceMode = .system

        // Then: the app shows the device's colors, the same session goes on
        await self.waitForColors(.light)
        XCTAssertEqual(self.log.startedSessions, 1)
        XCTAssertEqual(self.log.endedSessions, 0)
    }

    // MARK: - Tab bar

    func testVisibleTabBarTakesOverNewAppearance() async throws {
        // Given: a tab bar that is already on screen
        self.themeManager.appearanceMode = .dark
        let window = try self.show(
            TabView {
                SessionScreen(log: self.log).tabItem { Label("One", systemImage: "timer") }
                Color.clear.tabItem { Label("Two", systemImage: "waveform") }
            },
            deviceStyle: .unspecified
        )
        await self.waitForColors(.dark)
        let tabBar = try XCTUnwrap(Self.tabBar(in: window))
        self.assertTabBar(tabBar, shows: .dark)

        // When
        self.themeManager.appearanceMode = .light
        await self.waitForColors(.light)

        // Then: the same bar, in the new colors
        XCTAssertIdentical(Self.tabBar(in: window), tabBar)
        self.assertTabBar(tabBar, shows: .light)
    }

    // MARK: - Helpers

    @discardableResult
    private func show(_ content: some View, deviceStyle: UIUserInterfaceStyle) throws -> UIWindow {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.overrideUserInterfaceStyle = deviceStyle
        window.rootViewController = UIHostingController(
            rootView: ThemeRootView { content }.environmentObject(self.themeManager)
        )
        window.makeKeyAndVisible()
        self.window = window
        return window
    }

    private func waitForColors(
        _ colors: ThemeColors,
        file: StaticString = #filePath,
        line: UInt = #line
    ) async {
        await self.waitUntil("Screen shows the new colors", on: self.log.colorChanges, file: file, line: line) {
            self.log.colors == colors
        }
    }

    private static func tabBar(in view: UIView) -> UITabBar? {
        if let tabBar = view as? UITabBar {
            return tabBar
        }
        return view.subviews.lazy.compactMap { self.tabBar(in: $0) }.first
    }

    private func assertTabBar(
        _ tabBar: UITabBar,
        shows colors: ThemeColors,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let traits = tabBar.traitCollection
        let inactive = tabBar.standardAppearance.stackedLayoutAppearance.normal.iconColor
        let active = tabBar.standardAppearance.stackedLayoutAppearance.selected.iconColor
        let expectedInactive = UIColor(colors.textSecondary).withAlphaComponent(TabBarTheme.inactiveItemOpacity)
        XCTAssertEqual(
            Self.rgba(active, traits),
            Self.rgba(UIColor(colors.interactive), traits),
            file: file,
            line: line
        )
        XCTAssertEqual(Self.rgba(inactive, traits), Self.rgba(expectedInactive, traits), file: file, line: line)
    }

    /// Rounded components, so colors from different color spaces compare by what is seen.
    private static func rgba(_ color: UIColor?, _ traits: UITraitCollection) -> [Int]? {
        guard let color = color?.resolvedColor(with: traits) else {
            return nil
        }
        let extendedSRGB = CGColorSpace(name: CGColorSpace.extendedSRGB)
        let converted = extendedSRGB.flatMap { color.cgColor.converted(to: $0, intent: .defaultIntent, options: nil) }
        return converted?.components?.map { Int(($0 * 255).rounded()) }
    }
}

// MARK: - Session stand-in

/// What happened to the session: the player starts one with its screen and ends it when the
/// screen goes away (`GuidedMeditationPlayerView`).
@MainActor
private final class SessionLog {
    var startedSessions = 0
    var endedSessions = 0
    let colorChanges = PassthroughSubject<Void, Never>()
    var colors: ThemeColors? {
        didSet {
            self.colorChanges.send()
        }
    }
}

@MainActor
private final class Session: ObservableObject {
    init(log: SessionLog) {
        log.startedSessions += 1
    }
}

private struct SessionScreen: View {
    init(log: SessionLog) {
        self.log = log
        _session = StateObject(wrappedValue: Session(log: log))
    }

    var body: some View {
        self.theme.backgroundGradient
            .onAppear { self.log.colors = self.theme }
            .onChange(of: self.theme) { self.log.colors = $0 }
            .onDisappear { self.log.endedSessions += 1 }
    }

    private let log: SessionLog
    @StateObject private var session: Session
    @Environment(\.themeColors)
    private var theme
}
