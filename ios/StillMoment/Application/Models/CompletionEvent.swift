//
//  CompletionEvent.swift
//  Still Moment
//
//  Application Layer - Natural end of a guided meditation
//

import Foundation

/// Emitted once when a guided meditation ends naturally (audio played to end).
///
/// Written to `@SceneStorage` by the View so the completion screen survives
/// app termination (shared-080).
struct CompletionEvent: Equatable {
    let meditationId: UUID
    let completedAt: Date
}
