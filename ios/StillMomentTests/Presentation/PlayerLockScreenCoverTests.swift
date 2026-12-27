//
//  PlayerLockScreenCoverTests.swift
//  Still Moment
//
//  Der geoeffnete Player legt das Cover in der Darstellung fest, in der die App gerade
//  erscheint (ios-069).
//

import Combine
import SwiftUI
import XCTest
@testable import StillMoment

@MainActor
final class PlayerLockScreenCoverTests: XCTestCase {
    // swiftlint:disable implicitly_unwrapped_optional
    private var storage: TestStorage!
    private var themeManager: ThemeManager!
    private var mocked: MockedAppDependencies!
    private var library: LibraryState!
    // swiftlint:enable implicitly_unwrapped_optional
    private var window: UIWindow?

    override func setUpWithError() throws {
        try super.setUpWithError()
        self.storage = try TestStorage()
        self.themeManager = ThemeManager(store: self.storage.userDefaults)
        self.mocked = MockedAppDependencies()
        self.library = LibraryState()
    }

    override func tearDown() {
        self.window?.isHidden = true
        self.window = nil
        self.library = nil
        self.mocked = nil
        self.themeManager = nil
        self.storage.remove()
        self.storage = nil
        super.tearDown()
    }

    func testCoverIsLightOnALightDevice() async throws {
        self.themeManager.appearanceMode = .system
        try await self.openPlayer(deviceStyle: .light, appShows: .light)

        self.assertCover(.light)
    }

    func testCoverIsDarkOnADarkDevice() async throws {
        self.themeManager.appearanceMode = .system
        try await self.openPlayer(deviceStyle: .dark, appShows: .dark)

        self.assertCover(.dark)
    }

    func testChosenAppearanceCountsMoreThanTheDevice() async throws {
        // Given - die App steht auf Dunkel, das Geraet ist hell
        self.themeManager.appearanceMode = .dark
        try await self.openPlayer(deviceStyle: .light, appShows: .dark)

        self.assertCover(.dark)
    }

    func testCoverStaysWhenTheAppearanceChangesDuringTheMeditation() async throws {
        // Given
        self.themeManager.appearanceMode = .system
        try await self.openPlayer(deviceStyle: .light, appShows: .light)

        // When - was iOS beim Verlassen der App meldet
        self.window?.overrideUserInterfaceStyle = .dark
        await self.waitForAppearance(.dark)

        // Then
        XCTAssertEqual(self.mocked.playerService.lockScreenCoverCallCount, 1)
        self.assertCover(.light)
    }

    // MARK: - Helpers

    /// Wie in der App: Die Bibliothek steht schon auf dem Bildschirm, dann oeffnet der Player.
    private func openPlayer(deviceStyle: UIUserInterfaceStyle, appShows appearance: ColorScheme) async throws {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.overrideUserInterfaceStyle = deviceStyle
        let screen = LibraryStandIn(state: self.library, dependencies: self.mocked.dependencies)
        window.rootViewController = UIHostingController(
            rootView: ThemeRootView { screen }
                .environmentObject(self.themeManager)
                .environmentObject(self.mocked.dependencies.makeFileOpenHandler())
        )
        window.makeKeyAndVisible()
        self.window = window
        await self.waitForAppearance(appearance)

        self.library.isPlayerOpen = true
        let player = self.mocked.playerService
        await self.waitUntil("Meditation plays", on: player.state.map { _ in () }) { player.playCallCount > 0 }
    }

    private func waitForAppearance(_ appearance: ColorScheme) async {
        await self.waitUntil("App shows the appearance", on: self.library.appearanceChanges) {
            self.library.appearance == appearance
        }
    }

    private func assertCover(_ appearance: ColorScheme, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(
            self.mocked.playerService.lockScreenCover,
            PlayerBackdrop.room.lockScreenCover(for: appearance),
            file: file,
            line: line
        )
    }
}

// MARK: - Library stand-in

@MainActor
private final class LibraryState: ObservableObject {
    @Published var isPlayerOpen = false
    let appearanceChanges = PassthroughSubject<Void, Never>()
    var appearance: ColorScheme? {
        didSet {
            self.appearanceChanges.send()
        }
    }
}

private struct LibraryStandIn: View {
    @ObservedObject var state: LibraryState
    let dependencies: AppDependencies

    var body: some View {
        ZStack {
            Color.clear
                .onAppear { self.state.appearance = self.colorScheme }
                .onChange(of: self.colorScheme) { self.state.appearance = $0 }
            if self.state.isPlayerOpen {
                GuidedMeditationPlayerView(
                    meditation: GuidedMeditationTestHelpers.createTestMeditation(),
                    dependencies: self.dependencies
                )
            }
        }
    }

    @Environment(\.colorScheme)
    private var colorScheme
}
