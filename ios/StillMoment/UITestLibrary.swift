//
//  UITestLibrary.swift
//  Still Moment
//
//  Fills the library of a UI test (Debug builds only)
//

#if DEBUG
import Foundation
import OSLog

/// Puts a meditation of the user's own into the library when a UI test asks for it. It only ever
/// touches the test storage, never the meditations saved on the simulator.
enum UITestLibrary {
    /// Only effective together with `StorageLocation.useTestStorageArgument`
    static let ownMeditationArgument = "-OwnMeditation"

    static func addOwnMeditationIfRequested(
        to meditationService: GuidedMeditationServiceProtocol,
        arguments: [String] = ProcessInfo.processInfo.arguments
    ) {
        guard arguments.contains(self.ownMeditationArgument),
              arguments.contains(StorageLocation.useTestStorageArgument),
              let url = Bundle.main.url(forResource: "interval", withExtension: "mp3")
        else {
            return
        }
        do {
            _ = try meditationService.addMeditation(from: url, draft: GuidedMeditation(
                localFilePath: "",
                fileName: "evening-rest.mp3",
                duration: 420,
                teacher: "Test Teacher",
                name: "Evening Rest"
            ))
        } catch {
            Logger.guidedMeditation.error("Failed to fill the library of the UI test", error: error)
        }
    }
}
#endif
