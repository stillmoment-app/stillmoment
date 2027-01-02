//
//  LibraryError.swift
//  Still Moment
//
//  Application Layer - What can go wrong in the library
//

import Foundation

/// A failure the library tells the user about.
enum LibraryError: Error, Equatable, LocalizedError {
    case loadFailed
    case importFailed
    case updateFailed
    case deleteFailed

    // MARK: Internal

    var errorDescription: String? {
        switch self {
        case .loadFailed:
            NSLocalizedString("error.meditationsLoadFailed", comment: "Failed to load meditations")
        case .importFailed:
            NSLocalizedString("error.importFailed", comment: "Failed to import meditation")
        case .updateFailed:
            NSLocalizedString("error.updateFailed", comment: "Failed to update meditation")
        case .deleteFailed:
            NSLocalizedString("error.deleteFailed", comment: "Failed to delete meditation")
        }
    }
}
