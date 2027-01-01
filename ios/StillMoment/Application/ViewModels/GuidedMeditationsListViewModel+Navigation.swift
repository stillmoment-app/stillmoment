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

    /// For an arriving file that ended a running meditation and is not added after all.
    /// If it is added, the editor takes the player's place in a single step: closing the player
    /// first and opening the editor a moment later breaks the navigation stack (seen on iOS 26).
    func closePlayer() {
        self.path = self.path.closingPlayer()
    }

    /// Whether the stack can be seen. It takes both: when the player goes with the tab, the library
    /// below it appears without being seen; and when the tab is selected, its stack is not there
    /// yet, a page opened in that moment would stay black (iOS 17).
    var isOnScreen: Bool {
        self.isTabSelected && self.hasPageAppeared
    }

    func enterTab() {
        self.isTabSelected = true
    }

    func pageAppeared() {
        self.hasPageAppeared = true
    }

    /// Another tab is shown. That ends a guided meditation, so its player goes, too: left on the
    /// stack, it would come back with the editor of an arriving file and close it again.
    func leaveTab() {
        self.isTabSelected = false
        self.hasPageAppeared = false
        self.resetSearchAndFilter()
        self.closePlayer()
    }

    /// Shows the edit sheet for a meditation
    ///
    /// - Parameter meditation: Meditation to edit
    func showEditSheet(for meditation: GuidedMeditation) {
        self.meditationToEdit = meditation
        self.showingEditSheet = true
    }
}
