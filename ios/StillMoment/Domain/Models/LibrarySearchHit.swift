//
//  LibrarySearchHit.swift
//  Still Moment
//
//  Domain Model - Ein Treffer der Bibliothekssuche (ios-067)
//

import Foundation

/// Eine gefundene Meditation, bei Bedarf mit einem Ausschnitt ihres gesprochenen Texts.
struct LibrarySearchHit: Equatable {
    let meditation: GuidedMeditation

    /// Wenige Woerter um die erste Fundstelle im gesprochenen Text. Nur gesetzt, wenn
    /// der Treffer den gesprochenen Text braucht — Titel und Lehrer allein also nicht
    /// alle Suchbegriffe erfuellen.
    let snippet: String?
}
