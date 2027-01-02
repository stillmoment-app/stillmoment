//
//  GuidedMeditationsListViewModel+Navigation.swift
//  Still Moment
//
//  Application Layer - The stack of the library (shared-152)
//

import Foundation

/// Every page on top of the library is an entry of `path`. Each step is a single assignment,
/// so the stack never has to combine two changes.
extension GuidedMeditationsListViewModel {
    /// Whether the editor is open, for a new meditation or an existing one.
    var showingEditSheet: Bool {
        get { self.path.contains(.editor) }
        set { self.path = newValue ? self.path.openingEditor() : self.path.closingEditor() }
    }

    /// Puts a page on top. A second tap during the transition changes nothing.
    func open(_ route: LibraryRoute) {
        guard self.path.last != route else {
            return
        }
        self.path.append(route)
    }

    func follow(_ libraryPath: LibraryPath) {
        self.open(libraryPath.route)
    }

    func returnToLibrary() {
        self.path = []
    }

    func openPlayer(for meditation: GuidedMeditation) {
        self.stopPreview()
        self.open(.player(meditation))
    }

    /// Takes the player, and only the player, off the stack: for the X and "Done", for a player
    /// that another tab has ended, and for an arriving file that is not added after all.
    /// If the file is added, the editor takes the player's place in a single step: closing the
    /// player first and opening the editor a moment later breaks the stack (seen on iOS 26).
    func closePlayer() {
        self.path = self.path.closingPlayer()
    }

    /// Shows the edit sheet for a meditation
    ///
    /// - Parameter meditation: Meditation to edit
    func showEditSheet(for meditation: GuidedMeditation) {
        self.meditationToEdit = meditation
        self.showingEditSheet = true
    }
}
