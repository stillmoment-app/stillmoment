//
//  LibraryPath.swift
//  Still Moment
//
//  Domain - The ways a library offers to grow, or to meditate without it
//

import Foundation

/// A way on from a library that has little to show yet.
enum LibraryPath: String, CaseIterable {
    /// "I'm looking for meditations"
    case find
    /// "I already have recordings"
    case own
    /// "Meditate in silence" — leads to the timer
    case silent

    /// The page the path opens on top of the library, `nil` if it leaves the library.
    var route: LibraryRoute? {
        switch self {
        case .find: .recommendations
        case .own: .addRecordings
        case .silent: nil
        }
    }
}
