//
//  LibraryContentState.swift
//  Still Moment
//
//  Domain - What the library shows, derived from its content
//

import Foundation

/// The three states of the library. Depends on the content alone; nothing is remembered.
enum LibraryContentState: Equatable {
    /// No meditation at all
    case empty
    /// Nothing but the meditation that ships with the app
    case onlyBundledMeditation
    /// Everything else
    case ownCollection

    // MARK: Lifecycle

    init(meditations: [GuidedMeditation]) {
        guard let first = meditations.first else {
            self = .empty
            return
        }
        let isOnlyBundled = meditations.count == 1 && BundledMeditation.isRecording(first)
        self = isOnlyBundled ? .onlyBundledMeditation : .ownCollection
    }

    // MARK: Internal

    /// Whether one sentence above the meditation says what the app is.
    var showsIntro: Bool {
        self == .onlyBundledMeditation
    }

    /// The ways on, in display order. Whoever deleted the bundled meditation knows the timer,
    /// so the empty library leaves it out.
    var paths: [LibraryPath] {
        switch self {
        case .empty: [.find, .own]
        case .onlyBundledMeditation: [.find, .own, .silent]
        case .ownCollection: []
        }
    }

    /// Whether the header offers search, filter and help next to the "+".
    var showsSearchAndHelp: Bool {
        self == .ownCollection
    }
}
