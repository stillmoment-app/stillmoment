//
//  UITestLibrary.swift
//  Still Moment
//
//  Fills the library of a UI test (Debug builds only)
//

#if DEBUG
import Foundation
import OSLog
import UIKit

/// Puts a meditation of the user's own into the library when a UI test asks for it. It only ever
/// touches the test storage, never the meditations saved on the simulator.
enum UITestLibrary {
    /// Only effective together with `StorageLocation.useTestStorageArgument`
    static let ownMeditationArgument = "-OwnMeditation"
    /// The same meditation without its audio file: its player opens, but nothing plays
    static let ownMeditationWithoutAudioArgument = "-OwnMeditationWithoutAudio"
    /// A recording is shared with the app each time another app comes to the front
    static let shareInBackgroundArgument = "-ShareInBackground"

    static func addOwnMeditationIfRequested(
        to meditationService: GuidedMeditationServiceProtocol,
        arguments: [String] = ProcessInfo.processInfo.arguments
    ) {
        let withoutAudio = arguments.contains(self.ownMeditationWithoutAudioArgument)
        guard withoutAudio || arguments.contains(self.ownMeditationArgument),
              arguments.contains(StorageLocation.useTestStorageArgument),
              let url = Bundle.main.url(forResource: "interval", withExtension: "mp3")
        else {
            return
        }
        do {
            let meditation = try meditationService.addMeditation(from: url, draft: GuidedMeditation(
                localFilePath: "",
                fileName: "evening-rest.mp3",
                duration: 420,
                teacher: "Test Teacher",
                name: "Evening Rest"
            ))
            if withoutAudio, let audioFile = meditationService.fileURL(for: meditation) {
                try FileManager.default.removeItem(at: audioFile)
            }
        } catch {
            Logger.guidedMeditation.error("Failed to fill the library of the UI test", error: error)
        }
    }

    /// Puts `shared-1.mp3`, `shared-2.mp3` and so on into the inbox, as the Share Extension would.
    static func shareInBackgroundIfRequested(
        into inbox: URL,
        arguments: [String] = ProcessInfo.processInfo.arguments
    ) {
        guard arguments.contains(self.shareInBackgroundArgument),
              arguments.contains(StorageLocation.useTestStorageArgument),
              let url = Bundle.main.url(forResource: "interval", withExtension: "mp3")
        else {
            return
        }
        var count = 0
        NotificationCenter.default.addObserver(
            forName: UIApplication.didEnterBackgroundNotification,
            object: nil,
            queue: .main
        ) { _ in
            count += 1
            do {
                try FileManager.default.createDirectory(at: inbox, withIntermediateDirectories: true)
                try FileManager.default.copyItem(at: url, to: inbox.appendingPathComponent("shared-\(count).mp3"))
            } catch {
                Logger.guidedMeditation.error("Failed to share a recording for the UI test", error: error)
            }
        }
    }
}
#endif
