//
//  TestLaunchArguments.swift
//  Still Moment
//
//  Launch arguments the app understands in UI tests.
//

/// Launch arguments the app understands in UI tests.
enum TestLaunchArguments {
    /// Starts the app on an emptied storage of its own instead of the meditations and
    /// settings saved on the simulator (ios-056, Debug builds only).
    /// Must match `StorageLocation.useTestStorageArgument` in the app.
    static let useTestStorage = "-UseTestStorage"

    /// This launch does not put the meditation that ships with the app into the library
    /// (shared-151); together with `useTestStorage` the library is empty. In the Screenshots
    /// build the argument also clears the library.
    /// Must match `StillMomentApp.emptyLibraryArgument` in the app.
    static let emptyLibrary = "-EmptyLibrary"

    /// Puts one meditation of the user's own into the library; only together with
    /// `useTestStorage`. Must match `UITestLibrary.ownMeditationArgument` in the app.
    static let ownMeditation = "-OwnMeditation"

    /// Like `ownMeditation`, but the audio file is missing: the player opens and nothing plays,
    /// so the tab bar stays. Must match `UITestLibrary.ownMeditationWithoutAudioArgument`.
    static let ownMeditationWithoutAudio = "-OwnMeditationWithoutAudio"

    /// Shares `shared-1.mp3`, `shared-2.mp3` and so on, one each time the app leaves the screen;
    /// only together with `useTestStorage`. Must match `UITestLibrary.shareInBackgroundArgument`.
    static let shareInBackground = "-ShareInBackground"
}
