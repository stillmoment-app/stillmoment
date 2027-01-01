//
//  BundledMeditationDelivery.swift
//  Still Moment
//
//  Infrastructure - Puts the meditation that ships with the app into the library, once (shared-151)
//

import Foundation
import OSLog

/// Adds the `BundledMeditation` to an empty library, the same way an import does.
///
/// Runs at every app start; the rule (`BundledMeditation.delivery`) makes sure that it has an
/// effect only once per installation. Silent: the user sees no message, not even on failure.
enum BundledMeditationDelivery {
    // MARK: Internal

    /// UserDefaults key marking that the decision has been made. It lies next to the library
    /// list, so both are backed up, transferred and deleted together.
    static let markerKey = "stillmoment.bundledMeditation.decided.v1"

    /// Adds the recording if this installation has not decided yet and its library is empty.
    ///
    /// - Parameters:
    ///   - userDefaults: The settings that hold the library list
    ///   - meditationService: The app's shared library
    ///   - appLocalization: Language code of the active localization; it chooses the recording
    ///   - bundle: Holds the recordings
    /// - Returns: The meditation if it was added by this call
    @discardableResult
    static func deliverIfNeeded(
        userDefaults: UserDefaults,
        meditationService: GuidedMeditationServiceProtocol,
        appLocalization: String?,
        bundle: Bundle = .main
    ) -> GuidedMeditation? {
        do {
            let delivery = try BundledMeditation.delivery(
                alreadyDecided: userDefaults.bool(forKey: self.markerKey),
                libraryIsEmpty: self.isEmpty(meditationService)
            )
            switch delivery {
            case .nothing:
                return nil
            case .onlyRememberDecision:
                userDefaults.set(true, forKey: self.markerKey)
                return nil
            case .addToLibrary:
                let meditation = try self.add(
                    .recording(appLocalization: appLocalization),
                    to: meditationService,
                    from: bundle
                )
                // Only now: if the app ends in between, the next start finds a library that is not
                // empty and adds nothing. If adding failed, the next start tries again.
                userDefaults.set(true, forKey: self.markerKey)
                Logger.guidedMeditation.info(
                    "Added the bundled meditation",
                    metadata: ["file": meditation.fileName]
                )
                return meditation
            }
        } catch {
            Logger.guidedMeditation.error("Failed to add the bundled meditation", error: error)
            return nil
        }
    }

    /// Where the recording lies in the app.
    static func fileURL(for recording: BundledMeditation, in bundle: Bundle) -> URL? {
        bundle.url(forResource: recording.fileName, withExtension: nil)
    }

    // MARK: Private

    /// Entries from before the file copies count without being loaded: loading would start their
    /// migration, which belongs to the library screen.
    private static func isEmpty(_ meditationService: GuidedMeditationServiceProtocol) throws -> Bool {
        try !meditationService.needsMigration() && meditationService.loadMeditations().isEmpty
    }

    private static func add(
        _ recording: BundledMeditation,
        to meditationService: GuidedMeditationServiceProtocol,
        from bundle: Bundle
    ) throws -> GuidedMeditation {
        guard let url = self.fileURL(for: recording, in: bundle) else {
            throw GuidedMeditationError.fileNotFound
        }
        return try meditationService.addMeditation(from: url, draft: GuidedMeditation(
            localFilePath: "",
            fileName: recording.fileName,
            duration: recording.duration,
            teacher: recording.teacher,
            name: recording.title
        ))
    }
}
