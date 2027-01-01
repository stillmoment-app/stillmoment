//
//  ImportGuide.swift
//  Still Moment
//
//  Domain - The three guides that explain how a recording gets into the library
//

import Foundation

/// Explains one way a recording gets into the library.
enum ImportGuide: String, CaseIterable {
    /// The recording is already on the device
    case files
    /// Shared from a website to Still Moment
    case website
    /// A single episode shared from Apple Podcasts
    case podcast

    /// Whether the guide can explain a curated source. Files on the device have no source.
    var canExplainSource: Bool {
        self != .files
    }
}
