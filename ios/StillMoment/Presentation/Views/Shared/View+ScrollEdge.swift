//
//  View+ScrollEdge.swift
//  Still Moment
//
//  Presentation Layer - Scrollende Inhalte enden mit klarer Kante an Kopfbereich und Tab-Leiste.
//

import SwiftUI

extension View {
    /// Schneidet einen scrollenden Inhalt an seinem Rahmen ab: unter dem Kopfbereich und
    /// ueber der Tab-Leiste.
    ///
    /// Ohne das laeuft der Inhalt auf iOS 26 unter Titel und schwebende Tab-Leiste weiter, und
    /// das System legt einen Schleier darueber. Auf hellem Grund mit fast weissen Karten wirkt
    /// der wie Nebel, und der Titel steht auf durchscheinendem Text.
    func clippedBetweenBars() -> some View {
        self
            .withoutBottomScrollEdgeEffect()
            .clipped()
    }

    /// Schaltet den Schleier ab, den iOS 26 am unteren Rand ueber scrollende Inhalte legt.
    @ViewBuilder
    func withoutBottomScrollEdgeEffect() -> some View {
        if #available(iOS 26.0, *) {
            self.scrollEdgeEffectHidden(true, for: .bottom)
        } else {
            self
        }
    }
}
