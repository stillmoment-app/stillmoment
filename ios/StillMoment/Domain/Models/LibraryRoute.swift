//
//  LibraryRoute.swift
//  Still Moment
//
//  Domain - What can lie on the stack of the library
//

import Foundation

/// A page on top of the library.
enum LibraryRoute: Hashable {
    case player(GuidedMeditation)
    /// Edits the meditation the library names: a new one before it is stored, or an existing one
    case editor
    case recommendations
    /// Asks where the recording is
    case addRecordings
    case help
    /// A guide without a source
    case guide(ImportGuide)
    /// The guide of a recommended source, with the way to it
    case sourceGuide(MeditationSource)

    // MARK: Private

    fileprivate var isPlayer: Bool {
        if case .player = self {
            return true
        }
        return false
    }
}

extension [LibraryRoute] {
    /// The editor always lies directly on the library: whatever was open gives way to it.
    func openingEditor() -> [LibraryRoute] {
        [.editor]
    }

    func closingPlayer() -> [LibraryRoute] {
        self.filter { !$0.isPlayer }
    }

    func closingEditor() -> [LibraryRoute] {
        self.filter { $0 != .editor }
    }
}
