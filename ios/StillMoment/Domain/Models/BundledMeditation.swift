//
//  BundledMeditation.swift
//  Still Moment
//
//  Domain Model - The breathing meditation that ships with the app (shared-151)
//

import Foundation

/// A recording that ships with the app and is put into the library once.
///
/// After that it is an ordinary `GuidedMeditation`; nothing in the library knows where it
/// came from. Origin and license: `Resources/BundledMeditations/LICENSE-UCLA-Mindful.txt`.
struct BundledMeditation: Equatable {
    // MARK: Internal

    /// What to do with the library when the app starts.
    enum Delivery: Equatable {
        case nothing
        case addToLibrary
        /// The library already holds meditations: add nothing, now or later.
        case onlyRememberDecision
    }

    /// Title in the library and in the sound attributions, in the language of the recording
    let title: String

    let teacher: String

    /// File name as UCLA offers it
    let fileName: String

    /// As an import of the same file determines it, in seconds
    let duration: TimeInterval

    /// The German recording if the app shows German texts, otherwise the English one.
    ///
    /// - Parameter appLocalization: Language code of the active localization (`"de"`, `"en"`, …)
    static func recording(appLocalization: String?) -> BundledMeditation {
        switch TranscriptLanguage(appLocalization: appLocalization) {
        case .german: self.german
        case .english: self.english
        }
    }

    /// The decision is made exactly once per installation. An empty library alone does not tell
    /// "never added" from "deleted", hence `alreadyDecided`.
    ///
    /// - Parameter libraryIsEmpty: Only evaluated while the decision is open
    static func delivery(
        alreadyDecided: Bool,
        libraryIsEmpty: @autoclosure () throws -> Bool
    ) rethrows -> Delivery {
        guard !alreadyDecided else {
            return .nothing
        }
        return try libraryIsEmpty() ? .addToLibrary : .onlyRememberDecision
    }

    // MARK: Private

    private static let uclaMindful = "UCLA Mindful"

    private static let german = BundledMeditation(
        title: "Atem-Meditation",
        teacher: uclaMindful,
        fileName: "German-Breath.mp3",
        duration: 335.909
    )

    private static let english = BundledMeditation(
        title: "Breathing Meditation",
        teacher: uclaMindful,
        fileName: "01_Breathing_Meditation.mp3",
        duration: 331.076
    )
}
