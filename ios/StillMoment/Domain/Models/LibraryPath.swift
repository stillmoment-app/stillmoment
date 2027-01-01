//
//  LibraryPath.swift
//  Still Moment
//
//  Domain - The ways a library offers to grow
//

import Foundation

/// A way on from a library that has little to show yet.
enum LibraryPath: String, CaseIterable {
    /// "I'm looking for meditations"
    case find
    /// "I already have recordings"
    case own

    /// The page the path opens on top of the library.
    var route: LibraryRoute {
        switch self {
        case .find: .recommendations
        case .own: .addRecordings
        }
    }
}
