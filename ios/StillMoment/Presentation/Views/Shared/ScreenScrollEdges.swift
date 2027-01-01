//
//  ScreenScrollEdges.swift
//  Still Moment
//
//  Presentation Layer - Raender scrollender Screens: Schnitt am Kopfbereich, freies Ende an der Tab-Leiste.
//

import SwiftUI

// `screenScrollEdges()` gibt es nur auf den scrollenden Containern selbst, damit der Abstand am
// Ende stimmt: Eine Liste bringt unter der letzten Gruppe schon Luft mit, eine `ScrollView`
// nicht. Der Aufruf steht deshalb direkt am Container, vor `listStyle` und anderen Modifiern.

extension List {
    /// Gibt der Liste die Raender eines scrollenden Screens, siehe `ScreenScrollEdges`.
    func screenScrollEdges() -> some View {
        modifier(ScreenScrollEdges(ownEndGap: ScreenScrollEdges.listEndGap))
    }
}

extension Form {
    /// Gibt dem Formular die Raender eines scrollenden Screens, siehe `ScreenScrollEdges`.
    func screenScrollEdges() -> some View {
        modifier(ScreenScrollEdges(ownEndGap: ScreenScrollEdges.listEndGap))
    }
}

extension ScrollView {
    /// Gibt dem Inhalt die Raender eines scrollenden Screens, siehe `ScreenScrollEdges`.
    func screenScrollEdges() -> some View {
        modifier(ScreenScrollEdges(ownEndGap: 0))
    }
}

/// Oben endet scrollender Inhalt mit klarer Kante unter dem Kopfbereich, damit der Titel nie auf
/// durchscheinendem Text steht. Unten laeuft er bis zum Bildschirmrand: Ab iOS 26 scheint er weich
/// durch die schwebende Glas-Leiste, davor verdeckt ihn die deckende Tab-Leiste.
///
/// Ans Ende gescrollt steht die letzte Zeile auf jedem Screen gleich weit ueber der Tab-Leiste.
private struct ScreenScrollEdges: ViewModifier {
    /// Luft, die `List` und `Form` im Stil `insetGrouped` selbst unter der letzten Gruppe lassen.
    static let listEndGap: CGFloat = 20

    let ownEndGap: CGFloat

    func body(content: Content) -> some View {
        self.systemEdges(
            content.safeAreaInset(edge: .bottom, spacing: 0) {
                Color.clear.frame(height: Self.endGap - self.ownEndGap)
            }
        )
        // Schneidet nur oben ab; unten reicht die Maske bis zum Bildschirmrand.
        .mask { Rectangle().ignoresSafeArea(edges: .bottom) }
    }

    /// Abstand zwischen der letzten Zeile und der Tab-Leiste.
    private static let endGap: CGFloat = 28

    /// Was das System an den Raendern zeichnet: ab iOS 26 der weiche Uebergang an der Tab-Leiste.
    /// Davor legt es beim Scrollen eine Flaeche hinter den Titel; sie ist abgeschaltet, weil der
    /// Inhalt schon unter dem Kopfbereich endet.
    @ViewBuilder
    private func systemEdges(_ content: some View) -> some View {
        if #available(iOS 26.0, *) {
            content.scrollEdgeEffectStyle(.soft, for: .bottom)
        } else {
            content.toolbarBackground(.hidden, for: .navigationBar)
        }
    }
}
