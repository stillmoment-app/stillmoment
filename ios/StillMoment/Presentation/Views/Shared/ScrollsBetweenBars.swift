//
//  ScrollsBetweenBars.swift
//  Still Moment
//
//  Presentation Layer - Scrollende Inhalte enden mit klarer Kante an Kopfbereich und Tab-Leiste.
//

import SwiftUI

// `scrollsBetweenBars()` gibt es nur auf den scrollenden Containern selbst, damit der Abstand am
// Ende stimmt: Eine Liste bringt unter der letzten Gruppe schon Luft mit, eine `ScrollView`
// nicht. Der Aufruf steht deshalb direkt am Container, vor `listStyle` und anderen Modifiern.

extension List {
    /// Laesst die Liste zwischen Kopfbereich und Tab-Leiste scrollen, siehe `ScrollsBetweenBars`.
    func scrollsBetweenBars() -> some View {
        modifier(ScrollsBetweenBars(ownEndGap: ScrollsBetweenBars.listEndGap))
    }
}

extension Form {
    /// Laesst das Formular zwischen Kopfbereich und Tab-Leiste scrollen, siehe `ScrollsBetweenBars`.
    func scrollsBetweenBars() -> some View {
        modifier(ScrollsBetweenBars(ownEndGap: ScrollsBetweenBars.listEndGap))
    }
}

extension ScrollView {
    /// Laesst den Inhalt zwischen Kopfbereich und Tab-Leiste scrollen, siehe `ScrollsBetweenBars`.
    func scrollsBetweenBars() -> some View {
        modifier(ScrollsBetweenBars(ownEndGap: 0))
    }
}

/// Schneidet scrollenden Inhalt an seinem Rahmen ab: unter dem Kopfbereich und ueber der
/// Tab-Leiste. Ans Ende gescrollt steht die letzte Zeile auf jedem Screen gleich weit darueber.
///
/// Ohne das laeuft der Inhalt auf iOS 26 unter Titel und schwebende Tab-Leiste weiter, und das
/// System legt einen Schleier darueber. Auf hellem Grund mit fast weissen Karten wirkt der wie
/// Nebel, und der Titel steht auf durchscheinendem Text.
private struct ScrollsBetweenBars: ViewModifier {
    /// Luft, die `List` und `Form` im Stil `insetGrouped` selbst unter der letzten Gruppe lassen.
    static let listEndGap: CGFloat = 20

    let ownEndGap: CGFloat

    func body(content: Content) -> some View {
        self.withoutSystemVeil(
            content.safeAreaInset(edge: .bottom, spacing: 0) {
                Color.clear.frame(height: Self.endGap - self.ownEndGap)
            }
        )
        .clipped()
    }

    /// Abstand zwischen der letzten Zeile und der Kante ueber der Tab-Leiste.
    private static let endGap: CGFloat = 28

    /// Schaltet ab, was das System ueber oder hinter die Raender legt, sobald Inhalt darunter
    /// scrollt: ab iOS 26 den Schleier am unteren Rand, davor die weisse bzw. graue Flaeche
    /// hinter dem Titel. Der Inhalt endet schon vor beiden Leisten.
    @ViewBuilder
    private func withoutSystemVeil(_ content: some View) -> some View {
        if #available(iOS 26.0, *) {
            content.scrollEdgeEffectHidden(true, for: .bottom)
        } else {
            content.toolbarBackground(.hidden, for: .navigationBar)
        }
    }
}
